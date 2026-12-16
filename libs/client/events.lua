local json = require('json')
local AuditLogEntry = require('../containers/AuditLogEntry')
local AutoModerationExecution = require('../containers/AutoModerationExecution')
local AutoModerationRule = require('../containers/AutoModerationRule')
local Ban = require('../containers/Ban')
local Channel = require('../containers/Channel')
local Entitlement = require('../containers/Entitlement')
local Guild = require('../containers/Guild')
local Integration = require('../containers/Integration')
local Interaction = require('../containers/Interaction')
local Invite = require('../containers/Invite')
local Member = require('../containers/Member')
local Message = require('../containers/Message')
local Presence = require('../containers/Presence')
local Reaction = require('../containers/Reaction')
local Role = require('../containers/Role')
local ScheduledEvent = require('../containers/ScheduledEvent')
local SoundboardSound = require('../containers/SoundboardSound')
local StageInstance = require('../containers/StageInstance')
local Subscription = require('../containers/Subscription')
local ThreadMember = require('../containers/ThreadMember')
local VoiceChannelEffect = require('../containers/VoiceChannelEffect')
local VoiceState = require('../containers/VoiceState')
local Iterable = require('../utils/Iterable')
local helpers = require('../helpers')

local GUILD_TIMEOUT = 15000

local function nullable(v)
	if v ~= json.null then
		return v
	end
end

local function cache(store, group, obj)
	local objects = store[group]
	if not objects then
		objects = {}
		store[group] = objects
	end
	objects[obj.id] = obj
	return obj
end

local function uncache(store, group, id)
	local objects = store[group]
	if not objects then return end
	local obj = objects[id]
	objects[id] = nil
	return obj
end

local function merge(old, data)
	if old then
		for k, v in pairs(old._data) do
			if data[k] == nil then
				data[k] = v
			end
		end
	end
	return data
end

local function newChannel(client, data)
	local group = data.guild_id or '@me'
	client._channelGroups[data.id] = group
	return cache(client._channels, group, Channel(data, client))
end

local function deleteChannel(client, data)
	local group = client._channelGroups[data.id]
	client._channelGroups[data.id] = nil
	return group and uncache(client._channels, group, data.id) or Channel(data, client)
end

local function newRole(client, data)
	return cache(client._roles, data.guild_id, Role(data, client))
end

local function newMember(client, data)
	return cache(client._members, data.guild_id, Member(data, client))
end

local function newPresence(client, data)
	if data.status == 'offline' then
		uncache(client._presences, data.guild_id, data.user.id)
		return Presence(data, client)
	end
	return cache(client._presences, data.guild_id, Presence(data, client))
end

local function newVoiceState(client, data)
	if data.channel_id == nil or data.channel_id == json.null then
		uncache(client._voiceStates, data.guild_id, data.user_id)
		return VoiceState(data, client)
	end
	return cache(client._voiceStates, data.guild_id, VoiceState(data, client))
end

local function cacher(store, constructor)
	return function(client, data)
		return cache(client[store], data.guild_id, constructor(data, client))
	end
end

local newScheduledEvent = cacher('_scheduledEvents', ScheduledEvent)
local newStageInstance = cacher('_stageInstances', StageInstance)
local newSound = cacher('_soundboardSounds', SoundboardSound)

local GUILD_OBJECTS = {
	presences = {'_presences', newPresence},
	voice_states = {'_voiceStates', newVoiceState},
	guild_scheduled_events = {'_scheduledEvents', newScheduledEvent},
	stage_instances = {'_stageInstances', newStageInstance},
	soundboard_sounds = {'_soundboardSounds', newSound},
}

local function newGuild(client, data)
	local id = data.id
	for _, key in ipairs({'channels', 'threads'}) do
		for _, v in ipairs(data[key] or {}) do
			v.guild_id = id
			newChannel(client, v)
		end
		data[key] = nil
	end
	for _, v in ipairs(data.roles or {}) do
		v.guild_id = id
		newRole(client, v)
	end
	for _, v in ipairs(data.members or {}) do
		v.guild_id = id
		newMember(client, v)
	end
	for key, objects in pairs(GUILD_OBJECTS) do
		if data[key] then
			client[objects[1]][id] = {}
			for _, v in ipairs(data[key]) do
				v.guild_id = id
				objects[2](client, v)
			end
			data[key] = nil
		end
	end
	data.roles, data.members = nil, nil
	local guild = Guild(merge(client._guilds[id], data), client)
	client._guilds[id] = guild
	return guild
