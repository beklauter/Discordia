local Container = require('./Container')
local class = require('../class')

local Entitlement, get = class('Entitlement', Container)

Container.fields(get, {'sku_id', 'application_id', 'user_id', 'guild_id', 'type', 'deleted', 'starts_at', 'ends_at', 'consumed'})

function Entitlement:consume()
	return self._client:_done(self._client._api:consumeEntitlement(self.applicationId, self.id))
end

function Entitlement:delete()
	return self._client:_done(self._client._api:deleteEntitlement(self.applicationId, self.id))
end

return Entitlement
