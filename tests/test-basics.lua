local json = require('json')
local Client = require('../libs/client/Client')
local Shard = require('../libs/client/Shard')
local helpers = require('../libs/helpers')
local utils = require('./utils')

local assertEqual = utils.assertEqual
local assertTrue = utils.assertTrue
local assertNil = utils.assertNil

local client = Client({logLevel = 0, messageCacheSize = 2})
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

local function count(name)
	local n = 0
	for _, call in ipairs(calls) do
		if call[1] == name then n = n + 1 end
	end
	return n
end

local function lastCall()
	return calls[#calls]
end

stub('createDm', function(body) return {id = 'dm' .. body.recipient_id} end)
stub('createMessage', function(channelId, body) return {id = '80', channel_id = channelId, content = body.content} end)
stub('getMessage', function(channelId, id) return {id = id, channel_id = channelId, content = 'from rest'} end)
stub('deleteUserMessageReaction', {})
stub('deleteMyMessageReaction', {})

local events = {}
for _, name in ipairs({'messageUpdate', 'messageDelete', 'reactionAdd', 'reactionRemoveAll', 'emojisUpdate'}) do
	client:on(name, function(...)
		events[name] = events[name] or {}
		table.insert(events[name], {...})
	end)
end

local function dispatch(t, d)
	return client:_dispatch(t, d, shard)
end

local function message(id, content)
	return {id = id, channel_id = '2', guild_id = '1', content = content, author = {id = '3', username = 'alice'}}
end

coroutine.wrap(function()

	local conn = {}
	local s = Shard(0, client)
	local t = s:_reserve(conn)
	for _ = 2, 110 do
		assertEqual(s:_reserve(conn), t)
	end
	assertEqual(s:_reserve(conn), t + 60000)
	assertEqual(conn.count, 1)
	conn.window = helpers.now() - 60000
	assertTrue(s:_reserve(conn) >= helpers.now() - 1)

	dispatch('READY', {user = {id = '10', username = 'bot'}, guilds = {}})
	dispatch('GUILD_CREATE', {id = '1', name = 'G', icon = 'a_icon', member_count = 5, members = {
		{user = {id = '3', username = 'alice', avatar = 'abc', discriminator = '0'}, avatar = 'guild', roles = {}},
	}})

	dispatch('GUILD_MEMBER_ADD', {guild_id = '1', user = {id = '4', username = 'bob'}, roles = {}})
	assertEqual(client:getGuild('1').memberCount, 6)
	dispatch('GUILD_MEMBER_REMOVE', {guild_id = '1', user = {id = '4', username = 'bob'}})
	assertEqual(client:getGuild('1').memberCount, 5)

	dispatch('GUILD_EMOJIS_UPDATE', {guild_id = '1', emojis = {{id = '7', name = 'blob'}}})
	assertEqual(events.emojisUpdate[1][1].emojis[1].name, 'blob')
	assertEqual(client:getGuild('1').name, 'G')
	dispatch('GUILD_EMOJIS_UPDATE', {guild_id = '9', emojis = {}})
	assertNil(client._guilds['9'])

	local cdn = 'https://cdn.discordapp.com/'
	local member = client:getGuild('1'):getMember('3')
	assertEqual(member.user.avatarURL, cdn .. 'avatars/3/abc.png')
	assertEqual(member.avatarURL, cdn .. 'guilds/1/users/3/avatars/guild.png')
	assertEqual(client:getGuild('1').iconURL, cdn .. 'icons/1/a_icon.gif')
	local User = require('../libs/containers/User')
	assertEqual(User({id = '1816661232795516916', discriminator = '0'}, client).avatarURL, cdn .. 'embed/avatars/3.png')
	assertEqual(User({id = '5', discriminator = '1337', avatar = json.null}, client).avatarURL, cdn .. 'embed/avatars/2.png')

	member.user:send('hi')
	member:send('hi again')
	assertEqual(count('createDm'), 1)
	assertEqual(lastCall()[1], 'createMessage')
	assertEqual(lastCall()[2], 'dm3')
	assertEqual(lastCall()[3].content, 'hi again')

	dispatch('MESSAGE_CREATE', message('50', 'one'))
	dispatch('MESSAGE_CREATE', message('51', 'two'))
	assertEqual(client:getMessage('2', '50').content, 'one')
	dispatch('MESSAGE_CREATE', message('52', 'three'))
	assertNil(client._messages['50'])
	assertEqual(client:getMessage('2', '50').content, 'from rest')
	assertEqual(count('getMessage'), 1)
	assertEqual(client:getMessage('9', '52').content, 'from rest')

	dispatch('MESSAGE_UPDATE', {id = '52', channel_id = '2', guild_id = '1', content = 'edited'})
	local updated = events.messageUpdate[1][1]
	assertEqual(updated.content, 'edited')
	assertEqual(updated.author.username, 'alice')
	assertEqual(client:getMessage('2', '52').content, 'edited')

	dispatch('MESSAGE_DELETE', {id = '52', channel_id = '2', guild_id = '1'})
	assertEqual(events.messageDelete[1][1].content, 'edited')
	assertNil(client._messages['52'])
	dispatch('MESSAGE_DELETE_BULK', {ids = {'51', '99'}, channel_id = '2', guild_id = '1'})
	assertEqual(events.messageDelete[2][1].content, 'two')
	assertEqual(events.messageDelete[3][1].id, '99')
	assertNil(events.messageDelete[3][1].content)

	dispatch('MESSAGE_REACTION_ADD', {
		user_id = '3', channel_id = '2', message_id = '51', guild_id = '1',
		emoji = {id = '7', name = 'blob'}, member = {user = {id = '3', username = 'alice'}, roles = {}},
	})
	local reaction = events.reactionAdd[1][1]
	assertEqual(reaction.emojiName, 'blob:7')
	assertEqual(tostring(reaction), 'Reaction: blob:7')
	assertEqual(reaction.member.guildId, '1')
	assertTrue(reaction:remove())
	assertEqual(lastCall()[1], 'deleteUserMessageReaction')
	assertEqual(lastCall()[4], 'blob:7')
	assertEqual(lastCall()[5], '3')
	assertEqual(reaction:getMessage().content, 'from rest')

	dispatch('MESSAGE_REACTION_ADD', {user_id = '10', channel_id = '2', message_id = '51', emoji = {id = json.null, name = '🔥'}})
	reaction = events.reactionAdd[2][1]
	assertEqual(reaction.emojiName, '🔥')
	reaction:remove()
	assertEqual(lastCall()[1], 'deleteMyMessageReaction')

	dispatch('MESSAGE_REACTION_REMOVE_ALL', {channel_id = '2', message_id = '51'})
	assertNil(events.reactionRemoveAll[1][1].emojiName)

end)()
