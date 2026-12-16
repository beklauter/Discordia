local json = require('json')
local websocket = require('coro-websocket')
local class = require('../class')
local constants = require('../constants')
local helpers = require('../helpers')
local Mutex = require('../utils/Mutex')

local min, max, random = math.min, math.max, math.random
local sleep, setTimeout, setInterval, clearTimer = helpers.sleep, helpers.setTimeout, helpers.setInterval, helpers.clearTimer
local now, sleepUntil = helpers.now, helpers.sleepUntil

local GATEWAY_PATH = constants.GATEWAY_PATH
local MAX_BACKOFF = 60000
local SEND_LIMIT = constants.GATEWAY_SEND_LIMIT
local SEND_WINDOW = constants.GATEWAY_SEND_WINDOW

local DISPATCH = 0
local HEARTBEAT = 1
local IDENTIFY = 2
local PRESENCE_UPDATE = 3
local VOICE_STATE_UPDATE = 4
local RESUME = 6
local RECONNECT = 7
local INVALID_SESSION = 9
local HELLO = 10
local HEARTBEAT_ACK = 11

local FATAL = {[4004] = true, [4010] = true, [4011] = true, [4012] = true, [4013] = true, [4014] = true}
local NEW_SESSION = {[4007] = true, [4009] = true}

local Shard = class('Shard')

function Shard:__init(id, client)
	self._id = id
	self._client = client
	self._backoff = 0
end

function Shard:log(level, msg, ...)
	return self._client:log(level, 'Shard %i : ' .. msg, self._id, ...)
end

function Shard:connect(url)

	self._url = self._url or url
	url = self._session and self._resumeUrl or self._url

	local options = assert(websocket.parseUrl(url))
	options.pathname = GATEWAY_PATH

	self:log('info', 'Connecting to %s', url)
	local success, res, read, write = pcall(websocket.connect, options)
	if not success or not res then
		self:log('error', 'Could not connect: %s', success and read or res)
		return self:_reconnect()
	end

	local conn = {write = write, socket = res.socket, mutex = Mutex()}
	self._conn = conn

	for message in read do
		if message.opcode == 1 then
			self:_handle(conn, json.decode(message.payload))
		elseif message.opcode == 8 then
			local a, b = message.payload:byte(1, 2)
			conn.code = a and b and a * 256 + b
			conn.reason = message.payload:sub(3)
		end
	end

	return self:_disconnect(conn)

end

function Shard:disconnect()
	self._stopped = true
	local conn = self._conn
	if conn then
		self:_close(conn, 1000)
	end
end

--[=[
@e shardDisconnect
@p shardId integer
@p code integer?
@p reason string?
@d Emitted when a shard's gateway connection closes. The shard reconnects on its own unless the code is fatal.
]=]
function Shard:_disconnect(conn)

	if self._conn ~= conn then return end
	self._conn = nil
	if conn.timer then
		clearTimer(conn.timer)
	end
	if not conn.socket:is_closing() then
		conn.socket:close()
	end

	local code, reason = conn.code, conn.reason
	self:log('info', 'Disconnected (%s %s)', code or 'no close code', reason or '')
	self._client:emit('shardDisconnect', self._id, code, reason)

	if FATAL[code] then
		return self:log('critical', 'Cannot reconnect after close code %i: %s', code, reason)
	elseif self._stopped then
		return
	elseif NEW_SESSION[code] then
		self._session, self._seq = nil, nil
	end

	return self:_reconnect()

end

function Shard:_reconnect()
	local delay = self._backoff
	self._backoff = min(max(delay * 2, 1000), MAX_BACKOFF)
	if delay > 0 then
		self:log('info', 'Reconnecting in %i ms', delay)
		sleep(delay)
		if self._stopped then return end
	end
	return self:connect()
end

function Shard:_close(conn, code)
	conn.code = conn.code or code
	return coroutine.wrap(function()
		conn.mutex:lock()
		conn.write({opcode = 8, payload = string.char(math.floor(code / 256), code % 256)})
		conn.mutex:unlock()
	end)()
end

