--[=[
@c VoiceConnection
@d A connection to a voice channel, from `channel:join()`. It plays audio, encrypted end-to-end with DAVE, and reconnects on its own after network drops.
]=]

local json = require('json')
local uv = require('uv')
local ffi = require('ffi')
local websocket = require('coro-websocket')
local class = require('../class')
local helpers = require('../helpers')
local Mutex = require('../utils/Mutex')
local libs = require('./libs')
local PCMString = require('./streams/PCMString')
local PCMStream = require('./streams/PCMStream')
local PCMGenerator = require('./streams/PCMGenerator')
local FFmpegProcess = require('./streams/FFmpegProcess')

local pack, unpack, char = string.pack, string.unpack, string.char
local wrap, running, yield = coroutine.wrap, coroutine.running, coroutine.yield
local max, random = math.max, math.random
local sleep, now, assertResume = helpers.sleep, helpers.now, helpers.assertResume
local setTimeout, setInterval, clearTimer = helpers.setTimeout, helpers.setInterval, helpers.clearTimer

local GATEWAY_PATH = '/?v=8'
local TIMEOUT = 10000
local GRACE = 5000
local RETRY_DELAY = 1000
local MAX_ATTEMPTS = 5
local REJOIN = {[4006] = true, [4009] = true}
local RECOVERABLE = {[4014] = true, [4022] = true}
local CHANNELS = 2
local SAMPLE_RATE = 48000
local FRAME_DURATION = 20
local FRAME_SIZE = SAMPLE_RATE * FRAME_DURATION / 1000
local PCM_LEN = FRAME_SIZE * CHANNELS
local SILENCE = '\248\255\254'

local MODES = {
	{'aead_aes256_gcm_rtpsize', 'aead_aes256_gcm'},
	{'aead_xchacha20_poly1305_rtpsize', 'aead_xchacha20_poly1305'},
}

local IDENTIFY = 0
local SELECT_PROTOCOL = 1
local READY = 2
local HEARTBEAT = 3
local SESSION_DESCRIPTION = 4
local SPEAKING = 5
local HEARTBEAT_ACK = 6
local RESUME = 7
local HELLO = 8
local RESUMED = 9
local CLIENTS_CONNECT = 11
local CLIENT_DISCONNECT = 13
local DAVE_PREPARE_TRANSITION = 21
local DAVE_EXECUTE_TRANSITION = 22
local DAVE_TRANSITION_READY = 23
local DAVE_PREPARE_EPOCH = 24
local MLS_EXTERNAL_SENDER = 25
local MLS_KEY_PACKAGE = 26
local MLS_PROPOSALS = 27
local MLS_COMMIT_WELCOME = 28
local MLS_ANNOUNCE_COMMIT_TRANSITION = 29
local MLS_WELCOME = 30
local MLS_INVALID_COMMIT_WELCOME = 31

local function isNull(v)
	return v == nil or v == json.null
end

local function resumable(code)
	return not code or code < 4000 or code == 4015
end

local function selectMode(modes)
	for _, mode in ipairs(MODES) do
		if libs.sodium[mode[2]] then
			for _, available in ipairs(modes) do
				if available == mode[1] then return mode end
			end
		end
	end
end

local VoiceConnection, get = class('VoiceConnection')

function VoiceConnection:__init(guildId, client)
	self._guildId = guildId
	self._client = client
	self._waiting = {}
	self._bitrate = 64000
	self._complexity = 5
	self._grace = GRACE
	self._retryDelay = RETRY_DELAY
end

--[=[
@m log
@p level string|integer
@p message string
@op ... any
@d Writes a log line through the client, prefixed with the guild ID.
]=]
function VoiceConnection:log(level, msg, ...)
	return self._client:log(level, 'Voice %s : ' .. msg, self._guildId, ...)
end

--[=[@p guildId string The ID of the guild.]=]
function get:guildId()
	return self._guildId
end

--[=[@p channelId string? The ID of the voice channel.]=]
function get:channelId()
	return self._channelId
end

--[=[@p ready boolean Whether audio can be played.]=]
function get:ready()
	return not not self._ready
end

--[=[@p playing boolean Whether audio is playing.]=]
function get:playing()
	return self._current ~= nil
end

--[=[@p paused boolean Whether playing is paused.]=]
function get:paused()
	return not not self._paused
end

function VoiceConnection:_join(channelId)
	if self._ready and self._channelId == channelId then
		return self
	end
	local shard = self._client:_shardFor(self._guildId)
	if not shard then
		return nil, 'Client is not connected'
	end
	self._channelId = channelId
	if not shard:_updateVoice(self._guildId, channelId) then
		return nil, 'Shard is not ready'
	end
	return self:_wait()
