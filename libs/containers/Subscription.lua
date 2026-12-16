--[=[
@c Subscription x Container
@d A user's subscription to SKUs of the bot's application.
]=]

local Container = require('./Container')
local class = require('../class')

local Subscription, get = class('Subscription', Container)

Container._fields(get, {'user_id', 'sku_ids', 'entitlement_ids', 'renewal_sku_ids', 'current_period_start', 'current_period_end', 'status', 'canceled_at', 'country'})

--[=[@p userId string The ID of the user.]=]
--[=[@p skuIds string[] The IDs of the subscribed SKUs.]=]
--[=[@p entitlementIds string[] The IDs of the granted entitlements.]=]
--[=[@p renewalSkuIds string[]? The IDs of the SKUs at the next renewal.]=]
--[=[@p currentPeriodStart string When the current period started, as an ISO 8601 timestamp.]=]
--[=[@p currentPeriodEnd string When the current period ends.]=]
--[=[@p status integer 0 active, 1 ending, 2 inactive.]=]
--[=[@p canceledAt string? When it was canceled.]=]
--[=[@p country string? The country code of the payment.]=]

return Subscription
