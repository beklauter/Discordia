local Container = require('./Container')
local class = require('../class')

local AuditLogEntry, get = class('AuditLogEntry', Container)

Container.fields(get, {'guild_id', 'target_id', 'changes', 'user_id', 'action_type', 'options', 'reason'})

return AuditLogEntry
