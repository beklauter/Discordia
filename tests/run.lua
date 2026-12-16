local json = require('json')
local uv = require('uv')

local requests, queue, gatewayPath = {}, {}, nil
local answers = {
	['/users/@me'] = {id = '1', username = 'Test', discriminator = '0', bot = true},
	['/gateway/bot'] = {url = 'wss://gateway.test', shards = 1},
	['/oauth2/applications/@me'] = {owner = {id = '2', username = 'Owner', discriminator = '0'}},
}

require('coro-http').request = function(method, url, headers, body)
	local req = {method = method, url = url, raw = body, headers = {}, time = uv.hrtime()}
	for _, header in ipairs(headers) do req.headers[header[1]] = header[2] end
	local payload = body and body:match('^%-%-.-name="payload_json".-\r\n\r\n(.-)\r\n%-%-') or body
	req.body = payload and json.decode(payload, 1, json.null)
	table.insert(requests, req)
	local code, answer = 200, answers[url:match('/v%d+(/[^?]*)')]
	if not answer and #queue > 0 then code, answer = unpack(table.remove(queue, 1)) end
	answer = answer or {id = '99', author = {id = '1'}, embeds = {}, content = ''}
	return {code = code, reason = 'Test', {'Content-Type', 'application/json'}}, json.encode(answer)
end

require('coro-websocket').connect = function(options)
	gatewayPath = options.pathname
	return nil, 'test'
end

local discordia = require('discordia')
local enums = discordia.enums
local classes = discordia.class.classes
local client = discordia.Client({logFile = '', gatewayFile = '', logLevel = 0, autoReconnect = false, routeDelay = 0})

local count = 0

local function same(a, b)
	if type(a) ~= 'table' or type(b) ~= 'table' then return a == b end
	for k, v in pairs(a) do if not same(v, b[k]) then return false end end
	for k in pairs(b) do if a[k] == nil then return false end end
	return true
end

local function check(name, got, want)
	count = count + 1
	if not same(got, want) then
		error(('%s\n  expected: %s\n  received: %s'):format(name, json.encode(want), json.encode(got)), 2)
	end
end