end

local function deleteGuild(client, data)
	local id = data.id
	local guild = client._guilds[id] or Guild(data, client)
	for channelId in pairs(client._channels[id] or {}) do
		client._channelGroups[channelId] = nil
	end
	client._guilds[id], client._channels[id], client._roles[id], client._members[id] = nil, nil, nil, nil
	for _, objects in pairs(GUILD_OBJECTS) do
		client[objects[1]][id] = nil
	end
	return guild
end

local function countMember(client, guildId, delta)
	local guild = client._guilds[guildId]
	local count = guild and guild.memberCount
	if count then
		newGuild(client, {id = guildId, member_count = count + delta})
	end
end

local function cacheMessage(client, message)
	local size = client._messageCacheSize
	if size < 1 then return message end
	local messages = client._messages
	if not messages[message.id] then
		local i = client._messageIndex % size + 1
		local old = client._messageIds[i]
		if old then
			messages[old] = nil
		end
		client._messageIds[i], client._messageIndex = message.id, i
	end
	messages[message.id] = message
	return message
end

local function deleteMessage(client, data)
	local message = client._messages[data.id]
	client._messages[data.id] = nil
	return client:emit('messageDelete', message or Message(data, client))
end

local function checkReady(client, shard)
	if next(shard._pending) then return end
	shard._loaded = true
	if client._ready then return end
	for _, other in pairs(client._shards) do
		if not other._loaded then return end
	end
	client._ready = true
	return client:emit('ready')
end

local events = {}

function events.READY(d, client, shard)
	client._user = client:_newUser(d.user)
	client._applicationId = d.application and d.application.id or client._applicationId
	local pending = {}
	for _, guild in ipairs(d.guilds) do
		pending[guild.id] = true
	end
	shard._pending = pending
	helpers.setTimeout(GUILD_TIMEOUT, function()
		if shard._pending ~= pending or not next(pending) then return end
		for id in pairs(pending) do
			pending[id] = nil
		end
		return checkReady(client, shard)
	end):unref()
	return checkReady(client, shard)
end

function events.USER_UPDATE(d, client)
	client._user = client:_newUser(d)
	return client:emit('userUpdate', client._user)
end

function events.GUILD_CREATE(d, client, shard)
	local guild = newGuild(client, d)
	local pending = shard._pending
	if pending and pending[d.id] then
		pending[d.id] = nil
		client:emit('guildAvailable', guild)
		return checkReady(client, shard)
	end
	return client:emit('guildCreate', guild)
end

function events.GUILD_UPDATE(d, client)
	return client:emit('guildUpdate', newGuild(client, d))
end

function events.GUILD_DELETE(d, client)
	if d.unavailable then
		return client:emit('guildUnavailable', client._guilds[d.id] or Guild(d, client))
	end
	return client:emit('guildDelete', deleteGuild(client, d))
end

function events.CHANNEL_CREATE(d, client)
	return client:emit('channelCreate', newChannel(client, d))
end

function events.CHANNEL_UPDATE(d, client)
	return client:emit('channelUpdate', newChannel(client, d))
end

function events.CHANNEL_DELETE(d, client)
	return client:emit('channelDelete', deleteChannel(client, d))
end

function events.THREAD_CREATE(d, client)
	return client:emit('threadCreate', newChannel(client, d))
end

function events.THREAD_UPDATE(d, client)
	return client:emit('threadUpdate', newChannel(client, d))
end

function events.THREAD_DELETE(d, client)
	return client:emit('threadDelete', deleteChannel(client, d))
end

function events.GUILD_ROLE_CREATE(d, client)
	d.role.guild_id = d.guild_id
	return client:emit('roleCreate', newRole(client, d.role))
end

function events.GUILD_ROLE_UPDATE(d, client)
	d.role.guild_id = d.guild_id
	return client:emit('roleUpdate', newRole(client, d.role))
end

function events.GUILD_ROLE_DELETE(d, client)
	local role = uncache(client._roles, d.guild_id, d.role_id) or Role({id = d.role_id, guild_id = d.guild_id}, client)
	return client:emit('roleDelete', role)
