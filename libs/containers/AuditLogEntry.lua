--[=[
@c AuditLogEntry x Container
@d An entry of a guild's audit log.
]=]

local Container = require('./Container')
local class = require('../class')

local AuditLogEntry, get = class('AuditLogEntry', Container)

Container._fields(get, {'guild_id', 'target_id', 'changes', 'user_id', 'action_type', 'options', 'reason'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p targetId string? The ID of the changed object.]=]
--[=[@p changes table[]? The changes, each with `key`, `old_value` and `new_value`.]=]
--[=[@p userId string? The ID of the user who made the change.]=]
--[=[@p actionType integer A value of `enums.auditLogActionType`.]=]
--[=[@p options table? Extra information for some action types.]=]
--[=[@p reason string? The reason given for the change.]=]

return AuditLogEntry
