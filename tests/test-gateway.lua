local json = require('json')
local websocket = require('coro-websocket')
local Client = require('../libs/client/Client')
local enums = require('../libs/enums')
local helpers = require('../libs/helpers')
local utils = require('./utils')

local assertEqual = utils.assertEqual
local assertTrue = utils.assertTrue
local assertNil = utils.assertNil
local assertError = utils.assertError
local sleep, now, assertResume = helpers.sleep, helpers.now, helpers.assertResume

local connections = {}

websocket.connect = function(options)

	local conn = {options = options, sent = {}, inbox = {}}

	local function deliver(message)
		if conn.reader then
			local reader = conn.reader
			conn.reader = nil
			return assertResume(reader, message)
		end
		table.insert(conn.inbox, message)
	end

	function conn.push(op, d, t, s)
		return deliver({opcode = 1, payload = json.encode({op = op, d = d or json.null, t = t, s = s})})
	end

	function conn.close(code, reason)
		deliver({opcode = 8, payload = string.char(math.floor(code / 256), code % 256) .. reason})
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
		else
			table.insert(conn.sent, (json.decode(message.payload)))
		end
		return true
	end

	local socket = {}
	function socket.is_closing() return conn.socketClosed end
	function socket.close() conn.socketClosed = true end

	table.insert(connections, conn)
	return {socket = socket}, read, write

end

local function last(conn)
	return conn.sent[#conn.sent]
end

local client = Client({logLevel = 0})
rawset(client._api, 'getBotGateway', function()
	return {url = 'wss://gateway.discord.gg', shards = 2, session_start_limit = {remaining = 1000, reset_after = 0, max_concurrency = 2}}
end)

local events = {}
for _, name in ipairs({'shardReady', 'shardResumed', 'shardDisconnect', 'dispatch'}) do
	client:on(name, function(...) table.insert(events, {name, ...}) end)
end

local function lastEvent(name)
	for i = #events, 1, -1 do
		if events[i][1] == name then return events[i] end
	end
end

coroutine.wrap(function()

	assertError(function() client:setStatus('busy') end, 'invalid status: busy')
	client:setStatus('dnd')
	client:run('Bot TOKEN')
	assertEqual(#connections, 2)
	local a, b = connections[1], connections[2]
	assertEqual(a.options.host, 'gateway.discord.gg')
	assertEqual(a.options.pathname, '/?v=10&encoding=json')

	a.push(10, {heartbeat_interval = 100})
	local identify = last(a)
	assertEqual(identify.op, 2)
	assertEqual(identify.d.token, 'TOKEN')
	assertEqual(identify.d.shard[1], 0)
	assertEqual(identify.d.shard[2], 2)
	assertEqual(identify.d.presence.status, 'dnd')
	assertTrue(bit.band(identify.d.intents, enums.gatewayIntent.guilds) ~= 0)
	assertEqual(bit.band(identify.d.intents, enums.gatewayIntent.messageContent), 0)

	b.push(10, {heartbeat_interval = 100})
	assertEqual(last(b).d.shard[1], 1)
	assertTrue(client._identifyTimes[0] - now() > 4900)

	b.push(0, {session_id = 'def', resume_gateway_url = 'wss://resume.discord.gg', user = {id = '9'}, guilds = {}}, 'READY', 1)
	b.push(9, false)
	assertEqual(b.closeCode, 4000)
	assertNil(client._shards[1]._session)
	assertEqual(#connections, 3)
	assertEqual(connections[3].options.host, 'gateway.discord.gg')

	a.push(0, {session_id = 'abc', resume_gateway_url = 'wss://resume.discord.gg', user = {id = '9'}, guilds = {}}, 'READY', 1)
	assertEqual(lastEvent('shardReady')[2], 0)
	assertEqual(lastEvent('dispatch')[2], 'READY')

	local sent = #connections[3].sent
	client:setActivity('Lua')
	assertEqual(last(a).op, 3)
	assertEqual(last(a).d.status, 'dnd')
	assertEqual(last(a).d.activities[1].name, 'Lua')
	assertEqual(last(a).d.activities[1].type, 0)
	assertEqual(#connections[3].sent, sent)

	sleep(110)
	assertEqual(last(a).op, 1)
	assertEqual(last(a).d, 1)
	a.push(11)

	a.push(0, {id = '5'}, 'GUILD_CREATE', 2)
	local event = lastEvent('dispatch')
	assertEqual(event[2], 'GUILD_CREATE')
	assertEqual(event[3].id, '5')
	assertEqual(event[4], 0)

	a.push(1)
	assertEqual(last(a).op, 1)
	assertEqual(last(a).d, 2)

	sleep(250)
	assertTrue(a.socketClosed)
	assertEqual(#connections, 4)
	local c = connections[4]
	assertEqual(c.options.host, 'resume.discord.gg')

	c.push(10, {heartbeat_interval = 100})
	assertEqual(last(c).op, 6)
	assertEqual(last(c).d.session_id, 'abc')
	assertEqual(last(c).d.seq, 2)
	c.push(0, nil, 'RESUMED', 3)
	assertEqual(lastEvent('shardResumed')[2], 0)
	assertEqual(client._shards[0]._seq, 3)

	c.push(7)
	assertEqual(c.closeCode, 4000)
	assertEqual(#connections, 5)
	local d = connections[5]
	assertEqual(d.options.host, 'resume.discord.gg')

	d.push(10, {heartbeat_interval = 100})
	d.push(0, nil, 'RESUMED', 4)
	d.close(4014, 'Disallowed intent(s).')
	sleep(50)
	assertEqual(#connections, 5)
	event = lastEvent('shardDisconnect')
	assertEqual(event[3], 4014)
	assertEqual(event[4], 'Disallowed intent(s).')

	client:stop()
	assertEqual(connections[3].closeCode, 1000)

	local shard = client._shards[1]
	shard._stopped = nil
	local connect = websocket.connect
	websocket.connect = function() error('Missing server response') end
	coroutine.wrap(shard.connect)(shard)
	websocket.connect = connect
	shard._stopped = true
	assertTrue(shard._backoff > 0)

end)()