end

function events.GUILD_MEMBER_ADD(d, client)
	countMember(client, d.guild_id, 1)
	return client:emit('memberJoin', newMember(client, d))
end

function events.GUILD_MEMBER_UPDATE(d, client)
	local members = client._members[d.guild_id]
	return client:emit('memberUpdate', newMember(client, merge(members and members[d.user.id], d)))
end

function events.GUILD_MEMBER_REMOVE(d, client)
	countMember(client, d.guild_id, -1)
	local member = uncache(client._members, d.guild_id, d.user.id) or Member(d, client)
	return client:emit('memberLeave', member)
end

function events.GUILD_EMOJIS_UPDATE(d, client)
	if not client._guilds[d.guild_id] then return end
	return client:emit('emojisUpdate', newGuild(client, {id = d.guild_id, emojis = d.emojis}))
end

function events.GUILD_STICKERS_UPDATE(d, client)
	if not client._guilds[d.guild_id] then return end
	return client:emit('stickersUpdate', newGuild(client, {id = d.guild_id, stickers = d.stickers}))
end

function events.MESSAGE_CREATE(d, client)
	return client:emit('messageCreate', cacheMessage(client, Message(d, client)))
end

function events.MESSAGE_UPDATE(d, client)
	local old = client._messages[d.id]
	local message = Message(merge(old, d), client)
	if old then
		cacheMessage(client, message)
	end
	return client:emit('messageUpdate', message)
end

function events.MESSAGE_DELETE(d, client)
	return deleteMessage(client, d)
end

function events.MESSAGE_DELETE_BULK(d, client)
	for _, id in ipairs(d.ids) do
		deleteMessage(client, {id = id, channel_id = d.channel_id, guild_id = d.guild_id})
	end
end

function events.MESSAGE_REACTION_ADD(d, client)
	return client:emit('reactionAdd', Reaction(d, client))
end

function events.MESSAGE_REACTION_REMOVE(d, client)
	return client:emit('reactionRemove', Reaction(d, client))
end

function events.MESSAGE_REACTION_REMOVE_ALL(d, client)
	return client:emit('reactionRemoveAll', Reaction(d, client))
end

function events.MESSAGE_REACTION_REMOVE_EMOJI(d, client)
	return client:emit('reactionRemoveEmoji', Reaction(d, client))
end

function events.VOICE_STATE_UPDATE(d, client)
	if not d.guild_id then return end
	local states = client._voiceStates[d.guild_id]
	local old = states and states[d.user_id]
	local state = newVoiceState(client, d)
	client:emit('voiceStateUpdate', state, old)
	local from, to = old and old.channelId, state.channelId
	if from ~= to then
		if from then
			client:emit('voiceChannelLeave', old)
		end
		if to then
			client:emit('voiceChannelJoin', state)
		end
	end
	local voice = client._voice[d.guild_id]
	if voice and client._user and d.user_id == client._user.id then
		return voice:_stateUpdate(d)
	end
end

function events.VOICE_SERVER_UPDATE(d, client)
	local voice = client._voice[d.guild_id]
	if voice then
		return voice:_serverUpdate(d)
	end
end

function events.PRESENCE_UPDATE(d, client)
	local presences = client._presences[d.guild_id]
	local old = presences and presences[d.user.id]
	return client:emit('presenceUpdate', newPresence(client, d), old)
end

function events.TYPING_START(d, client)
	return client:emit('typingStart', d.user_id, d.channel_id, d.timestamp, d.guild_id)
end

function events.CHANNEL_PINS_UPDATE(d, client)
	local group = client._channelGroups[d.channel_id]
	local old = group and client._channels[group][d.channel_id]
	local data = {id = d.channel_id, guild_id = d.guild_id, last_pin_timestamp = d.last_pin_timestamp or json.null}
	return client:emit('pinsUpdate', old and newChannel(client, merge(old, data)) or Channel(data, client))
end

function events.THREAD_LIST_SYNC(d, client)
	local threads = {}
	for _, v in ipairs(d.threads) do
		v.guild_id = d.guild_id
		table.insert(threads, newChannel(client, v))
	end
	return client:emit('threadListSync', d.guild_id, Iterable(threads, 'id'))