local function last() return requests[#requests] end

local function tests()
	check('gateway version', gatewayPath, '/?v=10&encoding=json')
	check('api version', requests[1].url:match('/api/(v%d+)/'), 'v10')

	local guild = client._guilds:_insert({id = '5', roles = {}, emojis = {}, stickers = {}})
	guild:kickUser('7', 'Grüße & Küsse')
	check('reason is not in the url', last().url, 'https://discord.com/api/v10/guilds/5/members/7')
	check('reason is a header', last().headers['X-Audit-Log-Reason'], 'Gr%C3%BC%C3%9Fe%20%26%20K%C3%BCsse')
	guild:kickUser('7')
	check('no reason, no header', last().headers['X-Audit-Log-Reason'], nil)

	guild:banUser('7', 'Spam', 2)
	check('ban url', last().url, 'https://discord.com/api/v10/guilds/5/bans/7')
	check('ban reason', last().headers['X-Audit-Log-Reason'], 'Spam')
	check('ban deletes in seconds', last().body, {delete_message_seconds = 172800})
	guild:banUser('7')
	check('ban without options', last().body, {})

	local channel = client._private_channels:_insert({id = '10', type = 1, recipients = {{id = '3', username = 'x'}}})
	channel:send({content = 'a', files = {{'a.txt', 'first'}, {'b.txt', 'second'}}})
	check('files[0]', last().raw:match('name="files%[0%]";filename="a.txt"\r\n.-\r\n\r\n(.-)\r\n'), 'first')
	check('files[1]', last().raw:match('name="files%[1%]";filename="b.txt"\r\n.-\r\n\r\n(.-)\r\n'), 'second')
	check('content length', last().headers['Content-Length'], #last().raw)

	local message = channel._messages:_insert({id = '20', author = {id = '1'}, content = 'old'})
	message:setEmbed({title = 'a'})
	check('setEmbed', last().body, {embeds = {{title = 'a'}}})
	message:setEmbed()
	check('setEmbed without embed', last().body, {embeds = json.null})
	message:update({content = 'x', embed = {title = 'b'}})
	check('update with embed', {last().body.embeds, last().body.embed}, {{{title = 'b'}}})
	message:update({content = 'x', embeds = {{title = 'c'}, {title = 'd'}}})
	check('update with embeds', last().body.embeds, {{title = 'c'}, {title = 'd'}})

	local permission = enums.permission
	check('new permission', permission.pinMessages, 2^51)
	check('new permission by value', permission(2^52), 'bypassSlowmode')
	check('all permissions', discordia.Permissions.all():has('setVoiceChannelStatus', 'sendPolls', 'useExternalApps'), true)
	check('poll intents', {enums.gatewayIntent.guildMessagePolls, enums.gatewayIntent.directMessagePolls}, {2^24, 2^25})
	check('components v2 flag', enums.messageFlag.isComponentsV2, 2^15)
	check('poll result message', enums.messageType.pollResult, 46)

	local role = guild._roles:_insert({id = '8', name = 'Mod', permissions = '4503599627371521', position = 1})
	role:enablePermissions('pinMessages')
	check('role permissions are an exact string', last().body.permissions, '6755399441056769')

	local text = guild._text_channels:_insert({id = '11', type = 0, guild_id = '5', permission_overwrites = {}})
	text:getPermissionOverwriteFor(role):allowPermissions('readMessages', 'bypassSlowmode')
	check('new overwrite', last().body, {allow = '4503599627371520', deny = '0', type = 0})

	table.insert(queue, {429, {message = 'You are being rate limited.', retry_after = 0.2, global = false}})
	guild:kickUser('7')
	local waited = (requests[#requests].time - requests[#requests - 1].time) / 1e6
	check('429 waits retry_after seconds', waited >= 190, true)

	local shard = classes.Shard(0, client)
	local sent
	rawset(shard, '_write', function(message) sent = json.decode(message.payload) end)
	client._total_shard_count, client._presence = 1, {}
	shard:identify()
	check('identify properties', sent.d.properties, {os = jit.os, browser = 'Discordia', device = 'Discordia'})

	local connected
	rawset(shard, 'connect', function(_, url) connected = url end)
	check('close code is kept', shard:parseMessage({opcode = 8, payload = '\015\174Disallowed intent(s).'}), nil)
	shard._reconnect = true
	shard:handleDisconnect('wss://gateway.test', '/?v=10&encoding=json')
	check('no reconnect on 4014', connected, nil)
	shard._session_id, shard._resume_url, shard._reconnect = 'abc', 'wss://resume.test', true
	shard:handleDisconnect('wss://gateway.test', '/?v=10&encoding=json')
	check('resume url', connected, 'wss://resume.test')
	shard._close_code, shard._reconnect = 4009, true
	shard:handleDisconnect('wss://resume.test', '/?v=10&encoding=json')
	check('new session on the first url', {connected, shard._session_id}, {'wss://gateway.test'})

	local warned
	client:on('warning', function(msg) warned = msg end)
	for _, k in ipairs({'VOICE_CHANNEL_STATUS_UPDATE', 'MESSAGE_POLL_VOTE_ADD', 'GUILD_SOUNDBOARD_SOUND_CREATE', 'RATE_LIMITED'}) do
		client._events[k]({}, client, shard)
	end
	check('known events without warning', warned, nil)

	print(count .. ' checks ok')
end

coroutine.wrap(function()
	client:run('Bot TEST')
	require('timer').sleep(300)
	local ok, err = xpcall(tests, debug.traceback)
	if not ok then print('FAILED ' .. err) end
	process:exit(ok and 0 or 1)
end)()
