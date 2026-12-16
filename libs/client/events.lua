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

--[=[
@e messageDelete
@p message Message
@d Emitted for each deleted message, also for bulk deletes. Uncached messages only have `id`, `channelId` and `guildId`.
]=]
local function deleteMessage(client, data)
	local message = client._messages[data.id]
	client._messages[data.id] = nil
	return client:emit('messageDelete', message or Message(data, client))
end

--[=[
@e ready
@d Emitted once, when every shard is connected and every guild is loaded or timed out.
]=]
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

--[=[
@e userUpdate
@p user User
@d Emitted when the bot's user changes.
]=]
function events.USER_UPDATE(d, client)
	client._user = client:_newUser(d)
	return client:emit('userUpdate', client._user)
end

--[=[
@e guildAvailable
@p guild Guild
@d Emitted when a guild is loaded after connecting, or is back after an outage.
]=]
--[=[
@e guildCreate
@p guild Guild
@d Emitted when the bot joins a guild.
]=]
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

--[=[
@e guildUpdate
@p guild Guild
@d Emitted when a guild changes.
]=]
function events.GUILD_UPDATE(d, client)
	return client:emit('guildUpdate', newGuild(client, d))
end

--[=[
@e guildUnavailable
@p guild Guild
@d Emitted when a guild becomes unavailable because of an outage.
]=]
--[=[
@e guildDelete
@p guild Guild
@d Emitted when the bot leaves or is removed from a guild. Its channels, roles and members are removed from the cache.
]=]
function events.GUILD_DELETE(d, client)
	if d.unavailable then
		return client:emit('guildUnavailable', client._guilds[d.id] or Guild(d, client))
	end
	return client:emit('guildDelete', deleteGuild(client, d))
end

--[=[
@e channelCreate
@p channel Channel
@d Emitted when a channel is created.
]=]
function events.CHANNEL_CREATE(d, client)
	return client:emit('channelCreate', newChannel(client, d))
end

--[=[
@e channelUpdate
@p channel Channel
@d Emitted when a channel changes.
]=]
function events.CHANNEL_UPDATE(d, client)
	return client:emit('channelUpdate', newChannel(client, d))
end

--[=[
@e channelDelete
@p channel Channel
@d Emitted when a channel is deleted.
]=]
function events.CHANNEL_DELETE(d, client)
	return client:emit('channelDelete', deleteChannel(client, d))
end

--[=[
@e threadCreate
@p thread Channel
@d Emitted when a thread is created, or the bot is added to a private thread.
]=]
function events.THREAD_CREATE(d, client)
	return client:emit('threadCreate', newChannel(client, d))
end

--[=[
@e threadUpdate
@p thread Channel
@d Emitted when a thread changes.
]=]
function events.THREAD_UPDATE(d, client)
	return client:emit('threadUpdate', newChannel(client, d))
end

--[=[
@e threadDelete
@p thread Channel
@d Emitted when a thread is deleted.
]=]
function events.THREAD_DELETE(d, client)
	return client:emit('threadDelete', deleteChannel(client, d))
end

--[=[
@e roleCreate
@p role Role
@d Emitted when a role is created.
]=]
function events.GUILD_ROLE_CREATE(d, client)
	d.role.guild_id = d.guild_id
	return client:emit('roleCreate', newRole(client, d.role))
end

--[=[
@e roleUpdate
@p role Role
@d Emitted when a role changes.
]=]
function events.GUILD_ROLE_UPDATE(d, client)
	d.role.guild_id = d.guild_id
	return client:emit('roleUpdate', newRole(client, d.role))
end

--[=[
@e roleDelete
@p role Role
@d Emitted when a role is deleted.
]=]
function events.GUILD_ROLE_DELETE(d, client)
	local role = uncache(client._roles, d.guild_id, d.role_id) or Role({id = d.role_id, guild_id = d.guild_id}, client)
	return client:emit('roleDelete', role)
end

--[=[
@e memberJoin
@p member Member
@d Emitted when a user joins a guild. Needs the `guildMembers` intent.
]=]
function events.GUILD_MEMBER_ADD(d, client)
	countMember(client, d.guild_id, 1)
	return client:emit('memberJoin', newMember(client, d))
end

--[=[
@e memberUpdate
@p member Member
@d Emitted when a member changes. Needs the `guildMembers` intent.
]=]
function events.GUILD_MEMBER_UPDATE(d, client)
	local members = client._members[d.guild_id]
	return client:emit('memberUpdate', newMember(client, merge(members and members[d.user.id], d)))
