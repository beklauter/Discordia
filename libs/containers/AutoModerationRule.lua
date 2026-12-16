local Container = require('./Container')
local class = require('../class')

local AutoModerationRule, get = class('AutoModerationRule', Container)

Container.fields(get, {'guild_id', 'name', 'creator_id', 'event_type', 'trigger_type', 'trigger_metadata', 'actions', 'enabled', 'exempt_roles', 'exempt_channels'})

function AutoModerationRule:edit(payload, reason)
	local client = self._client
	return client:_object(AutoModerationRule, self.guildId, client._api:updateAutoModerationRule(self.guildId, self.id, payload, reason))
end

function AutoModerationRule:delete(reason)
	return self._client:_done(self._client._api:deleteAutoModerationRule(self.guildId, self.id, reason))
end

return AutoModerationRule