end

function VoiceConnection:_arm(ms, reason)
	if self._timeout then
		clearTimer(self._timeout)
	end
	self._timeout = setTimeout(ms, function()
		self._timeout = nil
		return wrap(self.close)(self, reason)
	end)
end

function VoiceConnection:_wait()
	table.insert(self._waiting, (running()))
	if not self._timeout then
		self:_arm(TIMEOUT, 'Voice connection timed out')
	end
	return yield()
end

function VoiceConnection:_notify(...)
	if self._timeout then
		clearTimer(self._timeout)
		self._timeout = nil
	end
	local waiting = self._waiting
	self._waiting = {}
	for _, thread in ipairs(waiting) do
		assertResume(thread, ...)
	end
end

function VoiceConnection:_stateUpdate(d)
	if isNull(d.channel_id) then
		return self:_cleanup('Disconnected from the voice channel')
	end
	self._sessionId = d.session_id
	self._channelId = d.channel_id
	return self:_start()
end

function VoiceConnection:_serverUpdate(d)
	if isNull(d.endpoint) then return end
	self._server = {token = d.token, endpoint = d.endpoint}
	return self:_start()
end

function VoiceConnection:_start()
	local server = self._server
	if not server or not self._sessionId or self._closed then return end
	self._server = nil
	self._token, self._endpoint = server.token, server.endpoint
	self._ready = false
	self._dave = nil
	self:_arm(TIMEOUT, 'Voice connection timed out')
	local old = self._conn
	if old then
		self._conn = nil
		self:_close(old, 1000)
	end
	return wrap(self._connect)(self, false)
end

function VoiceConnection:_connect(resume)

	local options = assert(websocket.parseUrl('wss://' .. self._endpoint))
	options.pathname = GATEWAY_PATH

	self:log('info', 'Connecting to %s', self._endpoint)
	local success, res, read, write = pcall(websocket.connect, options)
	if not success or not res then
		local err = 'Could not connect: ' .. tostring(success and read or res)
		self:log('warning', err)
		if resume or self._attempts then
			return self:_reconnect(resume)
		end
		return self:_cleanup(err)
	end

	local conn = {write = write, socket = res.socket, mutex = Mutex(), resume = resume}
	self._conn = conn

	for message in read do
		if self._conn ~= conn then break end
		if message.opcode == 1 then
			local payload = json.decode(message.payload)
			self._seq = payload.seq or self._seq
			self:_handle(conn, payload.op, payload.d)
		elseif message.opcode == 2 then
			local seq, op = unpack('>I2B', message.payload)
			self._seq = seq
			self:_handleBinary(conn, op, message.payload:sub(4))
		elseif message.opcode == 8 then
			local a, b = message.payload:byte(1, 2)
			conn.code = a and b and a * 256 + b
			conn.reason = message.payload:sub(3)
		end
	end

	return self:_disconnect(conn)

end

function VoiceConnection:_disconnect(conn)
	if conn.timer then
		clearTimer(conn.timer)
		conn.timer = nil
	end
	if not conn.socket:is_closing() then
		conn.socket:close()
	end
	if self._conn ~= conn then return end
	self._conn = nil
	local code, reason = conn.code, conn.reason
	self:log('info', 'Disconnected (%s %s)', code or 'no close code', reason or '')
	if self._closed then return end
	reason = reason and #reason > 0 and reason or 'Disconnected with close code ' .. tostring(code)
	if resumable(code) and (conn.ready or conn.resume) then
		return self:_reconnect(true)
	elseif REJOIN[code] then
		return self:_reconnect(false)
	elseif RECOVERABLE[code] then
		self._ready = false
		return self:_arm(self._grace, reason)
	end
	return self:_cleanup(reason)
end

function VoiceConnection:_reconnect(resume)
	local attempts = (self._attempts or 0) + 1
	if attempts > MAX_ATTEMPTS then
		return self:_cleanup('Could not reconnect')
	end
	self._attempts = attempts
	if attempts > 1 then
		sleep(self._retryDelay * 2 ^ (attempts - 2))
		if self._closed or self._conn then return end
	end
	if resume then
		self:log('info', 'Resuming, attempt %i', attempts)
		return self:_connect(true)
	end
	self:log('info', 'Rejoining, attempt %i', attempts)
	self._ready = false
	local shard = self._client:_shardFor(self._guildId)
	if shard and shard:_updateVoice(self._guildId, self._channelId) then
		return self:_arm(TIMEOUT, 'Voice connection timed out')
	end
	return self:_reconnect(false)
