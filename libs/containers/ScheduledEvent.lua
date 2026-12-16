local Container = require('./Container')
local Iterable = require('../utils/Iterable')
local class = require('../class')

local ScheduledEvent, get = class('ScheduledEvent', Container)

Container.fields(get, {'guild_id', 'channel_id', 'creator_id', 'name', 'description', 'scheduled_start_time', 'scheduled_end_time', 'privacy_level', 'status', 'entity_type', 'entity_id', 'entity_metadata', 'user_count', 'image', 'recurrence_rule'})

function ScheduledEvent:__init(data, client)
	Container.__init(self, data, client)
	if data.creator then
		self._creator = client:_newUser(data.creator)
	end
end

function get:creator()
	return self._creator
end

function get:imageURL()
	return Container.image('guild-events/' .. self.id, self.image)
end

function ScheduledEvent:edit(payload, reason)
	local client = self._client
	return client:_object(ScheduledEvent, self.guildId, client._api:updateGuildScheduledEvent(self.guildId, self.id, payload, reason))
end

function ScheduledEvent:delete(reason)
	return self._client:_done(self._client._api:deleteGuildScheduledEvent(self.guildId, self.id, reason))
end

function ScheduledEvent:getUsers(query)
	local client = self._client
	local data, err = client._api:listGuildScheduledEventUsers(self.guildId, self.id, query)
	if not data then return nil, err end
	local users = {}
	for _, v in ipairs(data) do
		table.insert(users, client:_newUser(v.user))
	end
	return Iterable(users, 'id')
end

return ScheduledEvent
