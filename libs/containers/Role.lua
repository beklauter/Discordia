local Container = require('./Container')
local Permissions = require('../utils/Permissions')
local class = require('../class')

local Role, get = class('Role', Container)

Container.fields(get, {'guild_id', 'name', 'color', 'hoist', 'icon', 'unicode_emoji', 'position', 'permissions', 'managed', 'mentionable', 'flags'})

function get:mention()
	return '<@&' .. self.id .. '>'
end

function Role:getGuild()
	return self._client:getGuild(self.guildId)
end

function Role:getPermissions()
	return Permissions(self.permissions)
end

function Role:edit(payload, reason)
	local client = self._client
	return client:_object(Role, self.guildId, client._api:updateGuildRole(self.guildId, self.id, payload, reason))
end

function Role:delete(reason)
	return self._client:_done(self._client._api:deleteGuildRole(self.guildId, self.id, reason))
end

return Role
