local json = require('json')
local uv = require('uv')
local ffi = require('ffi')
local websocket = require('coro-websocket')
local Client = require('../libs/client/Client')
local Shard = require('../libs/client/Shard')
local Mutex = require('../libs/utils/Mutex')
local Channel = require('../libs/containers/Channel')
local libs = require('../libs/voice/libs')
local helpers = require('../libs/helpers')
local utils = require('./utils')

local assertEqual = utils.assertEqual
local assertTrue = utils.assertTrue
local assertNil = utils.assertNil
local sleep, assertResume = helpers.sleep, helpers.assertResume
local pack, unpack, char = string.pack, string.unpack, string.char

local conns = {}
local failures = 0
local previous = websocket.connect
websocket.connect = function(options)

	if options.host ~= 'voice.test' then
		return previous(options)
	end

	if failures > 0 then
		failures = failures - 1
		return error('connection refused')
	end

	local conn = {options = options, sent = {}, inbox = {}}

	local function deliver(message)
		if conn.reader then
			local reader = conn.reader
			conn.reader = nil
			return assertResume(reader, message)
		end
		table.insert(conn.inbox, message)
	end

	function conn.push(op, d, seq)
		return deliver({opcode = 1, payload = json.encode({op = op, d = d or json.null, seq = seq})})
	end

	function conn.pushBinary(seq, op, payload)
		return deliver({opcode = 2, payload = pack('>I2B', seq, op) .. payload})
	end

	function conn.close(code, reason)
		deliver({opcode = 8, payload = char(math.floor(code / 256), code % 256) .. reason})
		conn.ended = true
		return deliver(nil)
	end

	local function read()
		if #conn.inbox > 0 then return table.remove(conn.inbox, 1) end
		if conn.ended then return nil end
		conn.reader = coroutine.running()
		return coroutine.yield()
	end

	local function write(message)
		if message.opcode == 8 then
			local a, b = message.payload:byte(1, 2)
			conn.closeCode = a * 256 + b
			conn.ended = true
			deliver(nil)
		elseif message.opcode == 2 then
			table.insert(conn.sent, {op = message.payload:byte(1), binary = message.payload:sub(2)})
		else
			table.insert(conn.sent, (json.decode(message.payload)))
		end
		return true
	end

	local socket = {}
	function socket.is_closing() return conn.socketClosed end
	function socket.close() conn.socketClosed = true end

	table.insert(conns, conn)
	return {socket = socket}, read, write

end

