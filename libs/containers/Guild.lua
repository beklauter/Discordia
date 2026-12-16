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

Container.fields(get, {'name', 'icon', 'splash', 'banner', 'description', 'owner_id', 'afk_channel_id', 'system_channel_id', 'rules_channel_id', 'verification_level', 'features', 'emojis', 'stickers', 'member_count', 'large', 'unavailable', 'joined_at', 'premium_tier', 'premium_subscription_count', 'preferred_locale', 'vanity_url_code', 'nsfw_level'})

function get:iconURL()
	return Container.image('icons/' .. self.id, self.icon)
end

local function list(objects)
	local arr = {}
	for _, obj in pairs(objects or {}) do
		table.insert(arr, obj)
	end
	return Iterable(arr, 'id')
end

function Guild:getChannels()
	return list(self._client._channels[self.id])
end

function Guild:getRoles()
	return list(self._client._roles[self.id])
end

function Guild:getMembers()
	return list(self._client._members[self.id])
end

function Guild:getChannel(id)
	local channels = self._client._channels[self.id]
	return channels and channels[id]
end

function Guild:getRole(id)
	local roles = self._client._roles[self.id]
	return roles and roles[id]
end

function Guild:getMember(id)
	return self._client:getMember(self.id, id)
end

local function find(store, guildId, id)
	local objects = store[guildId]
	return objects and objects[id]
end

function Guild:getVoiceStates()
	return list(self._client._voiceStates[self.id])
end

function Guild:getVoiceState(userId)
	return find(self._client._voiceStates, self.id, userId)
end

function Guild:getPresences()
	return list(self._client._presences[self.id])
end

function Guild:getPresence(userId)
	return find(self._client._presences, self.id, userId)
end

function Guild:getStageInstances()
	return list(self._client._stageInstances[self.id])
end

function Guild:getScheduledEvents()
	local client = self._client
	local events = client._scheduledEvents[self.id]
	if events then return list(events) end
	return client:_list(ScheduledEvent, self.id, client._api:listGuildScheduledEvents(self.id, {with_user_count = true}))
end

function Guild:getSoundboardSounds()
	local client = self._client
	local sounds = client._soundboardSounds[self.id]
	if sounds then return list(sounds) end
	local data, err = client._api:listGuildSoundboardSounds(self.id)
	return client:_list(SoundboardSound, self.id, data and data.items, err)
end

function Guild:getEmojis()
	return self._client:_list(Emoji, self.id, self._data.emojis or {})
end

function Guild:getStickers()
	return self._client:_list(Sticker, self.id, self._data.stickers or {})
end

function Guild:edit(payload, reason)
	local client = self._client
	return client:_object(Guild, nil, client._api:updateGuild(self.id, payload, reason))
end

function Guild:leave()
	return self._client:_done(self._client._api:leaveGuild(self.id))
end

local function creator(constructor, method)
	return function(self, payload, reason)
		local client = self._client
		return client:_object(constructor, self.id, client._api[method](client._api, self.id, payload, reason))
	end
end

Guild.createChannel = creator(Channel, 'createGuildChannel')
Guild.createRole = creator(Role, 'createGuildRole')
Guild.createEmoji = creator(Emoji, 'createGuildEmoji')
Guild.createSticker = creator(Sticker, 'createGuildSticker')
Guild.createScheduledEvent = creator(ScheduledEvent, 'createGuildScheduledEvent')
Guild.createSoundboardSound = creator(SoundboardSound, 'createGuildSoundboardSound')
Guild.createAutoModerationRule = creator(AutoModerationRule, 'createAutoModerationRule')

local function lister(constructor, method)
	return function(self, query)
		local client = self._client
		return client:_list(constructor, self.id, client._api[method](client._api, self.id, query))
	end
end

Guild.getBans = lister(Ban, 'listGuildBans')
Guild.getInvites = lister(Invite, 'listGuildInvites')
Guild.getWebhooks = lister(Webhook, 'getGuildWebhooks')
Guild.getIntegrations = lister(Integration, 'listGuildIntegrations')
Guild.getAutoModerationRules = lister(AutoModerationRule, 'listAutoModerationRules')
Guild.listMembers = lister(Member, 'listGuildMembers')

function Guild:searchMembers(query, limit)
	local client = self._client
	return client:_list(Member, self.id, client._api:searchGuildMembers(self.id, {query = query, limit = limit}))
end

function Guild:getBan(userId)
	local client = self._client
	return client:_object(Ban, self.id, client._api:getGuildBan(self.id, userId))
end

function Guild:banUser(userId, reason, deleteMessageSeconds)
	local body = {delete_message_seconds = deleteMessageSeconds}
	return self._client:_done(self._client._api:banUserFromGuild(self.id, userId, body, reason))
end

function Guild:unbanUser(userId, reason)
	return self._client:_done(self._client._api:unbanUserFromGuild(self.id, userId, reason))
end

function Guild:kickUser(userId, reason)
	return self._client:_done(self._client._api:deleteGuildMember(self.id, userId, reason))
end

function Guild:getAuditLogs(query)
	local client = self._client
	local data, err = client._api:listGuildAuditLogEntries(self.id, query)
	return client:_list(AuditLogEntry, self.id, data and data.audit_log_entries, err)
end

function Guild:getActiveThreads()
	local client = self._client
	local data, err = client._api:getActiveGuildThreads(self.id)
	return client:_list(Channel, self.id, data and data.threads, err)
end

function Guild:getPruneCount(query)
	local data, err = self._client._api:previewPruneGuild(self.id, query)
	if not data then
		return nil, err
	end
	return data.pruned
end

function Guild:pruneMembers(payload, reason)
	local data, err = self._client._api:pruneGuild(self.id, payload or {}, reason)
	if not data then
		return nil, err
	end
	return type(data.pruned) == 'number' and data.pruned or true
end

function Guild:requestMembers(options)
	return self._client:_requestMembers(self.id, options)
end

function Guild:requestChannelInfo()
	local shard = self._client:_shardFor(self.id)
	return shard and shard:_command(REQUEST_CHANNEL_INFO, {guild_id = self.id, fields = {'status', 'voice_start_time'}}) or false
end

return Guild