end

function VoiceConnection:_close(conn, code)
	conn.code = conn.code or code
	return wrap(function()
		conn.mutex:lock()
		conn.write({opcode = 8, payload = char(math.floor(code / 256), code % 256)})
		conn.mutex:unlock()
	end)()
end

--[=[
@e voiceDisconnect
@p guildId string
@p reason string
@d Emitted when a voice connection closes for good: after `close`, after the bot was moved out or kicked, or when reconnecting failed.
]=]
function VoiceConnection:_cleanup(reason)
	if self._closed then return end
	self._closed = true
	self._ready = false
	self:stop()
	local conn = self._conn
	if conn then
		self._conn = nil
		self:_close(conn, 1000)
	end
	if self._udp then
		self._udp:close()
		self._udp = nil
	end
	local client = self._client
	if client._voice[self._guildId] == self then
		client._voice[self._guildId] = nil
	end
	self:log('info', 'Closed: %s', reason)
	client:emit('voiceDisconnect', self._guildId, reason)
	return self:_notify(nil, reason)
end

function VoiceConnection:_send(conn, op, d)
	local message
	if type(d) == 'string' then
		message = {opcode = 2, payload = char(op) .. d}
	else
		message = {opcode = 1, payload = json.encode({op = op, d = d})}
	end
	conn.mutex:lock()
	local success, err = conn.write(message)
	conn.mutex:unlock()
	if not success then
		self:log('error', 'Could not send op %i: %s', op, err)
	end
end

function VoiceConnection:_heartbeat(conn)
	if not conn.acked then
		self:log('warning', 'No heartbeat acknowledgement, reconnecting')
		return self:_disconnect(conn)
	end
	conn.acked = false
	return self:_send(conn, HEARTBEAT, {t = now(), seq_ack = self._seq or -1})
end

function VoiceConnection:_handle(conn, op, d)

	if op == HELLO then
		conn.acked = true
		conn.timer = setInterval(d.heartbeat_interval, function()
			return wrap(self._heartbeat)(self, conn)
		end)
		if conn.resume then
			return self:_send(conn, RESUME, {
				server_id = self._guildId,
				session_id = self._sessionId,
				token = self._token,
				seq_ack = self._seq or -1,
			})
		end
		self._seq = nil
		return self:_send(conn, IDENTIFY, {
			server_id = self._guildId,
			user_id = self._client._user.id,
			session_id = self._sessionId,
			token = self._token,
			max_dave_protocol_version = libs.dave.maxProtocolVersion(),
		})

	elseif op == READY then
		local mode = selectMode(d.modes)
		if not mode then
			return self:_cleanup('No supported encryption mode')
		end
		self._mode = mode
		self._ssrc = d.ssrc
		self._dave = {
			version = 0,
			session = libs.dave.Session(self._client._user.id),
			encryptor = libs.dave.Encryptor(d.ssrc),
		}
		return wrap(self._discover)(self, conn, d.ip, d.port)

	elseif op == SESSION_DESCRIPTION then
		local crypto = libs.sodium[self._mode[2]]
		self._crypto = crypto
		self._key = crypto.key(char(table.unpack(d.secret_key)))
		self._s, self._t, self._n = random(0, 0xFFFF), random(0, 0xFFFFFFFF), 0
		if not self._encoder then
			self._encoder = libs.opus.Encoder(SAMPLE_RATE, CHANNELS)
			self:setBitrate(self._bitrate)
			self:setComplexity(self._complexity)
		end
		conn.ready = true
		self._dave.version = d.dave_protocol_version or 0
		if self._dave.version > 0 then
			self:_daveInit(conn)
		end
		self._ready = true
		self._attempts = nil
		if self._current then
			self:_setSpeaking(true)
		end
		self:log('info', 'Ready (%s, DAVE v%i)', d.mode, self._dave.version)
		return self:_notify(self)

	elseif op == RESUMED then
		conn.ready = true
		self._attempts = nil
		return self:log('info', 'Resumed')

	elseif op == HEARTBEAT_ACK then
		conn.acked = true

	elseif self._dave then
		return self:_handleDave(conn, op, d)

	end

end

