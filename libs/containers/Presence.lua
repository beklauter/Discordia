local Container = require('./Container')
local class = require('../class')

local Presence, get = class('Presence', Container)

Container.fields(get, {'guild_id', 'status', 'activities', 'client_status'})

function get:id()
	return self._data.user.id
end

function Presence:getMember()
	return self._client:getMember(self.guildId, self.id)
end

return Presence
