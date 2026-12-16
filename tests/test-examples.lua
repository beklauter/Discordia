local json = require('json')
local http = require('coro-http')
local discordia = require('../init')
local utils = require('./utils')

local assertEqual = utils.assertEqual
local assertTrue = utils.assertTrue
local assertNil = utils.assertNil

local Date, Time = discordia.Date, discordia.Time
local enums = discordia.enums

local requests, routes, logs = {}, {}, {}
local BOT = {id = '10', username = 'bot', bot = true}

local function route(method, pattern, fn)
	table.insert(routes, {method, '^' .. pattern .. '$', fn})
end

local function multipart(raw)
	local payload = raw:match('name="payload_json"\r\nContent%-Type: application/json\r\n\r\n(.-)\r\n%-%-')
	local files = {}
	for name, content in raw:gmatch('filename="([^"]+)"\r\n.-\r\n\r\n(.-)\r\n%-%-') do
		files[name] = content
	end
	return payload and json.decode(payload), files
end

local original = http.request
http.request = function(method, url, headers, body)
	local req = {method = method, url = url, raw = body, headers = {}}
	for _, header in ipairs(headers) do req.headers[header[1]] = header[2] end
	if req.headers['Authorization'] ~= 'Bot EXAMPLE' then
		return original(method, url, headers, body)
	end
	req.path, req.query = url:match('^https://discord%.com/api/v10([^?]+)%??(.*)$')
	local contentType = req.headers['Content-Type'] or ''
	if contentType:find('^application/json') then
		req.body = json.decode(body)
	elseif contentType:find('^multipart/form%-data') then
		req.body, req.files = multipart(body)
	end
	table.insert(requests, req)
	for _, r in ipairs(routes) do
		if r[1] == method and req.path:find(r[2]) then
			local code, data = r[3](req, req.path:match(r[2]))
			if code == 204 then
				return {code = 204, reason = 'No Content'}, ''
			end
			return {code = code, reason = 'Test', {'Content-Type', 'application/json'}}, json.encode(data)
		end
	end
	req.unknown = true
	return {code = 404, reason = 'Not Found', {'Content-Type', 'application/json'}}, json.encode({code = 0, message = 'No fake route'})
end

local function message(id, channelId, payload)
	return {id = id, channel_id = channelId, content = payload and payload.content or '', author = BOT, timestamp = Date():toISO(), embeds = {}, attachments = {}}
end

route('PUT', '/applications/20/commands', function(req) return 200, req.body end)
route('POST', '/interactions/%d+/TOKEN/callback', function() return 204 end)
route('PATCH', '/webhooks/20/TOKEN/messages/@original', function(req) return 200, message('700', '2', req.body) end)
route('POST', '/channels/(%d+)/messages', function(req, channelId) return 200, message('500', channelId, req.body) end)
route('PATCH', '/channels/(%d+)/messages/(%d+)', function(req, channelId, id) return 200, message(id, channelId, req.body) end)
route('PUT', '/channels/%d+/messages/%d+/reactions/.+/@me', function() return 204 end)
route('DELETE', '/channels/%d+/messages/%d+', function() return 204 end)
route('POST', '/channels/%d+/messages/bulk%-delete', function() return 204 end)
route('DELETE', '/guilds/1/members/6', function() return 403, {code = 50013, message = 'Missing Permissions'} end)
route('DELETE', '/guilds/1/members/%d+', function() return 204 end)
route('PUT', '/guilds/1/bans/%d+', function() return 204 end)
route('GET', '/guilds/1/members/(%d+)', function(_, id) return 200, {user = {id = id, username = 'user' .. id}, roles = {}, joined_at = Date():toISO()} end)
route('PATCH', '/guilds/1/members/(%d+)', function(req, id)
	return 200, {user = {id = id, username = 'user' .. id}, roles = {}, joined_at = Date():toISO(), communication_disabled_until = req.body.communication_disabled_until}
end)

local now = Date()
local history = {
	message((now - Time.fromMinutes(1)):toSnowflake(), '2', {content = 'a'}),
	message((now - Time.fromDays(1)):toSnowflake(), '2', {content = 'b'}),
	message((now - Time.fromDays(20)):toSnowflake(), '2', {content = 'c'}),
}
route('GET', '/channels/2/messages', function(req)
	local limit = tonumber(req.query:match('limit=(%d+)'))
	return 200, {unpack(history, 1, limit)}
end)

local fakeTimer = setmetatable({sleep = function() end}, {__index = require('timer')})

