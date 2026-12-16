local Container = require('./Container')
local Emoji = require('./Emoji')
local ScheduledEvent = require('./ScheduledEvent')
local SoundboardSound = require('./SoundboardSound')
local Sticker = require('./Sticker')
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
	return client:_list(ScheduledEvent, client._api:listGuildScheduledEvents(self.id, {with_user_count = true}))
end

function Guild:getSoundboardSounds()
	local client = self._client
	local sounds = client._soundboardSounds[self.id]
	if sounds then return list(sounds) end
	local data, err = client._api:listGuildSoundboardSounds(self.id)
	return client:_list(SoundboardSound, data and data.items, err, {guild_id = self.id})
end

function Guild:getEmojis()
	return self._client:_list(Emoji, self._data.emojis or {}, nil, {guild_id = self.id})
end

function Guild:getStickers()
	return self._client:_list(Sticker, self._data.stickers or {}, nil, {guild_id = self.id})
end

function Guild:requestMembers(options)
	return self._client:_requestMembers(self.id, options)
end

function Guild:requestChannelInfo()
	local shard = self._client:_shardFor(self.id)
	return shard and shard:_command(REQUEST_CHANNEL_INFO, {guild_id = self.id, fields = {'status', 'voice_start_time'}}) or false
end

return Guild
