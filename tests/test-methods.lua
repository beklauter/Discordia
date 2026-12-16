local json = require('json')
local Client = require('../libs/client/Client')
local Permissions = require('../libs/utils/Permissions')
local BitArray = require('../libs/utils/BitArray')
local enums = require('../libs/enums')
local utils = require('./utils')

local assertEqual = utils.assertEqual
local assertTrue = utils.assertTrue
local assertFalse = utils.assertFalse
local assertNil = utils.assertNil

assertEqual(BitArray('1101', 2):difference(BitArray('1', 2)):toBin(4), '1100')

for _, file in ipairs(require('fs').readdirSync(require('path').join(module.dir, '..', 'libs', 'containers'))) do
	local cls = require('../libs/containers/' .. file:gsub('%.lua$', ''))
	for name in pairs(cls.__getter) do
		assertNil(rawget(cls, name) and cls.__name .. '.' .. name)
	end
end

local perms = Permissions('4503599627370498')
assertTrue(perms:has('kickMembers'))
assertTrue(perms:has('bypassSlowmode', enums.permission.kickMembers))
assertFalse(perms:has('kickMembers', 'administrator'))
assertEqual(table.concat(perms:toArray(), ','), 'bypassSlowmode,kickMembers')
perms:enable('administrator', 'viewChannel')
perms:disable('bypassSlowmode')
assertEqual(perms:toDec(), '1034')
assertEqual(Permissions():toDec(), '0')
assertEqual(Permissions(8):toDec(), '8')
assertEqual(#Permissions.all():toArray(), 52)
assertTrue(Permissions.all():has('setVoiceChannelStatus', 'createInstantInvite'))
assertEqual(enums.permission.bypassSlowmode, 2^52)

local client = Client({logLevel = 0})
local shard = {_id = 0}
client._shards[0] = shard

local calls = {}
local responses = {}
local api = client._api
for name, fn in pairs(getmetatable(api)) do
	if type(fn) == 'function' and name:match('^%l') then
		rawset(api, name, function(_, ...)
			table.insert(calls, {name, ...})
			local result = responses[name]
			if type(result) == 'function' then
				return result(...)
			end
			return result or {}
		end)
	end
end

local function lastCall()
	return calls[#calls]
end

local function count(iterable)
	local n = 0
	for _ in pairs(iterable) do n = n + 1 end
	return n
end

coroutine.wrap(function()

	client:_dispatch('GUILD_CREATE', {
		id = '1', name = 'G', owner_id = '99',
		roles = {
			{id = '1', name = '@everyone', permissions = '3072'},
			{id = '4', name = 'Mod', permissions = '4503599627370498'},
			{id = '5', name = 'Admin', permissions = '8'},
			{id = '11', name = 'Helper', permissions = '0'},
		},
		channels = {
			{id = '2', name = 'general', type = 0, permission_overwrites = {
				{id = '1', type = 0, allow = '0', deny = '2048'},
				{id = '4', type = 0, allow = '2048', deny = '0'},
				{id = '3', type = 1, allow = '0', deny = '1024'},
			}},
			{id = '20', name = 'strict', type = 0, permission_overwrites = {
				{id = '4', type = 0, allow = '0', deny = '2112'},
				{id = '11', type = 0, allow = '2048', deny = '0'},
				{id = '3', type = 1, allow = '64', deny = '0'},
			}},
		},
		threads = {{id = '30', name = 'thread', type = 11, parent_id = '2'}},
		members = {
			{user = {id = '3', username = 'mod'}, roles = {'4'}},
			{user = {id = '6', username = 'admin'}, roles = {'5'}},
			{user = {id = '7', username = 'muted'}, roles = {'4'}, communication_disabled_until = '2999-01-01T00:00:00+00:00'},
			{user = {id = '8', username = 'plain'}, roles = {}},
			{user = {id = '9', username = 'past'}, roles = {}, communication_disabled_until = '2001-01-01T00:00:00+00:00'},
			{user = {id = '99', username = 'owner'}, roles = {}},
			{user = {id = '12', username = 'both'}, roles = {'4', '11'}},
		},
	}, shard)

	local guild = client:getGuild('1')
	local channel = client:getChannel('2')
	local thread = client:getChannel('30')
	local function member(id) return client:getMember('1', id) end

	local mod = member('3'):getPermissions()
	assertTrue(mod:has('viewChannel', 'sendMessages', 'kickMembers', 'bypassSlowmode'))
	assertFalse(mod:has('administrator'))
	local modIn = member('3'):getPermissions(channel)
	assertTrue(modIn:has('sendMessages', 'kickMembers', 'bypassSlowmode'))
	assertFalse(modIn:has('viewChannel'))

	assertTrue(member('8'):hasPermission(nil, 'sendMessages'))
	assertFalse(member('8'):hasPermission(channel, 'sendMessages'))
	assertTrue(member('8'):hasPermission(channel, 'viewChannel'))
	assertFalse(member('8'):hasPermission(thread, 'sendMessages'))
	assertTrue(member('8'):hasPermission(thread, 'viewChannel'))

	local strict = client:getChannel('20')
	assertTrue(member('12'):hasPermission(strict, 'sendMessages'))
	assertFalse(member('12'):hasPermission(strict, 'addReactions'))
	assertFalse(member('3'):hasPermission(strict, 'sendMessages'))
	assertTrue(member('3'):hasPermission(strict, 'addReactions', 'viewChannel'))

	assertTrue(member('6'):hasPermission(channel, 'bypassSlowmode', 'sendMessages'))
	assertEqual(#member('6'):getPermissions():toArray(), 52)
	assertEqual(#member('99'):getPermissions(channel):toArray(), 52)

	assertTrue(member('7'):isTimedOut())
	assertTrue(member('7'):hasPermission(nil, 'viewChannel'))
	assertFalse(member('7'):hasPermission(nil, 'sendMessages'))
	assertFalse(member('7'):hasPermission(nil, 'kickMembers'))
	assertFalse(member('9'):isTimedOut())
	assertFalse(member('8'):isTimedOut())
	assertTrue(member('9'):hasPermission(nil, 'sendMessages'))

	local role = guild:getRole('4')
	assertTrue(role:getPermissions():has('bypassSlowmode'))

	local uncached = require('../libs/containers/Member')({guild_id = '404', user = {id = '1'}}, client)
	local none, err = uncached:getPermissions()
	assertNil(none)
	assertEqual(err, 'Guild is not cached')
	assertNil((uncached:hasPermission(nil, 'viewChannel')))

	responses.updateGuildMember = function(guildId, userId, body)
		return {user = {id = userId, username = 'x'}, nick = body.nick ~= json.null and body.nick or nil}
	end
	local edited = member('3'):setNickname('Boss', 'why')
	assertEqual(edited.nick, 'Boss')
	assertEqual(edited.guildId, '1')
	assertEqual(lastCall()[1], 'updateGuildMember')
	assertEqual(lastCall()[5], 'why')
	member('3'):setNickname()
	assertEqual(lastCall()[4].nick, json.null)
	member('3'):setVoiceChannel()
	assertEqual(lastCall()[4].channel_id, json.null)
	member('3'):setVoiceChannel('2')
	assertEqual(lastCall()[4].channel_id, '2')
	member('3'):setMute(true)
	assertTrue(lastCall()[4].mute)
	member('3'):setDeaf(false)
	assertFalse(lastCall()[4].deaf)
	local before = os.time()
	member('3'):timeout(60)
	local stamp = lastCall()[4].communication_disabled_until
	assertTrue(stamp:match('^%d%d%d%d%-%d%d%-%d%dT%d%d:%d%d:%d%dZ$') ~= nil)
	local Date = require('../libs/utils/Date')
	local seconds = Date.fromISO(stamp):toSeconds()
	assertTrue(seconds >= before + 60 and seconds <= os.time() + 61)
	member('3'):removeTimeout()
	assertEqual(lastCall()[4].communication_disabled_until, json.null)

	responses.updateGuildMember = function() return nil, 'HTTP Error 403' end
	local result, failure = member('3'):edit({nick = 'a'})
	assertNil(result)
	assertEqual(failure, 'HTTP Error 403')
	responses.updateGuildMember = nil

	responses.updateGuildRole = function(_, id, body) return {id = id, name = body.name} end
	local newRole = role:edit({name = 'Boss'})
	assertEqual(newRole.name, 'Boss')
	assertEqual(newRole.guildId, '1')
	assertTrue(role:delete('r'))
	assertEqual(lastCall()[1], 'deleteGuildRole')
	assertEqual(lastCall()[4], 'r')

	responses.listMessages = {{id = '50', channel_id = '2', content = 'a', author = {id = '3', username = 'mod'}}, {id = '51', channel_id = '2', content = 'b', author = {id = '3', username = 'mod'}}}
	local messages = channel:getMessages({limit = 2})
	assertEqual(count(messages), 2)
	assertEqual(messages:get('51').content, 'b')
	assertEqual(messages:get('51').guildId, '1')
	assertEqual(lastCall()[3].limit, 2)

	responses.listPins = {items = {{pinned_at = 't', message = {id = '52', channel_id = '2', content = 'pinned', author = {id = '3', username = 'mod'}}}}, has_more = false}
	assertEqual(channel:getPinnedMessages():get('52').content, 'pinned')
	responses.listPins = function() return nil, 'nope' end
	assertEqual(select(2, channel:getPinnedMessages()), 'nope')

	assertTrue(channel:bulkDelete({'50', '51'}, 'clean'))
	assertEqual(lastCall()[3].messages[2], '51')
	assertTrue(channel:broadcastTyping())
	assertEqual(lastCall()[1], 'triggerTypingIndicator')

	responses.createChannelInvite = {code = 'xyz', channel = {id = '2'}}
	local invite = channel:createInvite()
	assertEqual(invite.url, 'https://discord.gg/xyz')
	assertEqual(invite.guildId, '1')
	assertEqual(type(lastCall()[3]), 'table')
	responses.listChannelInvites = {{code = 'a'}, {code = 'b'}}
	assertEqual(channel:getInvites():get('b').id, 'b')

	responses.createWebhook = {id = '60', name = 'hook', token = 'tok', channel_id = '2'}
	local hook = channel:createWebhook({name = 'hook'})
	assertEqual(hook.token, 'tok')
	assertEqual(hook.guildId, '1')
	responses.listChannelWebhooks = {{id = '60'}, {id = '61'}}
	assertEqual(count(channel:getWebhooks()), 2)

	responses.executeWebhook = function(id, token, body, files, query)
		assertEqual(id, '60')
		assertEqual(token, 'tok')
		assertTrue(query.wait)
		return {id = '70', channel_id = '2', content = body.content}
	end
	assertEqual(hook:execute('hello').content, 'hello')

	responses.createThread = function(channelId, body, files, reason)
		return {id = '31', name = body.name, type = 11, parent_id = channelId}
	end
	local newThread = channel:createThread({name = 'talk'}, nil, 'r')
	assertEqual(newThread.name, 'talk')
	assertEqual(newThread.guildId, '1')
	assertEqual(lastCall()[5], 'r')

	for _, check in ipairs({
		{function() return thread:joinThread() end, 'joinThread', '30'},
		{function() return thread:leaveThread() end, 'leaveThread', '30'},
		{function() return thread:addThreadMember('3') end, 'addThreadMember', '30', '3'},
		{function() return thread:removeThreadMember('3') end, 'deleteThreadMember', '30', '3'},
		{function() return channel:deletePermissions('4', 'r') end, 'deleteChannelPermissionOverwrite', '2', '4', 'r'},
		{function() return guild:unbanUser('3', 'r') end, 'unbanUserFromGuild', '1', '3', 'r'},
		{function() return guild:kickUser('3', 'r') end, 'deleteGuildMember', '1', '3', 'r'},
		{function() return guild:leave() end, 'leaveGuild', '1'},
	}) do
		assertTrue(check[1]())
		local call = lastCall()
		assertEqual(call[1], check[2])
		for i = 3, #check do
			assertEqual(call[i - 1], check[i])
		end
	end

	assertTrue(channel:follow('9'))
	assertEqual(lastCall()[3].webhook_channel_id, '9')
	assertTrue(channel:setPermissions('4', {allow = '2048', type = 0}))
	assertEqual(lastCall()[4].allow, '2048')
	assertTrue(channel:setVoiceStatus())
	assertEqual(lastCall()[3].status, json.null)
	assertTrue(channel:setVoiceStatus('chill'))
	assertEqual(lastCall()[3].status, 'chill')
	assertTrue(channel:sendSoundboardSound('80', '1'))
	assertEqual(lastCall()[3].sound_id, '80')
	assertEqual(lastCall()[3].source_guild_id, '1')

	responses.updateChannel = function(id, body) return {id = id, name = body.name} end
	local renamed = channel:edit({name = 'renamed'})
	assertEqual(renamed.name, 'renamed')
	assertEqual(renamed.guildId, '1')

	local message = messages:get('50')
	assertTrue(message:pin('r'))
	assertEqual(lastCall()[1], 'createPin')
	assertEqual(lastCall()[3], '50')
	assertTrue(message:unpin())
	assertEqual(lastCall()[1], 'deletePin')
	responses.crosspostMessage = {id = '50', channel_id = '2', content = 'a'}
	assertEqual(message:crosspost().id, '50')
	responses.createThreadFromMessage = {id = '32', name = 'from message', type = 11}
	local messageThread = message:createThread({name = 'from message'})
	assertEqual(messageThread.name, 'from message')
	assertEqual(messageThread.guildId, '1')
	assertEqual(messageThread.mention, '<#32>')
	responses.pollExpire = {id = '50', channel_id = '2', content = 'poll'}
	assertEqual(message:endPoll().content, 'poll')
	responses.getAnswerVoters = {users = {{id = '3', username = 'mod'}}}
	assertEqual(message:getPollVoters(1):get('3').username, 'mod')
	assertEqual(lastCall()[4], 1)
	responses.listMessageReactionsByEmoji = {{id = '8', username = 'plain'}}
	assertEqual(message:getReactionUsers('ok'):get('8').username, 'plain')
	local Reaction = require('../libs/containers/Reaction')
	local reaction = Reaction({channel_id = '2', message_id = '50', emoji = {name = 'lol', id = '23'}}, client)
	assertEqual(reaction:getUsers({limit = 5}):get('8').username, 'plain')
	assertEqual(lastCall()[4], 'lol:23')
	assertEqual(lastCall()[5].limit, 5)

	responses.updateGuild = function(id, body) return {id = id, name = body.name} end
	assertEqual(guild:edit({name = 'New'}).name, 'New')

	for _, check in ipairs({
		{'createChannel', 'createGuildChannel', {id = '40', name = 'c'}},
		{'createRole', 'createGuildRole', {id = '41', name = 'r'}},
		{'createEmoji', 'createGuildEmoji', {id = '42', name = 'e'}},
		{'createSticker', 'createGuildSticker', {id = '43', name = 's'}},
		{'createScheduledEvent', 'createGuildScheduledEvent', {id = '44', name = 'ev'}},
		{'createSoundboardSound', 'createGuildSoundboardSound', {sound_id = '45', name = 'snd'}},
		{'createAutoModerationRule', 'createAutoModerationRule', {id = '46', name = 'rule'}},
	}) do
		responses[check[2]] = check[3]
		local object = guild[check[1]](guild, {name = 'x'}, 'reason')
		assertEqual(object.name, check[3].name)
		assertEqual(object.guildId, '1')
		local call = lastCall()
		assertEqual(call[1], check[2])
		assertEqual(call[2], '1')
		assertEqual(call[3].name, 'x')
		assertEqual(call[4], 'reason')
		responses[check[2]] = function() return nil, 'denied' end
		local none2, err2 = guild[check[1]](guild, {})
		assertNil(none2)
		assertEqual(err2, 'denied')
	end

	for _, check in ipairs({
		{'getBans', 'listGuildBans', {{user = {id = '3', username = 'mod'}, reason = 'spam'}}, '3'},
		{'getInvites', 'listGuildInvites', {{code = 'inv'}}, 'inv'},
		{'getWebhooks', 'getGuildWebhooks', {{id = '62'}}, '62'},
		{'getIntegrations', 'listGuildIntegrations', {{id = '63'}}, '63'},
		{'getAutoModerationRules', 'listAutoModerationRules', {{id = '64'}}, '64'},
		{'listMembers', 'listGuildMembers', {{user = {id = '65', username = 'm'}}}, '65'},
	}) do
		responses[check[2]] = check[3]
		local list = guild[check[1]](guild, {limit = 1})
		assertEqual(list:get(check[4]).guildId, '1')
		assertEqual(lastCall()[1], check[2])
		assertEqual(lastCall()[2], '1')
	end
	assertEqual(guild:getBans():get('3').reason, 'spam')

	responses.searchGuildMembers = {{user = {id = '66', username = 'found'}}}
	assertEqual(guild:searchMembers('fo', 5):get('66').user.username, 'found')
	assertEqual(lastCall()[3].query, 'fo')
	assertEqual(lastCall()[3].limit, 5)
	responses.getGuildBan = {user = {id = '3', username = 'mod'}, reason = 'x'}
	assertEqual(guild:getBan('3').reason, 'x')
	assertTrue(guild:banUser('3', 'bad', 60))
	assertEqual(lastCall()[1], 'banUserFromGuild')
	assertEqual(lastCall()[4].delete_message_seconds, 60)
	assertEqual(lastCall()[5], 'bad')

	responses.listGuildAuditLogEntries = {audit_log_entries = {{id = '67', action_type = 22, user_id = '3'}}, users = {}}
	local entries = guild:getAuditLogs({action_type = 22})
	assertEqual(entries:get('67').actionType, 22)
	assertEqual(entries:get('67').guildId, '1')
	responses.getActiveGuildThreads = {threads = {{id = '33', name = 'active', type = 11}}, members = {}}
	assertEqual(guild:getActiveThreads():get('33').guildId, '1')
	responses.previewPruneGuild = {pruned = 4}
	assertEqual(guild:getPruneCount({days = 7}), 4)
	responses.pruneGuild = {pruned = 3}
	assertEqual(guild:pruneMembers({days = 7}), 3)
	responses.pruneGuild = {pruned = json.null}
	assertEqual(guild:pruneMembers({days = 7, compute_prune_count = false}), true)
	responses.pruneGuild = function() return nil, 'denied' end
	assertEqual(select(2, guild:pruneMembers()), 'denied')

	responses.updateMyUser = function(body) return {id = '10', username = body.username} end
	assertEqual(client:editProfile({username = 'newbot'}).username, 'newbot')
	responses.inviteResolve = {code = 'abc', guild = {id = '1'}}
	assertEqual(client:getInvite('abc').guildId, '1')
	responses.getWebhook = {id = '68', name = 'by id'}
	responses.getWebhookByToken = {id = '68', name = 'by token'}
	assertEqual(client:getWebhook('68').name, 'by id')
	assertEqual(client:getWebhook('68', 'tok').name, 'by token')
	assertEqual(lastCall()[3], 'tok')
	responses.getSticker = {id = '69', name = 'st', format_type = 1}
	assertEqual(client:getSticker('69').name, 'st')

	responses.getMyApplication = {id = '500'}
	responses.getEntitlements = {{id = '71', sku_id = '72'}}
	assertEqual(client:getEntitlements():get('71').skuId, '72')
	assertEqual(lastCall()[2], '500')
	responses.listApplicationEmojis = {items = {{id = '73', name = 'app'}}}
	local appEmoji = client:getApplicationEmojis():get('73')
	assertEqual(appEmoji.name, 'app')
	assertNil(appEmoji.guildId)
	responses.createApplicationEmoji = {id = '74', name = 'new'}
	assertEqual(client:createApplicationEmoji({name = 'new'}).name, 'new')
	assertEqual(lastCall()[2], '500')
	responses.updateApplicationEmoji = function(appId, id, body) return {id = id, name = body.name} end
	assertEqual(appEmoji:edit({name = 'renamed'}).name, 'renamed')
	assertEqual(lastCall()[2], '500')

	local guildEmoji = guild:createEmoji({name = 'x'})
	assertNil(guildEmoji)
	responses.createGuildEmoji = {id = '75', name = 'ge'}
	guildEmoji = guild:createEmoji({name = 'ge'})
	responses.updateGuildEmoji = function(guildId, id, body) return {id = id, name = body.name} end
	local editedEmoji = guildEmoji:edit({name = 'ge2'})
	assertEqual(editedEmoji.name, 'ge2')
	assertEqual(editedEmoji.guildId, '1')
	responses.updateGuildEmoji = function() return nil, 'missing access' end
	assertEqual(select(2, guildEmoji:edit({name = 'ge3'})), 'missing access')

	responses.getGuildMember = function() return nil, 'HTTP Error 404' end
	client._members['1']['404'] = nil
	local missing, missingErr = client:getMember('1', '404')
	assertNil(missing)
	assertEqual(missingErr, 'HTTP Error 404')


end)()