end

--[=[
@e memberLeave
@p member Member
@d Emitted when a member leaves or is removed. Needs the `guildMembers` intent.
]=]
function events.GUILD_MEMBER_REMOVE(d, client)
	countMember(client, d.guild_id, -1)
	local member = uncache(client._members, d.guild_id, d.user.id) or Member(d, client)
	return client:emit('memberLeave', member)
end

--[=[
@e emojisUpdate
@p guild Guild
@d Emitted when a guild's emojis change.
]=]
function events.GUILD_EMOJIS_UPDATE(d, client)
	if not client._guilds[d.guild_id] then return end
	return client:emit('emojisUpdate', newGuild(client, {id = d.guild_id, emojis = d.emojis}))
end

--[=[
@e stickersUpdate
@p guild Guild
@d Emitted when a guild's stickers change.
]=]
function events.GUILD_STICKERS_UPDATE(d, client)
	if not client._guilds[d.guild_id] then return end
	return client:emit('stickersUpdate', newGuild(client, {id = d.guild_id, stickers = d.stickers}))
end

--[=[
@e messageCreate
@p message Message
@d Emitted when a message is sent.
]=]
function events.MESSAGE_CREATE(d, client)
	return client:emit('messageCreate', cacheMessage(client, Message(d, client)))
end

--[=[
@e messageUpdate
@p message Message
@d Emitted when a message changes.
]=]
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

--[=[
@e reactionAdd
@p reaction Reaction
@d Emitted when someone reacts to a message.
]=]
function events.MESSAGE_REACTION_ADD(d, client)
	return client:emit('reactionAdd', Reaction(d, client))
end

--[=[
@e reactionRemove
@p reaction Reaction
@d Emitted when someone removes a reaction.
]=]
function events.MESSAGE_REACTION_REMOVE(d, client)
	return client:emit('reactionRemove', Reaction(d, client))
end

--[=[
@e reactionRemoveAll
@p reaction Reaction
@d Emitted when every reaction of a message is removed. The reaction has no emoji or user.
]=]
function events.MESSAGE_REACTION_REMOVE_ALL(d, client)
	return client:emit('reactionRemoveAll', Reaction(d, client))
end

--[=[
@e reactionRemoveEmoji
@p reaction Reaction
@d Emitted when every reaction of one emoji is removed. The reaction has no user.
]=]
function events.MESSAGE_REACTION_REMOVE_EMOJI(d, client)
	return client:emit('reactionRemoveEmoji', Reaction(d, client))
end

--[=[
@e voiceStateUpdate
@p state VoiceState
@p old VoiceState? The previous state, if the user was in a voice channel.
@d Emitted when someone joins, leaves or moves between voice channels, or mutes, deafens or streams.
]=]
--[=[
@e voiceChannelLeave
@p state VoiceState The state in the channel that was left.
@d Emitted when someone leaves or moves out of a voice channel.
]=]
--[=[
@e voiceChannelJoin
@p state VoiceState
@d Emitted when someone joins or moves into a voice channel.
]=]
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

--[=[
@e presenceUpdate
@p presence Presence
@p old Presence? The previous presence, if the member was not offline.
@d Emitted when a member's status or activities change. Needs the `guildPresences` intent.
]=]
function events.PRESENCE_UPDATE(d, client)
	local presences = client._presences[d.guild_id]
	local old = presences and presences[d.user.id]
	return client:emit('presenceUpdate', newPresence(client, d), old)
end

--[=[
@e typingStart
@p userId string
@p channelId string
@p timestamp integer Unix time in seconds.
@p guildId string? The ID of the guild.
@d Emitted when someone starts typing.
]=]
function events.TYPING_START(d, client)
	return client:emit('typingStart', d.user_id, d.channel_id, d.timestamp, d.guild_id)
end

--[=[
@e pinsUpdate
@p channel Channel
@d Emitted when a message is pinned or unpinned.
]=]
function events.CHANNEL_PINS_UPDATE(d, client)
	local group = client._channelGroups[d.channel_id]
	local old = group and client._channels[group][d.channel_id]
	local data = {id = d.channel_id, guild_id = d.guild_id, last_pin_timestamp = d.last_pin_timestamp or json.null}
	return client:emit('pinsUpdate', old and newChannel(client, merge(old, data)) or Channel(data, client))
end