function VoiceConnection:_discover(conn, ip, port)
	if self._udp then
		self._udp:close()
	end
	local udp = uv.new_udp()
	self._udp, self._ip, self._port = udp, ip, port
	local thread = running()
	udp:recv_start(function(err, data)
		if err or not data then return end
		udp:recv_stop()
		return assertResume(thread, data)
	end)
	udp:send(pack('>I2I2I4c64I2', 1, 70, self._ssrc, '', 0), ip, port)
	local data = yield()
	if self._conn ~= conn then return end
	return self:_send(conn, SELECT_PROTOCOL, {
		protocol = 'udp',
		data = {
			address = unpack('z', data, 9),
			port = unpack('>I2', data, #data - 1),
			mode = self._mode[1],
		},
	})
end

function VoiceConnection:_handleDave(conn, op, d)
	local dave = self._dave
	if op == CLIENTS_CONNECT then
		for _, id in ipairs(d.user_ids) do
			dave.session:addUser(id)
		end
	elseif op == CLIENT_DISCONNECT then
		dave.session:removeUser(d.user_id)
	elseif op == DAVE_PREPARE_TRANSITION then
		dave.pending = {id = d.transition_id, version = d.protocol_version}
		if d.transition_id == 0 then
			return self:_daveExecute(0)
		end
		return self:_send(conn, DAVE_TRANSITION_READY, {transition_id = d.transition_id})
	elseif op == DAVE_EXECUTE_TRANSITION then
		return self:_daveExecute(d.transition_id)
	elseif op == DAVE_PREPARE_EPOCH then
		if d.epoch == 1 then
			dave.version = d.protocol_version
			return self:_daveInit(conn)
		end
	end
end

function VoiceConnection:_handleBinary(conn, op, data)
	local dave = self._dave
	if not dave then return end
	if op == MLS_EXTERNAL_SENDER then
		return dave.session:setExternalSender(data)
	elseif op == MLS_PROPOSALS then
		local commit = dave.session:processProposals(data)
		if commit then
			return self:_send(conn, MLS_COMMIT_WELCOME, commit)
		end
	elseif op == MLS_ANNOUNCE_COMMIT_TRANSITION or op == MLS_WELCOME then
		local id = unpack('>I2', data)
		local success, ignored
		if op == MLS_WELCOME then
			success = dave.session:processWelcome(data:sub(3))
		else
			success, ignored = dave.session:processCommit(data:sub(3))
		end
		if ignored then return end
		if not success then
			self:log('warning', 'Invalid MLS commit or welcome, rejoining the group')
			self:_send(conn, MLS_INVALID_COMMIT_WELCOME, {transition_id = id})
			return self:_daveInit(conn)
		end
		if id == 0 then
			return self:_daveRatchet()
		end
		dave.pending = {id = id, version = dave.version}
		return self:_send(conn, DAVE_TRANSITION_READY, {transition_id = id})
	end
end

function VoiceConnection:_daveInit(conn)
	local dave = self._dave
	dave.session:init(dave.version, self._channelId)
	local keyPackage = dave.session:keyPackage()
	if keyPackage then
		return self:_send(conn, MLS_KEY_PACKAGE, keyPackage)
	end
end

function VoiceConnection:_daveExecute(id)
	local dave = self._dave
	local pending = dave.pending
	if not pending or pending.id ~= id then return end
	dave.pending = nil
	dave.version = pending.version
	return self:_daveRatchet()
end

function VoiceConnection:_daveRatchet()
	local dave = self._dave
	if dave.version == 0 then return end
	local ratchet = dave.session:keyRatchet()
	dave.encryptor:setKeyRatchet(ratchet)
	dave.ready = ratchet ~= nil
end

function VoiceConnection:_packet(opus, len)
	local dave = self._dave
	if dave.version > 0 and opus ~= SILENCE then
		if dave.ready then
			local code
			opus, code = dave.encryptor:encrypt(opus, len)
			if not opus then
				return nil, 'DAVE encryption failed with code ' .. tostring(code)
			end
			len = code
		else
			opus, len = SILENCE, #SILENCE
		end
	end
	local s, t, n = (self._s + 1) % 0x10000, (self._t + FRAME_SIZE) % 0x100000000, (self._n + 1) % 0x100000000
	self._s, self._t, self._n = s, t, n
	local header = pack('>BBI2I4I4', 0x80, 0x78, s, t, self._ssrc)
	local data, size = self._crypto.encrypt(opus, len, header, #header, self._crypto.nonce(n), self._key)
	if not data then
		return nil, size
	end
	return header .. ffi.string(data, size) .. pack('>I4', n)
end

function VoiceConnection:_sendPacket(opus, len)
	if not self._ready then return true end
	local packet, err = self:_packet(opus, len)
	if not packet then return nil, err end
	self._udp:send(packet, self._ip, self._port)
	return true
end

function VoiceConnection:_setSpeaking(speaking)
	local conn = self._conn
	if conn and conn.ready then
		return self:_send(conn, SPEAKING, {speaking = speaking and 1 or 0, delay = 0, ssrc = self._ssrc})
	end
end

function VoiceConnection:_play(stream, duration)

	if not self._ready then
		return nil, 'Connection is not ready'
	end

	if self._current then
		self._current.replaced = true
	end
	local current = {}
	self._current = current
	self._paused = nil
	self:_setSpeaking(true)

	duration = tonumber(duration) or math.huge
	local elapsed, start, reason = 0, now(), nil

	while true do
		if current.stopped or current.replaced then
			reason = 'stopped'
			break
		elseif elapsed >= duration then
			reason = 'duration reached'
			break
		elseif self._paused then
			sleep(FRAME_DURATION)
			start = start + FRAME_DURATION
		else
			local pcm = stream:read(PCM_LEN)
			if current.stopped or current.replaced then
				reason = 'stopped'
				break
			elseif not pcm then
				reason = 'stream ended'
				break
			end
			local ok, err = self:_sendPacket(self._encoder:encode(pcm, PCM_LEN, FRAME_SIZE, PCM_LEN * 2))
			if not ok then
				reason = err
				break
			end
			elapsed = elapsed + FRAME_DURATION
			sleep(max(start + elapsed - now(), 0))
		end
	end

	if not current.replaced then
		self._current = nil
		for _ = 1, 5 do
			self:_sendPacket(SILENCE, #SILENCE)
			sleep(FRAME_DURATION)
		end
		self:_setSpeaking(false)
	end

	return elapsed, reason

end

--[=[
@m playPCM
@p source string|function|table
@op duration number Stop after these milliseconds.
@r number?
@r string reason
@d Plays 48 kHz stereo 16-bit PCM and waits until it ends: a string, a function that returns two samples per call, or a stream with a `read(bytes)` method. Returns the milliseconds played and why it stopped.
]=]
function VoiceConnection:playPCM(source, duration)
	local stream
	if type(source) == 'string' then
		stream = PCMString(source)
	elseif type(source) == 'function' then
		stream = PCMGenerator(source)
	elseif type(source) == 'table' and type(source.read) == 'function' then
		stream = PCMStream(source)
	else
		return error('Invalid audio source: ' .. tostring(source), 2)
	end
	return self:_play(stream, duration)
end

--[=[
@m playFFmpeg
@p path string
@op duration number Stop after these milliseconds.
@r number?
@r string reason
@d Plays a file or URL through ffmpeg and waits until it ends. Returns the milliseconds played and why it stopped.
]=]
function VoiceConnection:playFFmpeg(path, duration)
	if not self._ready then
		return nil, 'Connection is not ready'
	end
	local stream = FFmpegProcess(path, SAMPLE_RATE, CHANNELS)
	local elapsed, reason = self:_play(stream, duration)
	stream:close()
	return elapsed, reason
end

--[=[
@m pause
@d Pauses playing.
]=]
function VoiceConnection:pause()
	self._paused = true
end

--[=[
@m resume
@d Continues playing.
]=]
function VoiceConnection:resume()
	self._paused = nil
end

--[=[
@m stop
@d Stops playing. The waiting `play` call returns.
]=]
function VoiceConnection:stop()
	if self._current then
		self._current.stopped = true
	end
end

--[=[
@m setBitrate
@p bitrate integer
@d Sets the Opus bitrate in bits per second, default 64000.
]=]
function VoiceConnection:setBitrate(bitrate)
	self._bitrate = bitrate
	if self._encoder then
		self._encoder:set(libs.opus.SET_BITRATE_REQUEST, bitrate)
	end
end

--[=[
@m setComplexity
@p complexity integer
@d Sets the Opus encoder complexity, 0 to 10, default 5.
]=]
function VoiceConnection:setComplexity(complexity)
	self._complexity = complexity
	if self._encoder then
		self._encoder:set(libs.opus.SET_COMPLEXITY_REQUEST, complexity)
	end
end

--[=[
@m close
@op reason string Shown in the `voiceDisconnect` event.
@d Leaves the voice channel.
]=]
function VoiceConnection:close(reason)
	if self._closed then return end
	local shard = self._client:_shardFor(self._guildId)
	if shard then
		shard:_updateVoice(self._guildId, nil)
	end
	return self:_cleanup(reason or 'Closed')
end

return VoiceConnection