local function last(conn)
	return conn.sent[#conn.sent]
end

local function str(data, len)
	return type(data) == 'string' and data:sub(1, len) or ffi.string(data, len)
end

local function cipher(name)
	return {
		key = function(key) return key end,
		nonce = function(n) return n end,
		encrypt = function(m, len, ad, adLen, nonce, key)
			assertEqual(#ad, adLen)
			assertEqual(#key, 32)
			local s = name .. nonce .. '(' .. str(m, len) .. ')'
			return s, #s
		end,
	}
end

libs.sodium = {aead_aes256_gcm = cipher('A'), aead_xchacha20_poly1305 = cipher('X')}

local opusSettings = {}
libs.opus = {
	SET_BITRATE_REQUEST = 4002,
	SET_COMPLEXITY_REQUEST = 4010,
	Encoder = function()
		return {
			encode = function(_, pcm, len, frameSize, maxBytes)
				assertEqual(len, 1920)
				assertEqual(frameSize, 960)
				assertEqual(maxBytes, 3840)
				local s = 'O' .. pcm[1]
				return s, #s
			end,
			set = function(_, id, value) opusSettings[id] = value end,
		}
	end,
}

local daveLog, session, encryptor = {}, nil, nil
local commitResult = {true}
libs.dave = {
	maxProtocolVersion = function() return 1 end,
	Session = function(userId)
		session = {userId = userId, users = {}}
		function session:init(version, groupId) table.insert(daveLog, 'init ' .. version .. ' ' .. groupId) end
		function session:keyPackage() return 'KP' end
		function session:setExternalSender(bytes) table.insert(daveLog, 'sender ' .. bytes) end
		function session:addUser(id) self.users[id] = true end
		function session:removeUser(id) self.users[id] = nil end
		function session:processProposals(bytes) return 'CW' .. bytes end
		function session:processCommit(bytes)
			table.insert(daveLog, 'commit ' .. bytes)
			return commitResult[1], commitResult[2]
		end
		function session:processWelcome(bytes)
			table.insert(daveLog, 'welcome ' .. bytes)
			return commitResult[1]
		end
		function session:keyRatchet() return 'R' end
		return session
	end,
	Encryptor = function(ssrc)
		encryptor = {ssrc = ssrc}
		function encryptor:setKeyRatchet(ratchet) self.ratchet = ratchet end
		function encryptor:encrypt(frame, len)
			local s = 'D(' .. str(frame, len) .. ')'
			return s, #s
		end
		return encryptor
	end,
}

local discovery, packets = {}, {}
local server = uv.new_udp()
server:bind('127.0.0.1', 0)
local serverPort = server:getsockname().port
server:recv_start(function(err, data, addr)
	assert(not err, err)
	if not data then return end
	if data:sub(1, 2) == '\0\1' then
		table.insert(discovery, data)
		server:send(pack('>I2I2I4c64I2', 2, 70, 7, '1.2.3.4', 5000), addr.ip, addr.port)
	else
		table.insert(packets, data)
	end
end)

local function payloads(from)
	local ret = {}
	for i = from, #packets do
		local p = packets[i]
		local first, kind = unpack('>BB', p)
		assertEqual(first, 0x80)
		assertEqual(kind, 0x78)
		local nonce = unpack('>I4', p, #p - 3)
		local body, prefix = p:sub(13, -5), nonce .. '('
		assertEqual(body:sub(2, 1 + #prefix), prefix)
		table.insert(ret, body:sub(2 + #prefix, -2))
	end
	return ret
end

local client = Client({logLevel = 0})
client._user = {id = '10'}
client._shardCount = 1
local voiceUpdates = {}
local shard = {_id = 0}
function shard:_updateVoice(guildId, channelId)
	if self.offline then return false end
	table.insert(voiceUpdates, {guildId, channelId})
	return true
end
client._shards[0] = shard

local disconnects = {}
client:on('voiceDisconnect', function(...) table.insert(disconnects, {...}) end)

local function counter()
	local n = 0
	return function()
		n = n + 1
		return n
	end
end

coroutine.wrap(function()

	local written, raw = {}, {}
	local realShard = Shard(0, client)
	realShard._conn = {ready = true, mutex = Mutex(), write = function(message)
		table.insert(raw, message.payload)
		table.insert(written, (json.decode(message.payload)))
		return true
	end}
	assertTrue(realShard:_updateVoice('1', '2'))
	assertEqual(written[1].op, 4)
	assertEqual(written[1].d.guild_id, '1')
	assertEqual(written[1].d.channel_id, '2')
	assertEqual(written[1].d.self_mute, false)
	assertTrue(realShard:_updateVoice('1'))
	assertTrue(raw[2]:find('"channel_id":null', 1, true) ~= nil)
	realShard._conn.ready = false
	assertEqual(realShard:_updateVoice('1', '2'), false)
	assertEqual(#written, 2)

	client._shards[1] = realShard
	client._shardCount = 2
	assertEqual(client:_shardFor('12582912'), realShard)
	assertEqual(client:_shardFor('4194303'), shard)
	client._shards[1] = nil
	client._shardCount = 1

	local dave = libs.dave
	libs.dave = nil
	local voice, err = Channel({id = '2', guild_id = '1', type = 2}, client):join()
	assertNil(voice)
	assertEqual(err, 'libdave not found')
	assertNil(client:getVoiceConnection('1'))
	assertEqual(#voiceUpdates, 0)
	libs.dave = dave

	local joined
	coroutine.wrap(function()
		joined = {Channel({id = '2', guild_id = '1', type = 2}, client):join()}
	end)()
	assertEqual(voiceUpdates[1][1], '1')
	assertEqual(voiceUpdates[1][2], '2')
	voice = client:getVoiceConnection('1')
	assertEqual(voice.channelId, '2')

	client:_dispatch('VOICE_SERVER_UPDATE', {guild_id = '1', token = 't1', endpoint = 'voice.test:443'}, shard)
	client:_dispatch('VOICE_STATE_UPDATE', {guild_id = '1', channel_id = '2', user_id = '99', session_id = 'x'}, shard)
	assertEqual(#conns, 0)
	client:_dispatch('VOICE_STATE_UPDATE', {guild_id = '1', channel_id = '2', user_id = '10', session_id = 's1'}, shard)
	assertEqual(#conns, 1)
	local c = conns[1]
	assertEqual(c.options.port, 443)
	assertEqual(c.options.pathname, '/?v=8')

	c.push(8, {heartbeat_interval = 60000, v = 8})
	local identify = last(c)
	assertEqual(identify.op, 0)
	assertEqual(identify.d.server_id, '1')
	assertEqual(identify.d.user_id, '10')
	assertEqual(identify.d.session_id, 's1')
	assertEqual(identify.d.token, 't1')
	assertEqual(identify.d.max_dave_protocol_version, 1)

	c.push(2, {ssrc = 7, ip = '127.0.0.1', port = serverPort, modes = {'aead_xchacha20_poly1305_rtpsize', 'aead_aes256_gcm_rtpsize'}}, 1)
	sleep(50)
	assertEqual(#discovery, 1)
	assertEqual(#discovery[1], 74)
	local kind, length, ssrc = unpack('>I2I2I4', discovery[1])
	assertEqual(kind, 1)
	assertEqual(length, 70)
	assertEqual(ssrc, 7)
	local select = last(c)
	assertEqual(select.op, 1)
	assertEqual(select.d.protocol, 'udp')
	assertEqual(select.d.data.address, '1.2.3.4')
	assertEqual(select.d.data.port, 5000)
	assertEqual(select.d.data.mode, 'aead_aes256_gcm_rtpsize')
	assertEqual(encryptor.ssrc, 7)

	c.push(11, {user_ids = {'20', '30'}}, 2)
	assertTrue(session.users['20'])
	assertTrue(session.users['30'])
	assertEqual(session.userId, '10')
	assertNil(joined)

	local key = {}
	for i = 1, 32 do key[i] = i + 64 end

	local function handshake(conn, ssrc, token)
		conn.push(8, {heartbeat_interval = 60000})
		assertEqual(last(conn).op, 0)
		assertEqual(last(conn).d.token, token)
		conn.push(2, {ssrc = ssrc, ip = '127.0.0.1', port = serverPort, modes = {'aead_aes256_gcm_rtpsize'}}, 1)
		sleep(50)
		assertEqual(last(conn).op, 1)
		conn.push(4, {mode = 'aead_aes256_gcm_rtpsize', secret_key = key, dave_protocol_version = 0}, 2)
	end
	c.push(4, {mode = 'aead_aes256_gcm_rtpsize', secret_key = key, dave_protocol_version = 1}, 3)
	assertEqual(joined[1], voice)
	assertTrue(voice.ready)
	assertEqual(voice._key, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`')
	assertEqual(daveLog[#daveLog], 'init 1 2')
	assertEqual(last(c).op, 26)
	assertEqual(last(c).binary, 'KP')
	assertEqual(opusSettings[4002], 64000)
	assertEqual(opusSettings[4010], 5)
	voice:setBitrate(96000)
	assertEqual(opusSettings[4002], 96000)

	c.pushBinary(4, 25, 'ES')
	assertEqual(daveLog[#daveLog], 'sender ES')
	c.pushBinary(5, 27, '\0P')
	assertEqual(last(c).op, 28)
	assertEqual(last(c).binary, 'CW\0P')
	c.push(13, {user_id = '30'}, 6)
	assertNil(session.users['30'])

	local elapsed, reason = voice:playPCM(counter(), 40)
	assertEqual(elapsed, 40)
	assertEqual(reason, 'duration reached')
	sleep(20)
	local sent = payloads(1)
	assertEqual(#sent, 7)
	for i = 1, 7 do
		assertEqual(sent[i], '\248\255\254')
	end
	local _, _, seq1, time1 = unpack('>BBI2I4', packets[1])
	local _, _, seq2, time2 = unpack('>BBI2I4', packets[2])
	assertEqual((seq1 + 1) % 0x10000, seq2)
	assertEqual((time1 + 960) % 0x100000000, time2)
	assertEqual(unpack('>I4', packets[2], #packets[2] - 3), unpack('>I4', packets[1], #packets[1] - 3) + 1)
	local speaking = {}
	for _, payload in ipairs(c.sent) do
		if payload.op == 5 then table.insert(speaking, payload.d) end
	end
	assertEqual(#speaking, 2)
	assertEqual(speaking[1].speaking, 1)
	assertEqual(speaking[1].ssrc, 7)
	assertEqual(speaking[2].speaking, 0)

	c.pushBinary(7, 29, pack('>I2', 5) .. 'C1')
	assertEqual(daveLog[#daveLog], 'commit C1')
	assertEqual(last(c).op, 23)
	assertEqual(last(c).d.transition_id, 5)
	assertNil(encryptor.ratchet)
	c.push(22, {transition_id = 4}, 8)
	assertNil(encryptor.ratchet)
	c.push(22, {transition_id = 5}, 9)
	assertEqual(encryptor.ratchet, 'R')

	local first = #packets + 1
	voice:playPCM(counter(), 40)
	sleep(20)
	sent = payloads(first)
	assertEqual(#sent, 7)
	assertEqual(sent[1], 'D(O1)')
	assertEqual(sent[2], 'D(O961)')
	assertEqual(sent[3], '\248\255\254')

	local count = #c.sent
	commitResult = {true, true}
	c.pushBinary(10, 29, pack('>I2', 6) .. 'C2')
	assertEqual(#c.sent, count)
	commitResult = {false}
	c.pushBinary(11, 29, pack('>I2', 6) .. 'C3')
	assertEqual(c.sent[count + 1].op, 31)
	assertEqual(c.sent[count + 1].d.transition_id, 6)
	assertEqual(c.sent[count + 2].op, 26)
	assertEqual(daveLog[#daveLog], 'init 1 2')
	commitResult = {true}
	encryptor.ratchet = nil
	c.pushBinary(12, 30, pack('>I2', 0) .. 'W1')
	assertEqual(daveLog[#daveLog], 'welcome W1')
	assertEqual(encryptor.ratchet, 'R')
	assertEqual(#c.sent, count + 2)

	c.push(21, {transition_id = 9, protocol_version = 0}, 13)
	assertEqual(last(c).op, 23)
	assertEqual(last(c).d.transition_id, 9)
	c.push(22, {transition_id = 9}, 14)
	first = #packets + 1
	voice:playPCM(counter(), 20)
	sleep(20)
	assertEqual(payloads(first)[1], 'O1')

	c.push(24, {epoch = 1, protocol_version = 1, transition_id = 10}, 15)
	assertEqual(daveLog[#daveLog], 'init 1 2')
	assertEqual(last(c).op, 26)
	c.push(21, {transition_id = 0, protocol_version = 1}, 16)
	first = #packets + 1
	voice:playPCM(counter(), 20)
	sleep(20)
	assertEqual(payloads(first)[1], 'D(O1)')

	local result
	coroutine.wrap(function()
		result = {voice:playPCM(counter())}
	end)()
	sleep(60)
	assertTrue(voice.playing)
	voice:pause()
	assertTrue(voice.paused)
	sleep(30)
	count = #packets
	sleep(60)
	assertEqual(#packets, count)
	voice:resume()
	sleep(60)
	assertTrue(#packets > count)
	voice:stop()
	sleep(300)
	assertEqual(result[2], 'stopped')
	assertEqual(payloads(#packets)[1], '\248\255\254')
	assertTrue(not voice.playing)

	c.close(4015, 'Voice server crashed')
	assertEqual(#conns, 2)
	local d = conns[2]
	d.push(8, {heartbeat_interval = 30})
	local resume = last(d)
	assertEqual(resume.op, 7)
	assertEqual(resume.d.server_id, '1')
	assertEqual(resume.d.session_id, 's1')
	assertEqual(resume.d.token, 't1')
	assertEqual(resume.d.seq_ack, 16)
	d.push(9, nil, 17)
	sleep(100)
	assertEqual(last(d).op, 3)
	assertEqual(last(d).d.seq_ack, 17)
	assertEqual(#conns, 3)
	local e = conns[3]
	e.push(8, {heartbeat_interval = 60000})
	assertEqual(last(e).op, 7)
	e.push(9, nil, 18)
	assertTrue(voice.ready)

	voice._retryDelay = 20
	failures = 2
	e.close(4015, 'Voice server crashed')
	assertEqual(voice._attempts, 2)
	sleep(150)
	assertEqual(failures, 0)
	assertEqual(#conns, 4)
	local g = conns[4]
	g.push(8, {heartbeat_interval = 60000})
	assertEqual(last(g).op, 7)
	assertEqual(last(g).d.seq_ack, 18)
	g.close(4015, 'Voice server crashed')
	sleep(150)
	assertEqual(#conns, 5)
	g = conns[5]
	g.push(8, {heartbeat_interval = 60000})
	assertEqual(last(g).op, 7)
	g.push(9, nil, 19)
	assertNil(voice._attempts)

	local updates = #voiceUpdates
	local playing
	coroutine.wrap(function()
		playing = {voice:playPCM(counter(), 5000)}
	end)()
	sleep(40)
	g.close(4006, 'Session no longer valid')
	assertEqual(#voiceUpdates, updates + 1)
	assertEqual(voiceUpdates[#voiceUpdates][1], '1')
	assertEqual(voiceUpdates[#voiceUpdates][2], '2')
	assertTrue(not voice.ready)
	assertEqual(client:getVoiceConnection('1'), voice)
	client:_dispatch('VOICE_SERVER_UPDATE', {guild_id = '1', token = 't3', endpoint = 'voice.test:443'}, shard)
	assertEqual(#conns, 6)
	local h = conns[6]
	handshake(h, 9, 't3')
	assertTrue(voice.ready)
	assertNil(voice._attempts)
	assertEqual(last(h).op, 5)
	assertEqual(last(h).d.speaking, 1)
	assertEqual(last(h).d.ssrc, 9)
	assertTrue(voice.playing)
	voice:stop()
	sleep(300)
	assertEqual(playing[2], 'stopped')
	e = h

	local moved, pending
	coroutine.wrap(function()
		moved = {Channel({id = '3', guild_id = '1', type = 2}, client):join()}
	end)()
	assertEqual(voiceUpdates[#voiceUpdates][2], '3')
	client:_dispatch('VOICE_STATE_UPDATE', {guild_id = '1', channel_id = '3', user_id = '10', session_id = 's1'}, shard)
	assertEqual(#conns, 6)
	client:_dispatch('VOICE_SERVER_UPDATE', {guild_id = '1', token = 't2', endpoint = 'voice.test:443'}, shard)
	assertEqual(#conns, 7)
	assertEqual(e.closeCode, 1000)
	assertTrue(not voice.ready)
	local f = conns[7]
	f.push(8, {heartbeat_interval = 60000})
	assertEqual(last(f).op, 0)
	assertEqual(last(f).d.token, 't2')
	f.push(2, {ssrc = 8, ip = '127.0.0.1', port = serverPort, modes = {'aead_xchacha20_poly1305_rtpsize'}}, 1)
	sleep(50)
	assertEqual(last(f).d.data.mode, 'aead_xchacha20_poly1305_rtpsize')
	assertNil(moved)
	f.push(4, {mode = 'aead_xchacha20_poly1305_rtpsize', secret_key = key, dave_protocol_version = 0}, 2)
	assertEqual(moved[1], voice)
	assertEqual(voice.channelId, '3')
	first = #packets + 1
	voice:playPCM(counter(), 20)
	sleep(20)
	assertEqual(packets[first]:sub(13, 14), 'X1')
	assertEqual(payloads(first)[1], 'O1')
	assertEqual(unpack('>I4', packets[first], 9), 8)

	voice._grace = 50
	f.close(4014, 'Disconnected')
	assertEqual(client:getVoiceConnection('1'), voice)
	assertTrue(not voice.ready)
	client:_dispatch('VOICE_SERVER_UPDATE', {guild_id = '1', token = 't4', endpoint = 'voice.test:443'}, shard)
	assertEqual(#conns, 8)
	sleep(100)
	assertEqual(client:getVoiceConnection('1'), voice)
	assertEqual(#disconnects, 0)
	local k = conns[8]
	handshake(k, 10, 't4')
	assertTrue(voice.ready)

	k.close(4014, 'Disconnected')
	assertEqual(client:getVoiceConnection('1'), voice)
	assertEqual(#disconnects, 0)
	sleep(100)
	assertEqual(#conns, 8)
	assertNil(client:getVoiceConnection('1'))
	assertTrue(not voice.ready)
	assertEqual(disconnects[1][1], '1')
	assertEqual(disconnects[1][2], 'Disconnected')

	coroutine.wrap(function()
		pending = {Channel({id = '8', guild_id = '7', type = 2}, client):join()}
	end)()
	local lost = client:getVoiceConnection('7')
	lost._retryDelay = 10
	client:_dispatch('VOICE_STATE_UPDATE', {guild_id = '7', channel_id = '8', user_id = '10', session_id = 's7'}, shard)
	client:_dispatch('VOICE_SERVER_UPDATE', {guild_id = '7', token = 't7', endpoint = 'voice.test:443'}, shard)
	assertEqual(#conns, 9)
	handshake(conns[9], 11, 't7')
	assertEqual(pending[1], lost)
	shard.offline = true
	conns[9].close(4009, 'Session timeout')
	assertEqual(lost._attempts, 2)
	sleep(300)
	assertNil(client:getVoiceConnection('7'))
	assertEqual(disconnects[2][1], '7')
	assertEqual(disconnects[2][2], 'Could not reconnect')
	shard.offline = false

	coroutine.wrap(function()
		pending = {Channel({id = '6', guild_id = '5', type = 2}, client):join()}
	end)()
	client:_dispatch('VOICE_STATE_UPDATE', {guild_id = '5', channel_id = json.null, user_id = '10'}, shard)
	assertNil(pending[1])
	assertEqual(pending[2], 'Disconnected from the voice channel')

	coroutine.wrap(function()
		pending = {Channel({id = '6', guild_id = '5', type = 2}, client):join()}
	end)()
	client:getVoiceConnection('5'):close()
	assertNil(pending[1])
	assertEqual(pending[2], 'Closed')
	assertEqual(voiceUpdates[#voiceUpdates][1], '5')
	assertNil(voiceUpdates[#voiceUpdates][2])
	assertNil(client:getVoiceConnection('5'))

	server:close()

end)()
