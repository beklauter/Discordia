local Container = require('./Container')
local class = require('../class')

local Integration, get = class('Integration', Container)

Container.fields(get, {'guild_id', 'name', 'type', 'enabled', 'syncing', 'role_id', 'enable_emoticons', 'expire_behavior', 'expire_grace_period', 'account', 'synced_at', 'subscriber_count', 'revoked', 'application', 'application_id', 'scopes'})

function Integration:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

function get:user()
	return self._user
end

function Integration:delete(reason)
	return self._client:_done(self._client._api:deleteGuildIntegration(self.guildId, self.id, reason))
end

return Integration