local function load(name)

	local client
	local fake = setmetatable({Client = function(options)
		client = discordia.Client(options)
		rawset(client, 'log', function(_, level, msg, ...)
			table.insert(logs, {level, msg:format(...)})
		end)
		rawset(client, 'run', function(self, token)
			assertEqual(token, 'EXAMPLE')
			self._api:setToken(token)
			self._shardCount = 1
			self._shards[0] = {_id = 0}
		end)
		return client
	end}, {__index = discordia})

	local env = setmetatable({
		require = function(module)
			if module == 'discordia' then return fake end
			if module == 'timer' then return fakeTimer end
			return require(module)
		end,
		os = setmetatable({getenv = function(key)
			assertEqual(key, 'DISCORD_TOKEN')
			return 'EXAMPLE'
		end}, {__index = os}),
	}, {__index = _G})

	local chunk = assert(loadfile(module.dir .. '/../examples/' .. name .. '.lua'))
	setfenv(chunk, env)()
	assertEqual(client._api._token, 'Bot EXAMPLE')

	local shard = client._shards[0]
	local function dispatch(event, d)
		client:_dispatch(event, d, shard)
	end

	dispatch('READY', {user = BOT, guilds = {{id = '1', unavailable = true}}, application = {id = '20'}, session_id = 's'})
	dispatch('GUILD_CREATE', {
		id = '1', name = 'Test', owner_id = '3', system_channel_id = '2', roles = {{id = '1', name = '@everyone', permissions = '0', position = 0}},
		channels = {{id = '2', type = 0, guild_id = '1', name = 'general'}, {id = '9', type = 2, guild_id = '1', name = 'Voice'}},
		members = {{user = {id = '3', username = 'alice'}, roles = {}, joined_at = '2024-01-01T00:00:00.000000+00:00'}},
		voice_states = {{user_id = '3', channel_id = '9', session_id = 'v'}},
		emojis = {}, stickers = {},
	})

	local count = 0
	local function interact(d)
		count = count + 1
		d.id, d.token, d.application_id, d.version = tostring(900 + count), 'TOKEN', '20', 1
		d.guild_id, d.channel_id = d.guild_id or '1', d.channel_id or '2'
		d.member = d.member or {user = {id = '3', username = 'alice'}, roles = {}, joined_at = '2024-01-01T00:00:00.000000+00:00', permissions = '0'}
		d.type = d.type or enums.interactionType.applicationCommand
		d.app_permissions, d.entitlements = '0', {}
		dispatch('INTERACTION_CREATE', d)
	end

	return client, dispatch, interact

end