--[=[
@e threadListSync
@p guildId string
@p threads Iterable<Channel>
@d Emitted when the bot gains access to a channel and gets its active threads.
]=]
function events.THREAD_LIST_SYNC(d, client)
	local threads = {}
	for _, v in ipairs(d.threads) do
		v.guild_id = d.guild_id
		table.insert(threads, newChannel(client, v))
	end
	return client:emit('threadListSync', d.guild_id, Iterable(threads, 'id'))
end

--[=[
@e threadMemberUpdate
@p member ThreadMember
@d Emitted when the bot's own thread membership changes.
]=]
function events.THREAD_MEMBER_UPDATE(d, client)
	return client:emit('threadMemberUpdate', ThreadMember(d, client))
end

--[=[
@e threadMembersUpdate
@p thread Channel
@p added Iterable<ThreadMember>
@p removedIds string[]
@d Emitted when users join or leave a thread. Needs the `guildMembers` intent for other users.
]=]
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

--[=[
@e userBan
@p ban Ban
@d Emitted when a user is banned.
]=]
function events.GUILD_BAN_ADD(d, client)
	return client:emit('userBan', Ban(d, client))
end

--[=[
@e userUnban
@p ban Ban
@d Emitted when a ban is removed.
]=]
function events.GUILD_BAN_REMOVE(d, client)
	return client:emit('userUnban', Ban(d, client))
end

--[=[
@e auditLogEntryCreate
@p entry AuditLogEntry
@d Emitted when a new audit log entry is added. Needs the View Audit Log permission.
]=]
function events.GUILD_AUDIT_LOG_ENTRY_CREATE(d, client)
	return client:emit('auditLogEntryCreate', AuditLogEntry(d, client))
end

--[=[
@e integrationsUpdate
@p guildId string
@d Emitted when a guild's integrations change.
]=]
function events.GUILD_INTEGRATIONS_UPDATE(d, client)
	return client:emit('integrationsUpdate', d.guild_id)
end

--[=[
@e integrationCreate
@p integration Integration
@d Emitted when an integration is added.
]=]
function events.INTEGRATION_CREATE(d, client)
	return client:emit('integrationCreate', Integration(d, client))
end

--[=[
@e integrationUpdate
@p integration Integration
@d Emitted when an integration changes.
]=]
function events.INTEGRATION_UPDATE(d, client)
	return client:emit('integrationUpdate', Integration(d, client))
end

--[=[
@e integrationDelete
@p integration Integration
@d Emitted when an integration is removed. Only `id`, `guildId` and `applicationId` are set.
]=]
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

--[=[
@e rateLimited
@p opcode integer
@p retryAfter number Seconds to wait.
@p meta table
@d Emitted when a gateway request, like `requestMembers`, was rate limited.
]=]
function events.RATE_LIMITED(d, client)
	local meta = d.meta or {}
	if meta.nonce then
		client:_finishRequest(meta.nonce, nil, string.format('Rate limited, retry after %s seconds', d.retry_after))
	end
	return client:emit('rateLimited', d.opcode, d.retry_after, meta)
end

--[=[
@e scheduledEventCreate
@p event ScheduledEvent
@d Emitted when a scheduled event is created.
]=]
function events.GUILD_SCHEDULED_EVENT_CREATE(d, client)
	return client:emit('scheduledEventCreate', newScheduledEvent(client, d))
end

--[=[
@e scheduledEventUpdate
@p event ScheduledEvent
@d Emitted when a scheduled event changes, also when it starts or ends.
]=]
function events.GUILD_SCHEDULED_EVENT_UPDATE(d, client)
	return client:emit('scheduledEventUpdate', newScheduledEvent(client, d))
end

--[=[
@e scheduledEventDelete
@p event ScheduledEvent
@d Emitted when a scheduled event is deleted.
]=]
function events.GUILD_SCHEDULED_EVENT_DELETE(d, client)
	return client:emit('scheduledEventDelete', uncache(client._scheduledEvents, d.guild_id, d.id) or ScheduledEvent(d, client))
end

--[=[
@e scheduledEventUserAdd
@p eventId string
@p userId string
@p guildId string
@d Emitted when a user is interested in a scheduled event.
]=]
function events.GUILD_SCHEDULED_EVENT_USER_ADD(d, client)
	return client:emit('scheduledEventUserAdd', d.guild_scheduled_event_id, d.user_id, d.guild_id)
end

--[=[
@e scheduledEventUserRemove
@p eventId string
@p userId string
@p guildId string
@d Emitted when a user is no longer interested in a scheduled event.
]=]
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