end

function events.THREAD_MEMBER_UPDATE(d, client)
	return client:emit('threadMemberUpdate', ThreadMember(d, client))
end

function events.THREAD_MEMBERS_UPDATE(d, client)
	local group = client._channelGroups[d.id]
	local old = group and client._channels[group][d.id]
	local data = {id = d.id, guild_id = d.guild_id, member_count = d.member_count}
	local thread = old and newChannel(client, merge(old, data)) or Channel(data, client)
	local added = {}
	for _, v in ipairs(d.added_members or {}) do
		v.guild_id = d.guild_id
		table.insert(added, ThreadMember(v, client))
	end
	return client:emit('threadMembersUpdate', thread, Iterable(added, 'id'), d.removed_member_ids or {})
end

function events.GUILD_BAN_ADD(d, client)
	return client:emit('userBan', Ban(d, client))
end

function events.GUILD_BAN_REMOVE(d, client)
	return client:emit('userUnban', Ban(d, client))
end

function events.GUILD_AUDIT_LOG_ENTRY_CREATE(d, client)
	return client:emit('auditLogEntryCreate', AuditLogEntry(d, client))
end

function events.GUILD_INTEGRATIONS_UPDATE(d, client)
	return client:emit('integrationsUpdate', d.guild_id)
end

function events.INTEGRATION_CREATE(d, client)
	return client:emit('integrationCreate', Integration(d, client))
end

function events.INTEGRATION_UPDATE(d, client)
	return client:emit('integrationUpdate', Integration(d, client))
end

function events.INTEGRATION_DELETE(d, client)
	return client:emit('integrationDelete', Integration(d, client))
end

function events.GUILD_MEMBERS_CHUNK(d, client)
	local request = d.nonce and client._memberRequests[d.nonce]
	for _, v in ipairs(d.members) do
		v.guild_id = d.guild_id
		local member = newMember(client, v)
		if request then
			table.insert(request.members, member)
		end
	end
	for _, v in ipairs(d.presences or {}) do
		v.guild_id = d.guild_id
		newPresence(client, v)
	end
	if not request then return end
	if d.chunk_index + 1 >= d.chunk_count then
		return client:_finishRequest(d.nonce, Iterable(request.members, 'id'))
	end
	return client:_extendRequest(d.nonce)
end

function events.RATE_LIMITED(d, client)
	local meta = d.meta or {}
	if meta.nonce then
		client:_finishRequest(meta.nonce, nil, string.format('Rate limited, retry after %s seconds', d.retry_after))
	end
	return client:emit('rateLimited', d.opcode, d.retry_after, meta)
end

function events.GUILD_SCHEDULED_EVENT_CREATE(d, client)
	return client:emit('scheduledEventCreate', newScheduledEvent(client, d))
end

function events.GUILD_SCHEDULED_EVENT_UPDATE(d, client)
	return client:emit('scheduledEventUpdate', newScheduledEvent(client, d))
end

function events.GUILD_SCHEDULED_EVENT_DELETE(d, client)
	return client:emit('scheduledEventDelete', uncache(client._scheduledEvents, d.guild_id, d.id) or ScheduledEvent(d, client))
end

function events.GUILD_SCHEDULED_EVENT_USER_ADD(d, client)
	return client:emit('scheduledEventUserAdd', d.guild_scheduled_event_id, d.user_id, d.guild_id)
end

function events.GUILD_SCHEDULED_EVENT_USER_REMOVE(d, client)
	return client:emit('scheduledEventUserRemove', d.guild_scheduled_event_id, d.user_id, d.guild_id)
end

local function newSounds(client, d)
	client._soundboardSounds[d.guild_id] = {}
	local sounds = {}
	for _, v in ipairs(d.soundboard_sounds) do
		v.guild_id = d.guild_id
		table.insert(sounds, newSound(client, v))
	end
	return Iterable(sounds, 'id')
end

function events.GUILD_SOUNDBOARD_SOUND_CREATE(d, client)
	return client:emit('soundboardSoundCreate', newSound(client, d))
end

function events.GUILD_SOUNDBOARD_SOUND_UPDATE(d, client)
	return client:emit('soundboardSoundUpdate', newSound(client, d))
end

