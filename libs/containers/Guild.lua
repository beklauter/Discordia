--[=[
@c Guild x Container
@d A Discord server. A guild's channels, roles, members, voice states and presences are cached separately and are read with the `get` methods.
]=]

local Container = require('./Container')
local AuditLogEntry = require('./AuditLogEntry')
local AutoModerationRule = require('./AutoModerationRule')
local Ban = require('./Ban')
local Channel = require('./Channel')
local Emoji = require('./Emoji')
local Integration = require('./Integration')
local Invite = require('./Invite')
local Member = require('./Member')
local Role = require('./Role')
local ScheduledEvent = require('./ScheduledEvent')
local SoundboardSound = require('./SoundboardSound')
local Sticker = require('./Sticker')
local Webhook = require('./Webhook')
local Iterable = require('../utils/Iterable')
local class = require('../class')

local REQUEST_CHANNEL_INFO = 43

local Guild, get = class('Guild', Container)

Container._fields(get, {'name', 'icon', 'splash', 'banner', 'description', 'owner_id', 'afk_channel_id', 'system_channel_id', 'rules_channel_id', 'verification_level', 'features', 'emojis', 'stickers', 'member_count', 'large', 'unavailable', 'joined_at', 'premium_tier', 'premium_subscription_count', 'preferred_locale', 'vanity_url_code', 'nsfw_level'})

