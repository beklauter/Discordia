local Container = require('./Container')
local class = require('../class')

local Ban, get = class('Ban', Container)

Container.fields(get, {'guild_id', 'reason'})

function Ban:__init(data, client)
	Container.__init(self, data, client)
	self._user = client:_newUser(data.user)
end

function get:id()
	return self._user.id
end

function get:user()
	return self._user
end

function Ban:delete(reason)
	return self._client:_done(self._client._api:unbanUserFromGuild(self.guildId, self.id, reason))
end

return Ban
