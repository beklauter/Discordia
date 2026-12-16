local json = require('json')
local Client = require('../libs/client/Client')
local Guild = require('../libs/containers/Guild')
local utils = require('./utils')

local assertEqual = utils.assertEqual
local assertTrue = utils.assertTrue
local assertNil = utils.assertNil

local client = Client({logLevel = 0})
local commands = {}
local shard = {_id = 0}
function shard:_command(op, d)
	table.insert(commands, {op, d})
	return true
end
client._shards[0] = shard
client._shardCount = 1

local function stub(name, result)
	rawset(client._api, name, function(_, ...)
		if type(result) == 'function' then
			return result(...)
		end
		return result
	end)
end

stub('listGuildScheduledEvents', {{id = '70', name = 'From REST'}})
stub('listGuildSoundboardSounds', {items = {{sound_id = '80', name = 'honk'}}})

local events = {}
local names = {
	'voiceStateUpdate', 'voiceChannelJoin', 'voiceChannelLeave', 'presenceUpdate', 'typingStart', 'pinsUpdate',
	'threadListSync', 'threadMemberUpdate', 'threadMembersUpdate', 'userBan', 'userUnban', 'auditLogEntryCreate',
	'integrationsUpdate', 'integrationDelete', 'scheduledEventCreate', 'scheduledEventDelete', 'scheduledEventUserAdd',
	'soundboardSoundCreate', 'soundboardSoundDelete', 'soundboardSounds', 'stageInstanceDelete', 'inviteCreate',
	'inviteDelete', 'webhooksUpdate', 'autoModerationRuleCreate', 'autoModerationActionExecution', 'entitlementCreate',
	'subscriptionUpdate', 'commandPermissionsUpdate', 'pollVoteAdd', 'pollVoteRemove', 'voiceChannelEffect',
	'voiceChannelStatusUpdate', 'voiceChannelStartTimeUpdate', 'channelInfo', 'rateLimited',
}
for _, name in ipairs(names) do
	client:on(name, function(...)
		events[name] = events[name] or {}
		table.insert(events[name], {...})
	end)
end

local function dispatch(t, d)
	return client:_dispatch(t, d, shard)
end

