local Container = require('./Container')
local Iterable = require('../utils/Iterable')
local class = require('../class')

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

return Guild