--[=[
@e soundboardSoundCreate
@p sound SoundboardSound
@d Emitted when a soundboard sound is added.
]=]
function events.GUILD_SOUNDBOARD_SOUND_CREATE(d, client)
	return client:emit('soundboardSoundCreate', newSound(client, d))
end

--[=[
@e soundboardSoundUpdate
@p sound SoundboardSound
@d Emitted when a soundboard sound changes.
]=]
function events.GUILD_SOUNDBOARD_SOUND_UPDATE(d, client)
	return client:emit('soundboardSoundUpdate', newSound(client, d))
end

--[=[
@e soundboardSoundDelete
@p sound SoundboardSound
@d Emitted when a soundboard sound is deleted.
]=]
function events.GUILD_SOUNDBOARD_SOUND_DELETE(d, client)
	return client:emit('soundboardSoundDelete', uncache(client._soundboardSounds, d.guild_id, d.sound_id) or SoundboardSound(d, client))
end

--[=[
@e soundboardSoundsUpdate
@p guildId string
@p sounds Iterable<SoundboardSound>
@d Emitted when several soundboard sounds of a guild change at once.
]=]
function events.GUILD_SOUNDBOARD_SOUNDS_UPDATE(d, client)
	return client:emit('soundboardSoundsUpdate', d.guild_id, newSounds(client, d))
end

--[=[
@e soundboardSounds
@p guildId string
@p sounds Iterable<SoundboardSound>
@d Emitted with a guild's soundboard sounds, after `client:requestSoundboardSounds`.
]=]
function events.SOUNDBOARD_SOUNDS(d, client)
	return client:emit('soundboardSounds', d.guild_id, newSounds(client, d))
end

--[=[
@e stageInstanceCreate
@p stage StageInstance
@d Emitted when a stage goes live.
]=]
function events.STAGE_INSTANCE_CREATE(d, client)
	return client:emit('stageInstanceCreate', newStageInstance(client, d))
end

--[=[
@e stageInstanceUpdate
@p stage StageInstance
@d Emitted when a stage changes.
]=]
function events.STAGE_INSTANCE_UPDATE(d, client)
	return client:emit('stageInstanceUpdate', newStageInstance(client, d))
end

--[=[
@e stageInstanceDelete
@p stage StageInstance
@d Emitted when a stage ends.
]=]
function events.STAGE_INSTANCE_DELETE(d, client)
	return client:emit('stageInstanceDelete', uncache(client._stageInstances, d.guild_id, d.id) or StageInstance(d, client))
end

--[=[
@e inviteCreate
@p invite Invite
@d Emitted when an invite is created.
]=]
function events.INVITE_CREATE(d, client)
	return client:emit('inviteCreate', Invite(d, client))
end

--[=[
@e inviteDelete
@p invite Invite
@d Emitted when an invite is deleted. Only `code`, `channelId` and `guildId` are set.
]=]
function events.INVITE_DELETE(d, client)
	return client:emit('inviteDelete', Invite(d, client))
end

--[=[
@e webhooksUpdate
@p channelId string
@p guildId string
@d Emitted when a channel's webhooks change.
]=]
function events.WEBHOOKS_UPDATE(d, client)
	return client:emit('webhooksUpdate', d.channel_id, d.guild_id)
end

--[=[
@e autoModerationRuleCreate
@p rule AutoModerationRule
@d Emitted when an auto moderation rule is created. Needs the `autoModerationConfiguration` intent.
]=]
function events.AUTO_MODERATION_RULE_CREATE(d, client)
	return client:emit('autoModerationRuleCreate', AutoModerationRule(d, client))
end

--[=[
@e autoModerationRuleUpdate
@p rule AutoModerationRule
@d Emitted when an auto moderation rule changes.
]=]
function events.AUTO_MODERATION_RULE_UPDATE(d, client)
	return client:emit('autoModerationRuleUpdate', AutoModerationRule(d, client))
end

--[=[
@e autoModerationRuleDelete
@p rule AutoModerationRule
@d Emitted when an auto moderation rule is deleted.
]=]
function events.AUTO_MODERATION_RULE_DELETE(d, client)
	return client:emit('autoModerationRuleDelete', AutoModerationRule(d, client))
end

--[=[
@e autoModerationActionExecution
@p execution AutoModerationExecution
@d Emitted when an auto moderation rule acts. Needs the `autoModerationExecution` intent.
]=]
function events.AUTO_MODERATION_ACTION_EXECUTION(d, client)
	return client:emit('autoModerationActionExecution', AutoModerationExecution(d, client))
end

