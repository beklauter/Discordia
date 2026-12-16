--[=[
@c Entitlement x Container
@d Access of a user or guild to a premium offering (SKU) of the bot's application.
]=]

local Container = require('./Container')
local class = require('../class')

local Entitlement, get = class('Entitlement', Container)

Container._fields(get, {'sku_id', 'application_id', 'user_id', 'guild_id', 'type', 'deleted', 'starts_at', 'ends_at', 'consumed'})

--[=[@p skuId string The ID of the SKU.]=]
--[=[@p applicationId string The ID of the application.]=]
--[=[@p userId string? The ID of the user.]=]
--[=[@p guildId string? The ID of the guild.]=]
--[=[@p type integer A value of `enums.entitlementType`.]=]
--[=[@p deleted boolean Whether it was deleted.]=]
--[=[@p startsAt string? When it starts, as an ISO 8601 timestamp.]=]
--[=[@p endsAt string? When it ends.]=]
--[=[@p consumed boolean? Whether a consumable entitlement was used up.]=]

--[=[
@m consume
@t http
@r boolean
@d Marks a consumable entitlement as used up.
]=]
function Entitlement:consume()
	return self._client:_done(self._client._api:consumeEntitlement(self.applicationId, self.id))
end

--[=[
@m delete
@t http
@r boolean
@d Deletes a test entitlement.
]=]
function Entitlement:delete()
	return self._client:_done(self._client._api:deleteEntitlement(self.applicationId, self.id))
end

return Entitlement