local function last(name)
	local list = events[name]
	return list and list[#list]
end

local function count(iterable)
	local n = 0
	for _ in pairs(iterable) do n = n + 1 end
	return n
end

coroutine.wrap(function()

	assertEqual(client.api, client._api)
	local Channel = require('../libs/containers/Channel')
	assertEqual(client:_object(Channel, '1', {id = '5', guild_id = '2'}).guildId, '2')
	assertEqual(client:_object(Channel, '1', {id = '5'}).guildId, '1')
	assertEqual(select(2, client:_object(Channel, '1', nil, 'failed')), 'failed')

	dispatch('GUILD_CREATE', {
		id = '1', name = 'G',
		channels = {{id = '5', name = 'Voice', type = 2}, {id = '6', name = 'Stage', type = 13}, {id = '7', name = 'text', type = 0}},
		members = {{user = {id = '3', username = 'alice'}}, {user = {id = '4', username = 'bob'}}},
		voice_states = {{user_id = '3', channel_id = '5', session_id = 'a', self_mute = true}},
		presences = {{user = {id = '3'}, status = 'online', activities = {{name = 'Lua', type = 0}}}, {user = {id = '4'}, status = 'offline'}},
		guild_scheduled_events = {{id = '20', name = 'Party', guild_id = '1'}},
		stage_instances = {{id = '21', channel_id = '6', topic = 'Talk'}},
		soundboard_sounds = {{sound_id = '22', name = 'boom', volume = 1}},
		emojis = {{id = '23', name = 'lol', animated = true}, {id = '24', name = 'ok'}},
		stickers = {{id = '25', name = 'wave', format_type = 4}, {id = '26', name = 'hi', format_type = 1}},
	})
	local guild = client:getGuild('1')
	assertNil(guild._data.voice_states)
	assertNil(guild._data.presences)

	assertEqual(count(guild:getVoiceStates()), 1)
	local state = guild:getVoiceState('3')
	assertEqual(state.id, '3')
	assertEqual(state.channelId, '5')
	assertEqual(state.guildId, '1')
	assertTrue(state.selfMute)
	assertEqual(state.member.user.username, 'alice')
	assertEqual(state:getChannel().name, 'Voice')
	assertEqual(count(client:getChannel('5'):getVoiceStates()), 1)
	assertEqual(count(client:getChannel('7'):getVoiceStates()), 0)
	assertEqual(client:getMember('1', '3'):getVoiceState(), state)

	assertEqual(count(guild:getPresences()), 1)
	assertEqual(guild:getPresence('3').status, 'online')
	assertEqual(guild:getPresence('3').activities[1].name, 'Lua')
	assertNil(guild:getPresence('4'))
	assertEqual(client:getMember('1', '3'):getPresence().guildId, '1')

	assertEqual(guild:getScheduledEvents():get('20').name, 'Party')
	assertEqual(guild:getStageInstances():get('21').topic, 'Talk')
	local sound = guild:getSoundboardSounds():get('22')
	assertEqual(sound.name, 'boom')
	assertEqual(sound.guildId, '1')
	assertEqual(sound.url, 'https://cdn.discordapp.com/soundboard-sounds/22')
	local emojis = guild:getEmojis()
	assertEqual(emojis:get('23').mention, '<a:lol:23>')
	assertEqual(emojis:get('24').mention, '<:ok:24>')
	assertEqual(emojis:get('23').url, 'https://cdn.discordapp.com/emojis/23.gif')
	assertEqual(emojis:get('24').guildId, '1')
	local stickers = guild:getStickers()
	assertEqual(stickers:get('25').url, 'https://cdn.discordapp.com/stickers/25.gif')
	assertEqual(stickers:get('26').url, 'https://cdn.discordapp.com/stickers/26.png')

	local other = Guild({id = '9'}, client)
	assertEqual(other:getScheduledEvents():get('70').name, 'From REST')
	assertEqual(other:getSoundboardSounds():get('80').guildId, '9')
	assertEqual(count(other:getVoiceStates()), 0)

	dispatch('VOICE_STATE_UPDATE', {guild_id = '1', user_id = '3', channel_id = '5', session_id = 'a', self_mute = false, member = {user = {id = '3', username = 'alice2'}}})
	assertEqual(last('voiceStateUpdate')[2], state)
	assertNil(events.voiceChannelJoin)
	assertNil(events.voiceChannelLeave)
	assertEqual(guild:getVoiceState('3').selfMute, false)
	assertEqual(guild:getVoiceState('3').member.user.username, 'alice2')

	dispatch('VOICE_STATE_UPDATE', {guild_id = '1', user_id = '3', channel_id = '6', session_id = 'a'})
	assertEqual(last('voiceChannelLeave')[1].channelId, '5')
	assertEqual(last('voiceChannelJoin')[1].channelId, '6')
	assertEqual(guild:getVoiceState('3').channelId, '6')

	dispatch('VOICE_STATE_UPDATE', {guild_id = '1', user_id = '4', channel_id = '5', session_id = 'b'})
	assertEqual(last('voiceChannelJoin')[1].id, '4')
	assertNil(last('voiceStateUpdate')[2])
	assertEqual(#events.voiceChannelLeave, 1)

	dispatch('VOICE_STATE_UPDATE', {guild_id = '1', user_id = '3', channel_id = json.null, session_id = 'a'})
	assertEqual(last('voiceChannelLeave')[1].channelId, '6')
	assertNil(last('voiceStateUpdate')[1].channelId)
	assertNil(guild:getVoiceState('3'))
	assertEqual(#events.voiceChannelJoin, 2)
	assertEqual(count(guild:getVoiceStates()), 1)

	dispatch('PRESENCE_UPDATE', {guild_id = '1', user = {id = '3'}, status = 'idle', activities = {}})
	assertEqual(last('presenceUpdate')[1].status, 'idle')
	assertEqual(last('presenceUpdate')[2].status, 'online')
	assertEqual(guild:getPresence('3').status, 'idle')
	dispatch('PRESENCE_UPDATE', {guild_id = '1', user = {id = '3'}, status = 'offline', activities = {}})
	assertNil(guild:getPresence('3'))

	dispatch('TYPING_START', {user_id = '3', channel_id = '7', guild_id = '1', timestamp = 100})
	local typing = last('typingStart')
	assertEqual(typing[1], '3')
	assertEqual(typing[2], '7')
	assertEqual(typing[3], 100)
	assertEqual(typing[4], '1')

	dispatch('CHANNEL_PINS_UPDATE', {channel_id = '7', guild_id = '1', last_pin_timestamp = '2026-12-16T10:00:00Z'})
	assertEqual(last('pinsUpdate')[1].lastPinTimestamp, '2026-12-16T10:00:00Z')
	assertEqual(client:getChannel('7').lastPinTimestamp, '2026-12-16T10:00:00Z')
	assertEqual(client:getChannel('7').name, 'text')
	dispatch('CHANNEL_PINS_UPDATE', {channel_id = '7', guild_id = '1'})
	assertNil(client:getChannel('7').lastPinTimestamp)
	dispatch('CHANNEL_PINS_UPDATE', {channel_id = '99', last_pin_timestamp = 'x'})
	assertEqual(last('pinsUpdate')[1].id, '99')

	dispatch('THREAD_LIST_SYNC', {guild_id = '1', threads = {{id = '30', name = 'thread', type = 11, parent_id = '7'}}, members = {}})
	assertEqual(last('threadListSync')[1], '1')
	assertEqual(last('threadListSync')[2]:get('30').name, 'thread')
	assertEqual(client:getChannel('30').guildId, '1')
	dispatch('THREAD_MEMBERS_UPDATE', {id = '30', guild_id = '1', member_count = 2, added_members = {{id = '30', user_id = '4', join_timestamp = 't', member = {user = {id = '4', username = 'bob'}}}}, removed_member_ids = {'3'}})
	local update = last('threadMembersUpdate')
	assertEqual(update[1].name, 'thread')
	assertEqual(client:getChannel('30')._data.member_count, 2)
	local added = update[2]:get('4')
	assertEqual(added.threadId, '30')
	assertEqual(added.member.user.username, 'bob')
	assertEqual(added.member.guildId, '1')
	assertEqual(update[3][1], '3')
	dispatch('THREAD_MEMBER_UPDATE', {id = '30', user_id = '10', guild_id = '1', flags = 1})
	assertEqual(last('threadMemberUpdate')[1].id, '10')
	assertEqual(last('threadMemberUpdate')[1].flags, 1)

	dispatch('GUILD_BAN_ADD', {guild_id = '1', user = {id = '4', username = 'bob'}})
	local ban = last('userBan')[1]
	assertEqual(ban.id, '4')
	assertEqual(ban.user.username, 'bob')
	assertEqual(ban.guildId, '1')
	dispatch('GUILD_BAN_REMOVE', {guild_id = '1', user = {id = '4', username = 'bob'}})
	assertEqual(last('userUnban')[1].id, '4')

	local result
	coroutine.wrap(function()
		result = {guild:requestMembers({query = 'b', limit = 5, presences = true})}
	end)()
	local command = commands[#commands]
	assertEqual(command[1], 8)
	assertEqual(command[2].guild_id, '1')
	assertEqual(command[2].query, 'b')
	assertEqual(command[2].limit, 5)
	assertTrue(command[2].presences)
	local nonce = command[2].nonce
	dispatch('GUILD_MEMBERS_CHUNK', {guild_id = '1', nonce = nonce, chunk_index = 0, chunk_count = 2, members = {{user = {id = '40', username = 'b1'}}}, presences = {{user = {id = '40'}, status = 'dnd'}}})
	assertNil(result)
	dispatch('GUILD_MEMBERS_CHUNK', {guild_id = '1', nonce = 'other', chunk_index = 0, chunk_count = 1, members = {{user = {id = '42', username = 'x'}}}})
	assertNil(result)
	dispatch('GUILD_MEMBERS_CHUNK', {guild_id = '1', nonce = nonce, chunk_index = 1, chunk_count = 2, members = {{user = {id = '41', username = 'b2'}}}})
	assertEqual(count(result[1]), 2)
	assertEqual(result[1]:get('41').user.username, 'b2')
	assertEqual(client:getMember('1', '40').user.username, 'b1')
	assertEqual(client:getMember('1', '42').user.username, 'x')
	assertEqual(guild:getPresence('40').status, 'dnd')
	assertNil(client._memberRequests[nonce])

	coroutine.wrap(function()
		result = {guild:requestMembers({userIds = {'40'}})}
	end)()
	command = commands[#commands]
	assertNil(command[2].query)
	assertEqual(command[2].user_ids[1], '40')
	assertEqual(command[2].limit, 0)
	dispatch('RATE_LIMITED', {opcode = 8, retry_after = 2.5, meta = {guild_id = '1', nonce = command[2].nonce}})
	assertNil(result[1])
	assertEqual(result[2], 'Rate limited, retry after 2.5 seconds')
	assertEqual(last('rateLimited')[1], 8)

	client:requestSoundboardSounds({'1', '9'})
	command = commands[#commands]
	assertEqual(command[1], 31)
	assertEqual(#command[2].guild_ids, 2)
	assertTrue(guild:requestChannelInfo())
	command = commands[#commands]
	assertEqual(command[1], 43)
	assertEqual(command[2].fields[2], 'voice_start_time')

	dispatch('GUILD_SCHEDULED_EVENT_CREATE', {id = '50', guild_id = '1', name = 'Meeting'})
	assertEqual(last('scheduledEventCreate')[1].name, 'Meeting')
	assertEqual(guild:getScheduledEvents():get('50').name, 'Meeting')
	dispatch('GUILD_SCHEDULED_EVENT_DELETE', {id = '50', guild_id = '1'})
	assertEqual(last('scheduledEventDelete')[1].name, 'Meeting')
	assertNil(guild:getScheduledEvents():get('50'))
	dispatch('GUILD_SCHEDULED_EVENT_USER_ADD', {guild_scheduled_event_id = '20', user_id = '3', guild_id = '1'})
	assertEqual(last('scheduledEventUserAdd')[1], '20')
	assertEqual(last('scheduledEventUserAdd')[2], '3')

	dispatch('GUILD_SOUNDBOARD_SOUND_CREATE', {sound_id = '51', guild_id = '1', name = 'beep'})
	assertEqual(last('soundboardSoundCreate')[1].id, '51')
	assertEqual(count(guild:getSoundboardSounds()), 2)
	dispatch('GUILD_SOUNDBOARD_SOUND_DELETE', {sound_id = '51', guild_id = '1'})
	assertEqual(last('soundboardSoundDelete')[1].name, 'beep')
	dispatch('SOUNDBOARD_SOUNDS', {guild_id = '1', soundboard_sounds = {{sound_id = '52', name = 'a'}, {sound_id = '53', name = 'b'}}})
	assertEqual(count(last('soundboardSounds')[2]), 2)
	assertEqual(count(guild:getSoundboardSounds()), 2)
	assertNil(guild:getSoundboardSounds():get('22'))

	dispatch('STAGE_INSTANCE_DELETE', {id = '21', guild_id = '1', channel_id = '6'})
	assertEqual(last('stageInstanceDelete')[1].topic, 'Talk')
	assertEqual(count(guild:getStageInstances()), 0)

	dispatch('INVITE_CREATE', {code = 'abc', channel_id = '7', guild_id = '1', inviter = {id = '3', username = 'alice'}, uses = 0})
	local invite = last('inviteCreate')[1]
	assertEqual(invite.id, 'abc')
	assertEqual(invite.url, 'https://discord.gg/abc')
	assertEqual(invite.inviter.username, 'alice')
	dispatch('INVITE_DELETE', {code = 'abc', channel_id = '7'})
	assertEqual(last('inviteDelete')[1].channelId, '7')

	dispatch('WEBHOOKS_UPDATE', {channel_id = '7', guild_id = '1'})
	assertEqual(last('webhooksUpdate')[1], '7')
	dispatch('GUILD_INTEGRATIONS_UPDATE', {guild_id = '1'})
	assertEqual(last('integrationsUpdate')[1], '1')
	dispatch('INTEGRATION_DELETE', {id = '60', guild_id = '1', application_id = '61'})
	assertEqual(last('integrationDelete')[1].applicationId, '61')
	dispatch('GUILD_AUDIT_LOG_ENTRY_CREATE', {id = '62', guild_id = '1', action_type = 22, user_id = '3', target_id = '4'})
	assertEqual(last('auditLogEntryCreate')[1].actionType, 22)
	dispatch('AUTO_MODERATION_RULE_CREATE', {id = '63', guild_id = '1', name = 'No spam'})
	assertEqual(last('autoModerationRuleCreate')[1].name, 'No spam')
	dispatch('AUTO_MODERATION_ACTION_EXECUTION', {guild_id = '1', rule_id = '63', user_id = '3', matched_keyword = 'spam'})
	assertEqual(last('autoModerationActionExecution')[1].ruleId, '63')
	assertEqual(last('autoModerationActionExecution')[1].matchedKeyword, 'spam')
	dispatch('ENTITLEMENT_CREATE', {id = '64', sku_id = '65', application_id = '66'})
	assertEqual(last('entitlementCreate')[1].skuId, '65')
	dispatch('SUBSCRIPTION_UPDATE', {id = '67', user_id = '3', status = 1})
	assertEqual(last('subscriptionUpdate')[1].status, 1)
	dispatch('APPLICATION_COMMAND_PERMISSIONS_UPDATE', {id = '68', guild_id = '1', application_id = '66', permissions = {{id = '4', type = 1, permission = true}}})
	assertEqual(last('commandPermissionsUpdate')[1], '68')
	assertEqual(last('commandPermissionsUpdate')[3][1].id, '4')
	dispatch('MESSAGE_POLL_VOTE_ADD', {user_id = '3', channel_id = '7', message_id = '69', answer_id = 2, guild_id = '1'})
	assertEqual(last('pollVoteAdd')[4], 2)
	dispatch('MESSAGE_POLL_VOTE_REMOVE', {user_id = '3', channel_id = '7', message_id = '69', answer_id = 1})
	assertEqual(last('pollVoteRemove')[3], '69')
	dispatch('VOICE_CHANNEL_EFFECT_SEND', {channel_id = '5', guild_id = '1', user_id = '3', emoji = {name = 'x'}, sound_id = '22'})
	assertEqual(last('voiceChannelEffect')[1].soundId, '22')
	dispatch('VOICE_CHANNEL_STATUS_UPDATE', {id = '5', guild_id = '1', status = json.null})
	assertEqual(last('voiceChannelStatusUpdate')[1], '5')
	assertNil(last('voiceChannelStatusUpdate')[2])
	dispatch('VOICE_CHANNEL_START_TIME_UPDATE', {id = '5', guild_id = '1', voice_start_time = 1700000000})
	assertEqual(last('voiceChannelStartTimeUpdate')[2], 1700000000)
	dispatch('CHANNEL_INFO', {guild_id = '1', channels = {{id = '5', status = 'chill'}}})
	assertEqual(last('channelInfo')[2][1].status, 'chill')

	dispatch('GUILD_DELETE', {id = '1'})
	assertNil(client._voiceStates['1'])
	assertNil(client._presences['1'])
	assertNil(client._scheduledEvents['1'])
	assertNil(client._stageInstances['1'])
	assertNil(client._soundboardSounds['1'])

end)()
