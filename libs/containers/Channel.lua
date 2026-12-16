local Container = require('./Container')
local Iterable = require('../utils/Iterable')
local class = require('../class')

local Channel, get = class('Channel', Container)

Container.fields(get, {'type', 'guild_id', 'position', 'name', 'topic', 'nsfw', 'last_message_id', 'bitrate', 'user_limit', 'rate_limit_per_user', 'parent_id', 'owner_id', 'last_pin_timestamp', 'rtc_region', 'flags', 'permission_overwrites'})

function get:mention()
	return '<#' .. self.id .. '>'
end

function Channel:getGuild()
	return self.guildId and self._client:getGuild(self.guildId)
end

function Channel:send(payload, files)
	return self._client:_message(self._client._api:createMessage(self.id, self._client:_payload(payload), files))
end

function Channel:getMessage(id)
	return self._client:getMessage(self.id, id)
end

function Channel:getVoiceStates()
	local states = {}
	for _, state in pairs(self._client._voiceStates[self.guildId] or {}) do
		if state.channelId == self.id then
			table.insert(states, state)
		end
	end
	return Iterable(states, 'id')
end

function Channel:join()
	return self._client:_joinVoice(self.guildId, self.id)
end

function Channel:delete(reason)
	return self._client:_done(self._client._api:deleteChannel(self.id, reason))
end

return Channel