--[=[@p name string The guild's name.]=]
--[=[@p icon string? The icon hash. Use `iconURL` for a link.]=]
--[=[@p splash string? The invite splash hash.]=]
--[=[@p banner string? The banner hash.]=]
--[=[@p description string? The description of a community guild.]=]
--[=[@p ownerId string The ID of the owner.]=]
--[=[@p afkChannelId string? The ID of the AFK voice channel.]=]
--[=[@p systemChannelId string? The ID of the channel for join and boost messages.]=]
--[=[@p rulesChannelId string? The ID of the rules channel of a community guild.]=]
--[=[@p verificationLevel integer A value of `enums.verificationLevel`.]=]
--[=[@p features string[] Discord's guild feature names, like `COMMUNITY`.]=]
--[=[@p emojis table[] The guild's raw emoji objects. `getEmojis` returns them as objects.]=]
--[=[@p stickers table[] The guild's raw sticker objects. `getStickers` returns them as objects.]=]
--[=[@p memberCount integer? The number of members. Kept up to date by join and leave events.]=]
--[=[@p large boolean? Whether the guild counts as large for the gateway.]=]
--[=[@p unavailable boolean? Whether the guild is unavailable because of an outage.]=]
--[=[@p joinedAt string? When the bot joined, as an ISO 8601 timestamp.]=]
--[=[@p premiumTier integer The boost level, 0 to 3.]=]
--[=[@p premiumSubscriptionCount integer? The number of boosts.]=]
--[=[@p preferredLocale string The locale of a community guild, like `en-US`.]=]
--[=[@p vanityUrlCode string? The vanity invite code.]=]
--[=[@p nsfwLevel integer A value of `enums.guildNSFWContentLevel`.]=]

--[=[@p iconURL string? A link to the icon.]=]
function get:iconURL()
	return Container._image('icons/' .. self.id, self.icon)
end

local function list(objects)
	local arr = {}
	for _, obj in pairs(objects or {}) do
		table.insert(arr, obj)
	end
	return Iterable(arr, 'id')
end

--[=[
@m getChannels
@t mem
@r Iterable<Channel>
@d Returns the guild's cached channels and threads.
]=]
function Guild:getChannels()
	return list(self._client._channels[self.id])
end

--[=[
@m getRoles
@t mem
@r Iterable<Role>
@d Returns the guild's cached roles.
]=]
function Guild:getRoles()
	return list(self._client._roles[self.id])
end

--[=[
@m getMembers
@t mem
@r Iterable<Member>
@d Returns the guild's cached members. Without the `guildMembers` intent, only some members are cached; `requestMembers` loads more.
]=]
function Guild:getMembers()
	return list(self._client._members[self.id])
end

--[=[
@m getChannel
@t mem
@p id string
@r Channel?
@d Returns a cached channel or thread of the guild.
]=]
function Guild:getChannel(id)
	local channels = self._client._channels[self.id]
	return channels and channels[id]
end

--[=[
@m getRole
@t mem
@p id string
@r Role?
@d Returns a cached role of the guild.
]=]
function Guild:getRole(id)
	local roles = self._client._roles[self.id]
	return roles and roles[id]
end

--[=[
@m getMember
@t http
@p id string
@r Member
@d Returns a member from the cache, or requests it when it is not cached.
]=]
function Guild:getMember(id)
	return self._client:getMember(self.id, id)
end

local function find(store, guildId, id)
	local objects = store[guildId]
	return objects and objects[id]
end

--[=[
@m getVoiceStates
@t mem
@r Iterable<VoiceState>
@d Returns the voice states of everyone in the guild's voice channels.
]=]
function Guild:getVoiceStates()
	return list(self._client._voiceStates[self.id])
end

--[=[
@m getVoiceState
@t mem
@p userId string
@r VoiceState?
@d Returns the voice state of a user who is in one of the guild's voice channels.
]=]
function Guild:getVoiceState(userId)
	return find(self._client._voiceStates, self.id, userId)
end

--[=[
@m getPresences
@t mem
@r Iterable<Presence>
@d Returns the cached presences of members who are not offline. Needs the `guildPresences` intent.
]=]
function Guild:getPresences()
	return list(self._client._presences[self.id])
end

--[=[
@m getPresence
@t mem
@p userId string
@r Presence?
@d Returns the cached presence of a member who is not offline.
]=]
function Guild:getPresence(userId)
	return find(self._client._presences, self.id, userId)
end

--[=[
@m getStageInstances
@t mem
@r Iterable<StageInstance>
@d Returns the guild's live stage instances.
]=]
function Guild:getStageInstances()
	return list(self._client._stageInstances[self.id])
end

--[=[
@m getScheduledEvents
@t http
@r Iterable<ScheduledEvent>
@d Returns the guild's scheduled events from the cache, or requests them when the guild is not cached.
]=]
function Guild:getScheduledEvents()
	local client = self._client
	local events = client._scheduledEvents[self.id]
	if events then return list(events) end
	return client:_list(ScheduledEvent, self.id, client._api:listGuildScheduledEvents(self.id, {with_user_count = true}))
end

--[=[
@m getSoundboardSounds
@t http
@r Iterable<SoundboardSound>
@d Returns the guild's soundboard sounds from the cache, or requests them when the guild is not cached.
]=]
function Guild:getSoundboardSounds()
	local client = self._client
	local sounds = client._soundboardSounds[self.id]
	if sounds then return list(sounds) end
	local data, err = client._api:listGuildSoundboardSounds(self.id)
	return client:_list(SoundboardSound, self.id, data and data.items, err)
end

--[=[
@m getEmojis
@t mem
@r Iterable<Emoji>
@d Returns the guild's emojis.
]=]
function Guild:getEmojis()
	return self._client:_list(Emoji, self.id, self._data.emojis or {})
end

--[=[
@m getStickers
@t mem
@r Iterable<Sticker>
@d Returns the guild's stickers.
]=]
function Guild:getStickers()
	return self._client:_list(Sticker, self.id, self._data.stickers or {})
end

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Guild
@d Changes the guild. `payload` takes the fields of Discord's Modify Guild request, like `name` or `icon`.
]=]
function Guild:edit(payload, reason)
	local client = self._client
	return client:_object(Guild, nil, client._api:updateGuild(self.id, payload, reason))
end

--[=[
@m leave
@t http
@r boolean
@d Makes the bot leave the guild.
]=]
function Guild:leave()
	return self._client:_done(self._client._api:leaveGuild(self.id))
end

local function creator(constructor, method)
	return function(self, payload, reason)
		local client = self._client
		return client:_object(constructor, self.id, client._api[method](client._api, self.id, payload, reason))
	end
end

--[=[
@m createChannel
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Channel
@d Creates a channel. `payload` takes `name`, `type` and the other fields of Discord's Create Guild Channel request.
]=]
Guild.createChannel = creator(Channel, 'createGuildChannel')
--[=[
@m createRole
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Role
@d Creates a role. `payload` takes `name`, `permissions`, `color` and the other fields of Discord's Create Guild Role request.
]=]
Guild.createRole = creator(Role, 'createGuildRole')
--[=[
@m createEmoji
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Emoji
@d Uploads an emoji. `payload` takes `name`, `image` (a data URI) and `roles`.
]=]
Guild.createEmoji = creator(Emoji, 'createGuildEmoji')
--[=[
@m createSticker
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Sticker
@d Uploads a sticker. `payload` takes `name`, `description`, `tags` and `file` as `{name, content}`.
]=]
Guild.createSticker = creator(Sticker, 'createGuildSticker')
--[=[
@m createScheduledEvent
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r ScheduledEvent
@d Creates a scheduled event. `payload` takes `name`, `scheduled_start_time`, `entity_type` and the other fields of Discord's request.
]=]
Guild.createScheduledEvent = creator(ScheduledEvent, 'createGuildScheduledEvent')
--[=[
@m createSoundboardSound
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r SoundboardSound
@d Uploads a soundboard sound. `payload` takes `name`, `sound` (a data URI) and optional `volume`, `emoji_id` or `emoji_name`.
]=]
Guild.createSoundboardSound = creator(SoundboardSound, 'createGuildSoundboardSound')
--[=[
@m createAutoModerationRule
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r AutoModerationRule
@d Creates an auto moderation rule. `payload` takes `name`, `event_type`, `trigger_type`, `actions` and the other fields of Discord's request.
]=]
Guild.createAutoModerationRule = creator(AutoModerationRule, 'createAutoModerationRule')

local function lister(constructor, method)
	return function(self, query)
		local client = self._client
		return client:_list(constructor, self.id, client._api[method](client._api, self.id, query))
	end
end

--[=[
@m getBans
@t http
@op query table Discord's paging fields `limit`, `before` and `after`.
@r Iterable<Ban>
@d Requests the guild's bans.
]=]
Guild.getBans = lister(Ban, 'listGuildBans')
--[=[
@m getInvites
@t http
@r Iterable<Invite>
@d Requests the guild's invites.
]=]
Guild.getInvites = lister(Invite, 'listGuildInvites')
--[=[
@m getWebhooks
@t http
@r Iterable<Webhook>
@d Requests the guild's webhooks.
]=]
Guild.getWebhooks = lister(Webhook, 'getGuildWebhooks')
--[=[
@m getIntegrations
@t http
@r Iterable<Integration>
@d Requests the guild's integrations.
]=]
Guild.getIntegrations = lister(Integration, 'listGuildIntegrations')
--[=[
@m getAutoModerationRules
@t http
@r Iterable<AutoModerationRule>
@d Requests the guild's auto moderation rules.
]=]
Guild.getAutoModerationRules = lister(AutoModerationRule, 'listAutoModerationRules')
--[=[
@m listMembers
@t http
@op query table Discord's paging fields `limit` (up to 1000) and `after`.
@r Iterable<Member>
@d Requests members in the order they joined. Needs the `guildMembers` intent.
]=]
Guild.listMembers = lister(Member, 'listGuildMembers')

--[=[
@m searchMembers
@t http
@p query string
@op limit integer Up to 1000, default 1.
@r Iterable<Member>
@d Requests the members whose username or nickname starts with `query`.
]=]
function Guild:searchMembers(query, limit)
	local client = self._client
	return client:_list(Member, self.id, client._api:searchGuildMembers(self.id, {query = query, limit = limit}))
end

--[=[
@m getBan
@t http
@p userId string
@r Ban
@d Requests the ban of one user.
]=]
function Guild:getBan(userId)
	local client = self._client
	return client:_object(Ban, self.id, client._api:getGuildBan(self.id, userId))
end

--[=[
@m banUser
@t http
@p userId string
@op reason string Reason shown in the audit log.
@op deleteMessageSeconds integer Delete the user's messages of the last seconds, up to 604800.
@r boolean
@d Bans a user, who does not have to be a member.
]=]
function Guild:banUser(userId, reason, deleteMessageSeconds)
	local body = {delete_message_seconds = deleteMessageSeconds}
	return self._client:_done(self._client._api:banUserFromGuild(self.id, userId, body, reason))
end

--[=[
@m unbanUser
@t http
@p userId string
@op reason string Reason shown in the audit log.
@r boolean
@d Removes a user's ban.
]=]
function Guild:unbanUser(userId, reason)
	return self._client:_done(self._client._api:unbanUserFromGuild(self.id, userId, reason))
end

--[=[
@m kickUser
@t http
@p userId string
@op reason string Reason shown in the audit log.
@r boolean
@d Removes a member from the guild.
]=]
function Guild:kickUser(userId, reason)
	return self._client:_done(self._client._api:deleteGuildMember(self.id, userId, reason))
end

--[=[
@m getAuditLogs
@t http
@op query table Discord's filters `user_id`, `action_type`, `before`, `after` and `limit`.
@r Iterable<AuditLogEntry>
@d Requests entries of the audit log.
]=]
function Guild:getAuditLogs(query)
	local client = self._client
	local data, err = client._api:listGuildAuditLogEntries(self.id, query)
	return client:_list(AuditLogEntry, self.id, data and data.audit_log_entries, err)
end

--[=[
@m getActiveThreads
@t http
@r Iterable<Channel>
@d Requests every active thread of the guild.
]=]
function Guild:getActiveThreads()
	local client = self._client
	local data, err = client._api:getActiveGuildThreads(self.id)
	return client:_list(Channel, self.id, data and data.threads, err)
end

--[=[
@m getPruneCount
@t http
@op query table `days` (1 to 30) and `include_roles`.
@r integer
@d Requests how many members a prune would remove.
]=]
function Guild:getPruneCount(query)
	local data, err = self._client._api:previewPruneGuild(self.id, query)
	if not data then
		return nil, err
	end
	return data.pruned
end

--[=[
@m pruneMembers
@t http
@op payload table
@op reason string Reason shown in the audit log.
@r integer|boolean
@d Removes inactive members. `payload` takes `days`, `include_roles` and `compute_prune_count`. Returns the number of removed members, or `true` when `compute_prune_count` is `false`.
]=]
function Guild:pruneMembers(payload, reason)
	local data, err = self._client._api:pruneGuild(self.id, payload or {}, reason)
	if not data then
		return nil, err
	end
	return type(data.pruned) == 'number' and data.pruned or true
end

--[=[
@m requestMembers
@t ws
@op options table
@r Iterable<Member>?
@r string? err
@d Loads members over the gateway and caches them. Options: `query` (names that start with it, default: everyone), `limit` (default 0, no limit; needs the `guildMembers` intent), `userIds` (a list of IDs instead of a query) and `presences` (also load presences). Waits until every chunk has arrived, at most 10 seconds between chunks.
]=]
function Guild:requestMembers(options)
	return self._client:_requestMembers(self.id, options)
end

--[=[
@m requestChannelInfo
@t ws
@r boolean
@d Asks Discord for the status and start time of the guild's voice channels. They arrive in a `channelInfo` event. Returns `false` when the shard is not connected.
]=]
function Guild:requestChannelInfo()
	local shard = self._client:_shardFor(self.id)
	return shard and shard:_command(REQUEST_CHANNEL_INFO, {guild_id = self.id, fields = {'status', 'voice_start_time'}}) or false
end

return Guild
