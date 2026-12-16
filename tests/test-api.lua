local json = require('json')
local uv = require('uv')
local Client = require('../libs/client/Client')
local enums = require('../libs/enums')
local utils = require('./utils')

local assertEqual = utils.assertEqual
local assertTrue = utils.assertTrue
local assertError = utils.assertError

local requests, responses = {}, {}

require('coro-http').request = function(method, url, headers, body)
	local req = {method = method, url = url, raw = body, headers = {}, time = uv.hrtime() / 1e6}
	for _, header in ipairs(headers) do req.headers[header[1]] = header[2] end
	table.insert(requests, req)
	local answer = table.remove(responses, 1) or {200, {}, {id = '1'}}
	local res = {code = answer[1], reason = 'Test', {'Content-Type', 'application/json'}}
	for k, v in pairs(answer[2]) do table.insert(res, {k, v}) end
	return res, json.encode(answer[3])
end

local function last()
	return requests[#requests]
end

local function respond(code, headers, data)
	table.insert(responses, {code, headers, data})
end

local client = Client({logLevel = 0})
local api = client._api
api:setToken('TOKEN')

local function run(fn)
	return coroutine.wrap(fn)()
end

local count = 0
for k in pairs(getmetatable(api)) do
	if type(k) == 'string' and k:find('^%l') then count = count + 1 end
end
assertTrue(count > 250)

assertEqual(enums.guildScheduledEventStatus.active, 2)
assertEqual(enums.locale.enUs, 'en-US')
assertEqual(enums.oauth2Scope.bot, 'bot')

run(function()

	api:addMyMessageReaction('1', '2', '🔥')
	assertEqual(last().method, 'PUT')
	assertEqual(last().url, 'https://discord.com/api/v10/channels/1/messages/2/reactions/%F0%9F%94%A5/@me')
	assertEqual(last().headers['Authorization'], 'Bot TOKEN')
	assertEqual(last().raw, '{}')

	assertError(function() api:addMyMessageReaction('1', nil, 'x') end, 'missing path parameter: message_id')

	api:banUserFromGuild('5', '7', {delete_message_seconds = 60}, 'Grüße & Küsse')
	assertEqual(last().url, 'https://discord.com/api/v10/guilds/5/bans/7')
	assertEqual(last().headers['X-Audit-Log-Reason'], 'Gr%C3%BC%C3%9Fe%20%26%20K%C3%BCsse')
	assertEqual(json.decode(last().raw).delete_message_seconds, 60)

	api:unbanUserFromGuild('5', '7')
	assertEqual(last().method, 'DELETE')
	assertEqual(last().raw, nil)
	assertEqual(last().headers['X-Audit-Log-Reason'], nil)

	api:listGuildBans('5', {limit = 10})
	assertEqual(last().url, 'https://discord.com/api/v10/guilds/5/bans?limit=10')
	assertEqual(last().raw, nil)

	api:createChannelInvite('1', {})
	assertEqual(last().raw, '{}')
	api:bulkSetApplicationCommands('2', {})
	assertEqual(last().raw, '[]')
	api:bulkSetApplicationCommands('2', {{name = 'a', description = 'b'}})
	assertEqual(json.decode(last().raw)[1].name, 'a')

	api:createMessage('1', {content = 'a'}, {{'a.txt', 'first'}, {'b.txt', 'second'}})
	local raw = last().raw
	assertEqual(raw:match('name="payload_json"\r\nContent%-Type: application/json\r\n\r\n(.-)\r\n'), '{"content":"a"}')
	assertEqual(raw:match('name="files%[0%]"; filename="a.txt"\r\n.-\r\n\r\n(.-)\r\n'), 'first')
	assertEqual(raw:match('name="files%[1%]"; filename="b.txt"\r\n.-\r\n\r\n(.-)\r\n'), 'second')
	assertEqual(last().headers['Content-Length'], #raw)
	assertTrue(last().headers['Content-Type']:find('^multipart/form%-data; boundary=') ~= nil)

	api:createGuildSticker('5', {name = 'cat', tags = 'cat', file = {'cat.png', 'PNG'}})
	raw = last().raw
	assertEqual(raw:match('name="name"\r\n\r\n(.-)\r\n'), 'cat')
	assertEqual(raw:match('name="file"; filename="cat.png"\r\n.-\r\n\r\n(.-)\r\n'), 'PNG')

	respond(400, {}, {code = 50035, message = 'Invalid Form Body', errors = {
		embeds = {['0'] = {title = {_errors = {{code = 'BASE_TYPE_MAX_LENGTH', message = 'Must be 256 or fewer in length.'}}}}},
	}})
	local data, err = api:createMessage('1', {content = 'a'})
	assertEqual(data, nil)
	assertEqual(err, 'HTTP Error 50035 : Invalid Form Body\n\tBASE_TYPE_MAX_LENGTH in embeds[0].title : Must be 256 or fewer in length.')

	respond(200, {['X-RateLimit-Bucket'] = 'abc', ['X-RateLimit-Remaining'] = '0', ['X-RateLimit-Reset-After'] = '0.2'}, {})
	api:getGuild('5')
	local t = last().time
	api:getGuild('6')
	assertTrue(last().time - t < 100)
	collectgarbage()
	collectgarbage()
	api:getGuild('5')
	assertTrue(last().time - t >= 190)

	respond(429, {}, {message = 'You are being rate limited.', retry_after = 0.2, global = false})
	t = uv.hrtime() / 1e6
	data = api:getChannel('1')
	assertEqual(data.id, '1')
	assertTrue(last().time - t >= 190)

	respond(502, {}, {})
	t = uv.hrtime() / 1e6
	data = api:getChannel('1')
	assertEqual(data.id, '1')
	assertTrue(last().time - t >= 990)

	respond(429, {}, {message = 'You are being rate limited.', retry_after = 0.2, global = true})
	t = uv.hrtime() / 1e6
	run(function() api:getUser('3') end)
	api:getChannel('2')
	assertTrue(uv.hrtime() / 1e6 - t >= 190)


end)