--[=[
@e entitlementCreate
@p entitlement Entitlement
@d Emitted when a user or guild buys or is given an SKU.
]=]
function events.ENTITLEMENT_CREATE(d, client)
	return client:emit('entitlementCreate', Entitlement(d, client))
end

--[=[
@e entitlementUpdate
@p entitlement Entitlement
@d Emitted when an entitlement changes, like when a subscription renews.
]=]
function events.ENTITLEMENT_UPDATE(d, client)
	return client:emit('entitlementUpdate', Entitlement(d, client))
end

--[=[
@e entitlementDelete
@p entitlement Entitlement
@d Emitted when an entitlement is removed.
]=]
function events.ENTITLEMENT_DELETE(d, client)
	return client:emit('entitlementDelete', Entitlement(d, client))
end

--[=[
@e subscriptionCreate
@p subscription Subscription
@d Emitted when a user subscribes.
]=]
function events.SUBSCRIPTION_CREATE(d, client)
	return client:emit('subscriptionCreate', Subscription(d, client))
end

--[=[
@e subscriptionUpdate
@p subscription Subscription
@d Emitted when a subscription changes.
]=]
function events.SUBSCRIPTION_UPDATE(d, client)
	return client:emit('subscriptionUpdate', Subscription(d, client))
end

--[=[
@e subscriptionDelete
@p subscription Subscription
@d Emitted when a subscription is deleted.
]=]
function events.SUBSCRIPTION_DELETE(d, client)
	return client:emit('subscriptionDelete', Subscription(d, client))
end

--[=[
@e commandPermissionsUpdate
@p id string The ID of the command, or of the application for all commands.
@p guildId string
@p permissions table[]
@d Emitted when the permissions of one of the bot's commands change in a guild.
]=]
function events.APPLICATION_COMMAND_PERMISSIONS_UPDATE(d, client)
	return client:emit('commandPermissionsUpdate', d.id, d.guild_id, d.permissions)
end

--[=[
@e pollVoteAdd
@p userId string
@p channelId string
@p messageId string
@p answerId integer
@p guildId string? The ID of the guild.
@d Emitted when someone votes in a poll. Needs the `guildMessagePolls` or `directMessagePolls` intent.
]=]
function events.MESSAGE_POLL_VOTE_ADD(d, client)
	return client:emit('pollVoteAdd', d.user_id, d.channel_id, d.message_id, d.answer_id, d.guild_id)
end

--[=[
@e pollVoteRemove
@p userId string
@p channelId string
@p messageId string
@p answerId integer
@p guildId string? The ID of the guild.
@d Emitted when someone removes their vote.
]=]
function events.MESSAGE_POLL_VOTE_REMOVE(d, client)
	return client:emit('pollVoteRemove', d.user_id, d.channel_id, d.message_id, d.answer_id, d.guild_id)
end

--[=[
@e voiceChannelEffect
@p effect VoiceChannelEffect
@d Emitted when someone sends an emoji reaction or soundboard sound in a voice channel the bot is in.
]=]
function events.VOICE_CHANNEL_EFFECT_SEND(d, client)
	return client:emit('voiceChannelEffect', VoiceChannelEffect(d, client))
end

--[=[
@e voiceChannelStatusUpdate
@p channelId string
@p status string?
@p guildId string
@d Emitted when the status text of a voice channel changes.
]=]
function events.VOICE_CHANNEL_STATUS_UPDATE(d, client)
	return client:emit('voiceChannelStatusUpdate', d.id, nullable(d.status), d.guild_id)
end

--[=[
@e voiceChannelStartTimeUpdate
@p channelId string
@p startTime integer? Unix time in seconds, `nil` when the channel is empty.
@p guildId string
@d Emitted when a voice channel becomes active or empty.
]=]
function events.VOICE_CHANNEL_START_TIME_UPDATE(d, client)
	return client:emit('voiceChannelStartTimeUpdate', d.id, nullable(d.voice_start_time), d.guild_id)
end

--[=[
@e channelInfo
@p guildId string
@p channels table[]
@d Emitted with the status and start time of a guild's voice channels, after `guild:requestChannelInfo`.
]=]
function events.CHANNEL_INFO(d, client)
	return client:emit('channelInfo', d.guild_id, d.channels)
end

--[=[
@e interactionCreate
@p interaction Interaction
@d Emitted for slash commands, context menu commands, component clicks, autocomplete and modal submits.
]=]
function events.INTERACTION_CREATE(d, client)
	return client:emit('interactionCreate', Interaction(d, client))
end

return events
