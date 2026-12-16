local Container = require('./Container')
local class = require('../class')

local Subscription, get = class('Subscription', Container)

Container.fields(get, {'user_id', 'sku_ids', 'entitlement_ids', 'renewal_sku_ids', 'current_period_start', 'current_period_end', 'status', 'canceled_at', 'country'})

return Subscription
