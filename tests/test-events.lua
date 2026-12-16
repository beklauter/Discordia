local json = require('json')
local Client = require('../libs/client/Client')
local utils = require('./utils')

local assertEqual = utils.assertEqual
local assertTrue = utils.assertTrue
local assertFalse = utils.assertFalse
local assertNil = utils.assertNil

local client = Client({logLevel = 0})
local shard = {_id = 0}
client._shards[0] = shard

local calls = {}
local function stub(name, result)
	rawset(client._api, name, function(_, ...)
		table.insert(calls, {name, ...})
		if type(result) == 'function' then
			return result(...)
		end
		return result
	end)
end

local function lastCall()
	return calls[#calls]
end

stub('createMessage', function(channelId, body)
	return {id = '51', channel_id = channelId, content = body.content, author = {id = '10', username = 'bot'}}
end)
stub('updateMessage', function(channelId, id, body)
	return {id = id, channel_id = channelId, content = body.content}
end)
stub('deleteMessage', {})
stub('addMyMessageReaction', {})
stub('deleteGuildMember', nil)
stub('getUser', function(id) return {id = id, username = 'bob'} end)
stub('getChannel', function() return nil, 'HTTP Error 404 : Unknown Channel' end)

local events = {}
for _, name in ipairs({'ready', 'guildAvailable', 'guildUnavailable', 'guildDelete', 'channelDelete', 'roleDelete', 'memberUpdate', 'memberLeave', 'messageCreate', 'messageDelete'}) do
	client:on(name, function(...) events[name] = {...} end)
end

local function dispatch(t, d)
	return client:_dispatch(t, d, shard)
end

coroutine.wrap(function()

	dispatch('READY', {user = {id = '10', username = 'bot'}, guilds = {{id = '1', unavailable = true}}})
	assertEqual(client.user.username, 'bot')
	assertNil(events.ready)

	dispatch('GUILD_CREATE', {
		id = '1', name = 'G', member_count = 5,
		channels = {{id = '2', name = 'general', type = 0}},
		roles = {{id = '1', name = '@everyone'}, {id = '4', name = 'Mod'}},
		members = {{user = {id = '3', username = 'alice', global_name = 'Alice'}, nick = 'Al', roles = {'4'}}},
	})
	assertEqual(events.guildAvailable[1].name, 'G')
	assertTrue(events.ready ~= nil)

	local guild = client:getGuild('1')
	assertEqual(guild.memberCount, 5)
	assertEqual(#guild:getChannels(), 1)
	assertEqual(#guild:getRoles(), 2)
	assertEqual(guild:getRole('4').name, 'Mod')
	assertEqual(client:getChannel('2').guildId, '1')
	assertEqual(client:getChannel('2').mention, '<#2>')

	local member = guild:getMember('3')
	assertEqual(member.name, 'Al')
	assertEqual(member.user.name, 'Alice')
	assertTrue(member:hasRole('4'))
	assertFalse(member:hasRole('1'))

	dispatch('GUILD_UPDATE', {id = '1', name = 'H', roles = {{id = '1', name = '@everyone'}}})
	assertEqual(guild.name, 'G')
	assertEqual(client:getGuild('1').name, 'H')
	assertEqual(client:getGuild('1').memberCount, 5)

	dispatch('GUILD_MEMBER_UPDATE', {guild_id = '1', user = {id = '3', username = 'alice'}, nick = 'Ally'})
	assertEqual(member.name, 'Al')
	assertEqual(events.memberUpdate[1].name, 'Ally')
	assertTrue(events.memberUpdate[1]:hasRole('4'))

	dispatch('MESSAGE_CREATE', {
		id = '50', channel_id = '2', guild_id = '1', content = '!ping',
		author = {id = '3', username = 'alice'}, member = {nick = 'Al', roles = {}},
	})
	local message = events.messageCreate[1]
	assertEqual(message.content, '!ping')
	assertEqual(message.author.id, '3')
	assertEqual(message.member.name, 'Al')
	assertEqual(message.member.guildId, '1')
	assertEqual(message:getChannel().name, 'general')
	assertEqual(message:getGuild().name, 'H')

	local reply = message:reply('pong')
	assertEqual(lastCall()[1], 'createMessage')
	assertEqual(lastCall()[2], '2')
	assertEqual(lastCall()[3].content, 'pong')
	assertEqual(lastCall()[3].message_reference.message_id, '50')
	assertEqual(reply.id, '51')
	assertEqual(reply.author.name, 'bot')

	assertEqual(reply:edit('pong!').content, 'pong!')
	assertEqual(lastCall()[3], '51')
	assertTrue(reply:delete())
	assertTrue(message:addReaction('🔥'))
	assertEqual(lastCall()[4], '🔥')
	local success, err = member:kick()
	assertFalse(success)

	dispatch('MESSAGE_DELETE', {id = '51', channel_id = '2', guild_id = '1'})
	assertEqual(events.messageDelete[1].id, '51')
	assertNil(events.messageDelete[1].content)

	dispatch('GUILD_ROLE_DELETE', {guild_id = '1', role_id = '4'})
	assertEqual(events.roleDelete[1].name, 'Mod')
	assertNil(client:getGuild('1'):getRole('4'))

	dispatch('GUILD_MEMBER_REMOVE', {guild_id = '1', user = {id = '3', username = 'alice'}})
	assertEqual(events.memberLeave[1].name, 'Ally')
	assertEqual(#client:getGuild('1'):getMembers(), 0)

	dispatch('GUILD_DELETE', {id = '1', unavailable = true})
	assertEqual(events.guildUnavailable[1].name, 'H')
	assertEqual(client:getGuild('1').name, 'H')

	dispatch('CHANNEL_UPDATE', {id = '2', guild_id = '1', name = 'general', type = 0, topic = json.null})
	assertNil(client:getChannel('2').topic)

	dispatch('CHANNEL_DELETE', {id = '2', guild_id = '1', name = 'general', type = 0})
	assertEqual(events.channelDelete[1].name, 'general')
	local channel, channelErr = client:getChannel('2')
	assertNil(channel)
	assertEqual(channelErr, 'HTTP Error 404 : Unknown Channel')

	dispatch('GUILD_DELETE', {id = '1'})
	assertEqual(events.guildDelete[1].name, 'H')
	assertEqual(#client:getGuilds(), 0)
	assertEqual(#guild:getRoles(), 0)

	local bob = client:getUser('99')
	assertEqual(bob.username, 'bob')
	assertNil(rawget(client._users, '99'))

	assertEqual(tostring(guild), 'Guild: 1')
	assertEqual(guild.createdAt:toMilliseconds(), 1420070400000)

end)()
