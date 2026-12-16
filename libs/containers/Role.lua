--[=[
@c Role x Container
@d A role in a guild. The @everyone role has the guild's ID.
]=]

local Container = require('./Container')
local Permissions = require('../utils/Permissions')
local class = require('../class')

local Role, get = class('Role', Container)

Container._fields(get, {'guild_id', 'name', 'color', 'hoist', 'icon', 'unicode_emoji', 'position', 'permissions', 'managed', 'mentionable', 'flags'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p name string The role's name.]=]
--[=[@p color integer The color as an RGB integer, 0 for none.]=]
--[=[@p hoist boolean Whether members are shown apart in the member list.]=]
--[=[@p icon string? The icon hash.]=]
--[=[@p unicodeEmoji string? The unicode emoji used as icon.]=]
--[=[@p position integer The sorting position.]=]
--[=[@p permissions string The permissions as a decimal string. `getPermissions` returns them as an object.]=]
--[=[@p managed boolean Whether an integration manages the role.]=]
--[=[@p mentionable boolean Whether everyone can mention the role.]=]
--[=[@p flags integer Role flags as a bit field.]=]

--[=[@p mention string A mention of the role, like `<@&id>`.]=]
function get:mention()
	return '<@&' .. self.id .. '>'
end

--[=[
@m getGuild
@t http
@r Guild
@d Returns the role's guild.
]=]
function Role:getGuild()
	return self._client:getGuild(self.guildId)
end

--[=[
@m getPermissions
@r Permissions
@d Returns the role's permissions.
]=]
function Role:getPermissions()
	return Permissions(self.permissions)
end

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Role
@d Changes the role. `payload` takes `name`, `permissions`, `color`, `hoist`, `icon`, `unicode_emoji` and `mentionable`.
]=]
function Role:edit(payload, reason)
	local client = self._client
	return client:_object(Role, self.guildId, client._api:updateGuildRole(self.guildId, self.id, payload, reason))
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the role.
]=]
function Role:delete(reason)
	return self._client:_done(self._client._api:deleteGuildRole(self.guildId, self.id, reason))
end

return Role