local function last()
	return requests[#requests]
end

local function command(name, options)
	return {data = {id = '1', name = name, type = 1, options = options}}
end

local function check(method, path)
	local req = last()
	assertEqual(req.method .. ' ' .. req.path, method .. ' ' .. path)
	return req.body, req
end

local function answer(callbackType)
	local req = last()
	assertEqual(req.method, 'POST')
	assertTrue(req.path:find('^/interactions/%d+/TOKEN/callback$') ~= nil)
	assertEqual(req.body.type, callbackType)
	return req.body.data, req
end

local callback = enums.interactionCallbackType
local EPHEMERAL = 64

coroutine.wrap(function()

	do
		local client, dispatch = load('ping')
		assertEqual(client._intents, 1 + 512 + 32768)
		local function say(content, author)
			dispatch('MESSAGE_CREATE', {id = '600', channel_id = '2', guild_id = '1', content = content, author = author or {id = '3', username = 'alice'}})
		end
		say('!ping')
		assertEqual(requests[#requests - 1].body.content, 'Pong!')
		assertEqual(requests[#requests - 1].body.message_reference.message_id, '600')
		local body = check('PATCH', '/channels/2/messages/500')
		assertTrue(body.content:find('^Pong! %d+ ms$') ~= nil)
		say('!react')
		check('PUT', '/channels/2/messages/600/reactions/%F0%9F%91%8B/@me')
		local before = #requests
		say('!ping', BOT)
		say('hello')
		assertEqual(#requests, before)
	end

	do
		local _, _, interact = load('slash-commands')
		local body = check('PUT', '/applications/20/commands')
		assertEqual(#body, 6)
		local option = enums.applicationCommandOptionType

		interact({type = enums.interactionType.applicationCommandAutocomplete, data = {id = '1', name = 'fruit', type = 1, options = {{type = option.string, name = 'name', value = 'ap', focused = true}}}})
		local data, req = answer(callback.applicationCommandAutocompleteResult)
		assertEqual(#data.choices, 3)
		assertEqual(data.choices[3].value, 'Grape')

		interact(command('hello'))
		assertEqual(answer(callback.channelMessageWithSource).content, 'Hello, <@3>!')

		interact(command('userinfo'))
		local embed = answer(callback.channelMessageWithSource).embeds[1]
		assertEqual(embed.title, 'alice')
		assertEqual(embed.color, 0x5865F2)
		assertEqual(embed.fields[2].value, '<t:1704067200:R>')
		assertTrue(embed.timestamp:find('Z$') ~= nil)

		interact(command('userinfo', {{type = option.user, name = 'user', value = '5'}}))
		assertEqual(answer(callback.channelMessageWithSource).embeds[1].title, 'user5')
		assertEqual(requests[#requests - 1].path, '/guilds/1/members/5')

		interact(command('roll', {{type = option.integer, name = 'sides', value = 20}}))
		assertTrue(answer(callback.channelMessageWithSource).content:find('^🎲 %d+ %(1 to 20%)$') ~= nil)

		interact(command('fruit', {{type = option.string, name = 'name', value = 'Mango'}}))
		data = answer(callback.channelMessageWithSource)
		assertEqual(data.content, 'You picked Mango')
		assertEqual(data.flags, EPHEMERAL)

		interact(command('slow'))
		assertEqual(check('PATCH', '/webhooks/20/TOKEN/messages/@original').content, 'Done after three seconds.')
		assertEqual(requests[#requests - 1].body.type, callback.deferredChannelMessageWithSource)

		interact(command('export'))
		data, req = answer(callback.channelMessageWithSource)
		assertEqual(data.content, 'Here is the list.')
		assertTrue(req.files['fruits.txt']:find('^Apple\nApricot') ~= nil)
	end

	do
		local _, _, interact = load('components')
		local componentType = enums.messageComponentType

		interact(command('counter'))
		local data = answer(callback.channelMessageWithSource)
		assertEqual(data.content, 'Count: 0')
		assertEqual(#data.components[1].components, 3)
		assertNil(data.flags)

		local function click(id, content, values)
			interact({type = enums.interactionType.messageComponent, message = message('800', '2', {content = content}),
				data = {custom_id = id, component_type = values and componentType.stringSelect or componentType.button, values = values}})
		end
		click('counter:1', 'Count: 4')
		assertEqual(answer(callback.updateMessage).content, 'Count: 5')
		click('counter:-1', 'Count: 0')
		assertEqual(answer(callback.updateMessage).content, 'Count: -1')
		click('counter:-1', 'Count: -1')
		assertEqual(answer(callback.updateMessage).content, 'Count: -2')
		click('counter:reset', 'Count: 7')
		assertEqual(answer(callback.updateMessage).content, 'Count: 0')

		interact(command('color'))
		assertEqual(answer(callback.channelMessageWithSource).components[1].components[1].type, componentType.stringSelect)
		click('color', 'Pick a color:', {'green'})
		data = answer(callback.updateMessage)
		assertEqual(data.embeds[1].color, 0x57F287)
		assertEqual(#data.components, 0)
		assertTrue(last().raw:find('"components":[]', 1, true) ~= nil)

		interact(command('feedback'))
		data = answer(callback.modal)
		assertEqual(data.custom_id, 'feedback')
		assertEqual(data.components[1].type, componentType.label)

		interact({type = enums.interactionType.modalSubmit, data = {custom_id = 'feedback', components = {
			{type = componentType.label, id = 1, component = {type = componentType.textInput, id = 2, custom_id = 'subject', value = 'Hi'}},
			{type = componentType.label, id = 3, component = {type = componentType.textInput, id = 4, custom_id = 'message', value = ''}},
			{type = componentType.label, id = 5, component = {type = componentType.stringSelect, id = 6, custom_id = 'rating', values = {'⭐⭐'}}},
		}}})
		data = answer(callback.channelMessageWithSource)
		assertEqual(data.flags, EPHEMERAL)
		assertEqual(data.embeds[1].title, 'Hi')
		assertEqual(data.embeds[1].description, '*No message*')
		assertEqual(data.embeds[1].fields[1].value, '⭐⭐')
	end

	do
		local _, _, interact = load('components-v2')
		interact(command('profile'))
		local data = answer(callback.channelMessageWithSource)
		assertEqual(data.flags, 32768)
		local container = data.components[1]
		assertEqual(container.type, enums.messageComponentType.container)
		assertEqual(container.accent_color, 0x5865F2)
		assertTrue(container.components[1].accessory.media.url:find('^https://cdn%.discordapp%.com/') ~= nil)
		assertEqual(container.components[1].components[1].content, '## alice')
	end

	do
		local _, _, interact = load('moderation')
		local body = check('PUT', '/applications/20/commands')
		assertEqual(body[1].default_member_permissions, '2')
		assertEqual(body[2].default_member_permissions, '4')
		assertEqual(body[3].default_member_permissions, '1099511627776')
		assertEqual(body[4].default_member_permissions, '8192')
		local option = enums.applicationCommandOptionType
		local function user(id) return {type = option.user, name = 'user', value = id} end

		interact(command('kick', {user('5'), {type = option.string, name = 'reason', value = 'Spam & more'}}))
		assertEqual(answer(callback.channelMessageWithSource).content, 'Kicked <@5>.')
		local req = requests[#requests - 1]
		assertEqual(req.method .. ' ' .. req.path, 'DELETE /guilds/1/members/5')
		assertEqual(req.headers['X-Audit-Log-Reason'], 'Spam%20%26%20more')

		interact(command('kick', {user('6')}))
		assertEqual(answer(callback.channelMessageWithSource).content, 'That did not work: HTTP Error 50013 : Missing Permissions')
		assertEqual(requests[#requests - 1].headers['X-Audit-Log-Reason'], 'By%20alice')

		interact(command('ban', {user('5'), {type = option.integer, name = 'delete_days', value = 2}}))
		assertEqual(requests[#requests - 1].body.delete_message_seconds, 172800)

		interact(command('timeout', {user('7'), {type = option.integer, name = 'minutes', value = 10}}))
		assertEqual(answer(callback.channelMessageWithSource).content, '<@7> is timed out for 10 minutes.')
		req = requests[#requests - 1]
		assertEqual(req.method .. ' ' .. req.path, 'PATCH /guilds/1/members/7')
		local untilDate = Date.fromISO(req.body.communication_disabled_until)
		assertTrue(math.abs((untilDate - Date()):toSeconds() - 600) < 5)

		interact(command('purge', {{type = option.integer, name = 'amount', value = 3}}))
		assertEqual(answer(callback.channelMessageWithSource).content, 'Deleted 2 messages.')
		req = requests[#requests - 1]
		assertEqual(req.method .. ' ' .. req.path, 'POST /channels/2/messages/bulk-delete')
		assertEqual(#req.body.messages, 2)
		assertEqual(requests[#requests - 2].query, 'limit=3')

		interact(command('purge', {{type = option.integer, name = 'amount', value = 1}}))
		assertEqual(answer(callback.channelMessageWithSource).content, 'Deleted 1 message.')
		assertEqual(requests[#requests - 1].method .. ' ' .. requests[#requests - 1].path, 'DELETE /channels/2/messages/' .. history[1].id)
	end

	do
		local client, dispatch = load('welcome')
		assertEqual(client._intents, 1 + 2)
		dispatch('GUILD_MEMBER_ADD', {guild_id = '1', user = {id = '5', username = 'bob'}, roles = {}, joined_at = Date():toISO()})
		local body = check('POST', '/channels/2/messages')
		assertEqual(body.content, 'Welcome <@5>!')
		assertEqual(body.embeds[1].title, 'Welcome to Test')
		assertEqual(body.allowed_mentions.users[1], '5')
		dispatch('GUILD_MEMBER_REMOVE', {guild_id = '1', user = {id = '5', username = 'bob'}})
		assertEqual(check('POST', '/channels/2/messages').content, 'bob left the server.')
	end

	do
		local client, _, interact = load('voice')
		local voice = {}
		function voice.playFFmpeg(_, path) voice.played = path return 1000, 'stream ended' end
		function voice.close() voice.closed = true client._voice['1'] = nil end
		function voice.pause() voice.paused = true end
		function voice.resume() voice.paused = false end
		rawset(client, '_joinVoice', function(_, guildId, channelId)
			voice.channelId = channelId
			client._voice[guildId] = voice
			return voice
		end)

		interact(command('play'))
		assertEqual(check('PATCH', '/webhooks/20/TOKEN/messages/@original').content, 'Playing song.mp3 in <#9>')
		assertEqual(voice.channelId, '9')
		assertEqual(voice.played, 'song.mp3')
		assertTrue(voice.closed)

		interact({data = {id = '1', name = 'play', type = 1}, member = {user = {id = '4', username = 'dave'}, roles = {}, permissions = '0'}})
		assertEqual(answer(callback.channelMessageWithSource).content, 'Join a voice channel first.')

		interact(command('pause'))
		assertEqual(answer(callback.channelMessageWithSource).content, 'Nothing is playing.')
		client._voice['1'] = voice
		interact(command('pause'))
		assertEqual(answer(callback.channelMessageWithSource).content, 'Paused.')
		assertTrue(voice.paused)
		interact(command('pause'))
		assertEqual(answer(callback.channelMessageWithSource).content, 'Playing again.')
		assertEqual(voice.paused, false)
		voice.closed = nil
		interact(command('stop'))
		assertTrue(voice.closed)
	end

	for _, req in ipairs(requests) do
		assertNil(req.unknown and req.method .. ' ' .. req.path)
	end
	for _, entry in ipairs(logs) do
		if entry[2] ~= '403 - Test : DELETE https://discord.com/api/v10/guilds/1/members/6' then
			assertNil((entry[1] == 'error' or entry[1] == 'critical') and entry[2] or nil)
		end
	end

end)()

return requests
