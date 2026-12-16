local Container = require('./Container')
local class = require('../class')

local Role, get = class('Role', Container)

Container.fields(get, {'guild_id', 'name', 'color', 'hoist', 'icon', 'unicode_emoji', 'position', 'permissions', 'managed', 'mentionable', 'flags'})

function get:mention()
	return '<@&' .. self.id .. '>'
end

function Role:getGuild()
	return self._client:getGuild(self.guildId)
end

return Role
