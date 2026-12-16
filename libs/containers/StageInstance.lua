--[=[
@c StageInstance x Container
@d A live stage in a stage channel.
]=]

local Container = require('./Container')
local class = require('../class')

local StageInstance, get = class('StageInstance', Container)

Container._fields(get, {'guild_id', 'channel_id', 'topic', 'privacy_level', 'guild_scheduled_event_id'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p channelId string The ID of the stage channel.]=]
--[=[@p topic string The topic.]=]
--[=[@p privacyLevel integer A value of `enums.stageInstancesPrivacyLevel`.]=]
--[=[@p guildScheduledEventId string? The ID of the scheduled event that started it.]=]

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r StageInstance
@d Changes the stage. `payload` takes `topic` and `privacy_level`.
]=]
function StageInstance:edit(payload, reason)
	local client = self._client
	return client:_object(StageInstance, self.guildId, client._api:updateStageInstance(self.channelId, payload, reason))
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Ends the stage.
]=]
function StageInstance:delete(reason)
	return self._client:_done(self._client._api:deleteStageInstance(self.channelId, reason))
end

return StageInstance
