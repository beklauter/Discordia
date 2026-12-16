local Container = require('./Container')
local class = require('../class')

local StageInstance, get = class('StageInstance', Container)

Container.fields(get, {'guild_id', 'channel_id', 'topic', 'privacy_level', 'guild_scheduled_event_id'})

function StageInstance:edit(payload, reason)
	local client = self._client
	return client:_object(StageInstance, self.guildId, client._api:updateStageInstance(self.channelId, payload, reason))
end

function StageInstance:delete(reason)
	return self._client:_done(self._client._api:deleteStageInstance(self.channelId, reason))
end

return StageInstance