function events.GUILD_SOUNDBOARD_SOUND_DELETE(d, client)
	return client:emit('soundboardSoundDelete', uncache(client._soundboardSounds, d.guild_id, d.sound_id) or SoundboardSound(d, client))
end

function events.GUILD_SOUNDBOARD_SOUNDS_UPDATE(d, client)
	return client:emit('soundboardSoundsUpdate', d.guild_id, newSounds(client, d))
end

function events.SOUNDBOARD_SOUNDS(d, client)
	return client:emit('soundboardSounds', d.guild_id, newSounds(client, d))
end

function events.STAGE_INSTANCE_CREATE(d, client)
	return client:emit('stageInstanceCreate', newStageInstance(client, d))
end

function events.STAGE_INSTANCE_UPDATE(d, client)
	return client:emit('stageInstanceUpdate', newStageInstance(client, d))
end

function events.STAGE_INSTANCE_DELETE(d, client)
	return client:emit('stageInstanceDelete', uncache(client._stageInstances, d.guild_id, d.id) or StageInstance(d, client))
end

function events.INVITE_CREATE(d, client)
	return client:emit('inviteCreate', Invite(d, client))
end

function events.INVITE_DELETE(d, client)
	return client:emit('inviteDelete', Invite(d, client))
end

function events.WEBHOOKS_UPDATE(d, client)
	return client:emit('webhooksUpdate', d.channel_id, d.guild_id)
end

function events.AUTO_MODERATION_RULE_CREATE(d, client)
	return client:emit('autoModerationRuleCreate', AutoModerationRule(d, client))
end

function events.AUTO_MODERATION_RULE_UPDATE(d, client)
	return client:emit('autoModerationRuleUpdate', AutoModerationRule(d, client))
end

function events.AUTO_MODERATION_RULE_DELETE(d, client)
	return client:emit('autoModerationRuleDelete', AutoModerationRule(d, client))
end

function events.AUTO_MODERATION_ACTION_EXECUTION(d, client)
	return client:emit('autoModerationActionExecution', AutoModerationExecution(d, client))
end

function events.ENTITLEMENT_CREATE(d, client)
	return client:emit('entitlementCreate', Entitlement(d, client))
end

function events.ENTITLEMENT_UPDATE(d, client)
	return client:emit('entitlementUpdate', Entitlement(d, client))
end

function events.ENTITLEMENT_DELETE(d, client)
	return client:emit('entitlementDelete', Entitlement(d, client))
end

function events.SUBSCRIPTION_CREATE(d, client)
	return client:emit('subscriptionCreate', Subscription(d, client))
end

function events.SUBSCRIPTION_UPDATE(d, client)
	return client:emit('subscriptionUpdate', Subscription(d, client))
end

function events.SUBSCRIPTION_DELETE(d, client)
	return client:emit('subscriptionDelete', Subscription(d, client))
end

function events.APPLICATION_COMMAND_PERMISSIONS_UPDATE(d, client)
	return client:emit('commandPermissionsUpdate', d.id, d.guild_id, d.permissions)
end

function events.MESSAGE_POLL_VOTE_ADD(d, client)
	return client:emit('pollVoteAdd', d.user_id, d.channel_id, d.message_id, d.answer_id, d.guild_id)
end

function events.MESSAGE_POLL_VOTE_REMOVE(d, client)
	return client:emit('pollVoteRemove', d.user_id, d.channel_id, d.message_id, d.answer_id, d.guild_id)
end

function events.VOICE_CHANNEL_EFFECT_SEND(d, client)
	return client:emit('voiceChannelEffect', VoiceChannelEffect(d, client))
end

function events.VOICE_CHANNEL_STATUS_UPDATE(d, client)
	return client:emit('voiceChannelStatusUpdate', d.id, nullable(d.status), d.guild_id)
end

function events.VOICE_CHANNEL_START_TIME_UPDATE(d, client)
	return client:emit('voiceChannelStartTimeUpdate', d.id, nullable(d.voice_start_time), d.guild_id)
end

function events.CHANNEL_INFO(d, client)
	return client:emit('channelInfo', d.guild_id, d.channels)
end

function events.INTERACTION_CREATE(d, client)
	return client:emit('interactionCreate', Interaction(d, client))
end

return events
