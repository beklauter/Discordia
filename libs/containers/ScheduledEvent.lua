--[=[
@c ScheduledEvent x Container
@d A scheduled event of a guild.
]=]

local Container = require('./Container')
local Iterable = require('../utils/Iterable')
local class = require('../class')

local ScheduledEvent, get = class('ScheduledEvent', Container)

Container._fields(get, {'guild_id', 'channel_id', 'creator_id', 'name', 'description', 'scheduled_start_time', 'scheduled_end_time', 'privacy_level', 'status', 'entity_type', 'entity_id', 'entity_metadata', 'user_count', 'image', 'recurrence_rule'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p channelId string? The ID of the stage or voice channel.]=]
--[=[@p creatorId string? The ID of the user who created it.]=]
--[=[@p name string The event's name.]=]
--[=[@p description string? The description.]=]
--[=[@p scheduledStartTime string When it starts, as an ISO 8601 timestamp.]=]
--[=[@p scheduledEndTime string? When it ends.]=]
--[=[@p privacyLevel integer A value of `enums.guildScheduledEventPrivacyLevel`.]=]
--[=[@p status integer A value of `enums.guildScheduledEventStatus`.]=]
--[=[@p entityType integer A value of `enums.guildScheduledEventEntityType`.]=]
--[=[@p entityId string? The ID of the stage instance.]=]
--[=[@p entityMetadata table? The raw metadata, with the `location` of external events.]=]
--[=[@p userCount integer? The number of interested users, with `with_user_count`.]=]
--[=[@p image string? The cover image hash.]=]
--[=[@p recurrenceRule table? The raw rule for repeating events.]=]

function ScheduledEvent:__init(data, client)
	Container.__init(self, data, client)
	if data.creator then
		self._creator = client:_newUser(data.creator)
	end
end

--[=[@p creator User? The user who created it.]=]
function get:creator()
	return self._creator
end

--[=[@p imageURL string? A link to the cover image.]=]
function get:imageURL()
	return Container._image('guild-events/' .. self.id, self.image)
end

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r ScheduledEvent
@d Changes the event; set `status` to start, end or cancel it. `payload` takes the fields of Discord's Modify Guild Scheduled Event request.
]=]
function ScheduledEvent:edit(payload, reason)
	local client = self._client
	return client:_object(ScheduledEvent, self.guildId, client._api:updateGuildScheduledEvent(self.guildId, self.id, payload, reason))
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the event.
]=]
function ScheduledEvent:delete(reason)
	return self._client:_done(self._client._api:deleteGuildScheduledEvent(self.guildId, self.id, reason))
end

--[=[
@m getUsers
@t http
@op query table Discord's fields `limit`, `with_member`, `before` and `after`.
@r Iterable<User>
@d Requests the users interested in the event.
]=]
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