function Shard:_reserve(conn)
	local t = now()
	if not conn.window or t >= conn.window + SEND_WINDOW then
		conn.window, conn.count = t, 0
	elseif conn.count >= SEND_LIMIT then
		conn.window, conn.count = conn.window + SEND_WINDOW, 0
	end
	conn.count = conn.count + 1
	return conn.window
end

function Shard:_send(conn, op, d)
	if op ~= HEARTBEAT then
		sleepUntil(self:_reserve(conn))
		if self._conn ~= conn then return end
	end
	conn.mutex:lock()
	local success, err = conn.write({opcode = 1, payload = json.encode({op = op, d = d or json.null})})
	conn.mutex:unlock()
	if not success then
		self:log('error', 'Could not send op %i: %s', op, err)
	end
end

function Shard:_heartbeat(conn)
	if not conn.acked then
		self:log('warning', 'No heartbeat acknowledgement, reconnecting')
		conn.code = 4000
		return self:_disconnect(conn)
	end
	conn.acked = false
	return self:_send(conn, HEARTBEAT, self._seq)
end

function Shard:_identify(conn)
	local client = self._client
	client:_waitIdentify(self._id)
	if self._conn ~= conn then return end
	return self:_send(conn, IDENTIFY, {
		token = client._token,
		intents = client._intents,
		shard = {self._id, client._shardCount},
		presence = client:_presence(),
		properties = {os = jit.os, browser = 'Discordia', device = 'Discordia'},
	})
end

--[=[
@e shardReady
@p shardId integer
@d Emitted when a shard has identified. Its guilds are still loading.
]=]
--[=[
@e shardResumed
@p shardId integer
@d Emitted when a shard resumed its session after a reconnect. Missed events are replayed.
]=]
function Shard:_handle(conn, payload)

	local op, d = payload.op, payload.d

	if op == DISPATCH then
		self._seq = payload.s
		local t = payload.t
		if t == 'READY' then
			self._session = d.session_id
			self._resumeUrl = d.resume_gateway_url
			self._backoff = 0
			conn.ready = true
			self:log('info', 'Ready')
			self._client:emit('shardReady', self._id)
		elseif t == 'RESUMED' then
			self._backoff = 0
			conn.ready = true
			self:log('info', 'Resumed')
			self._client:emit('shardResumed', self._id)
		end
		return self._client:_dispatch(t, d, self)

	elseif op == HELLO then
		local interval = d.heartbeat_interval
		conn.acked = true
		conn.timer = setTimeout(interval * random(), function()
			conn.timer = setInterval(interval, function()
				return coroutine.wrap(self._heartbeat)(self, conn)
			end)
			return coroutine.wrap(self._heartbeat)(self, conn)
		end)
		if self._session then
			return coroutine.wrap(self._send)(self, conn, RESUME, {
				token = self._client._token,
				session_id = self._session,
				seq = self._seq,
			})
		else
			return coroutine.wrap(self._identify)(self, conn)
		end

	elseif op == HEARTBEAT_ACK then
		conn.acked = true

	elseif op == HEARTBEAT then
		return coroutine.wrap(self._send)(self, conn, HEARTBEAT, self._seq)

	elseif op == RECONNECT then
		self:log('info', 'Discord requested a reconnect')
		return self:_close(conn, 4000)

	elseif op == INVALID_SESSION then
		self:log('warning', 'Invalid session, %s', d and 'resuming' or 'starting a new session')
		if not d then
			self._session, self._seq = nil, nil
		end
		return self:_close(conn, 4000)

	end

end

function Shard:_updatePresence()
	local conn = self._conn
	if conn and conn.ready then
		return coroutine.wrap(self._send)(self, conn, PRESENCE_UPDATE, self._client:_presence())
	end
end

function Shard:_command(op, d)
	local conn = self._conn
	if not conn or not conn.ready then
		return false
	end
	coroutine.wrap(self._send)(self, conn, op, d)
	return true
end

function Shard:_updateVoice(guildId, channelId)
	return self:_command(VOICE_STATE_UPDATE, {
		guild_id = guildId,
		channel_id = channelId or json.null,
		self_mute = false,
		self_deaf = false,
	})
end

return Shard
