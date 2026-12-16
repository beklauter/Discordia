local Container = require('./Container')
local class = require('../class')

local Webhook, get = class('Webhook', Container)

Container.fields(get, {'type', 'guild_id', 'channel_id', 'name', 'avatar', 'token', 'application_id', 'url'})

function Webhook:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

function get:user()
	return self._user
end

function get:avatarURL()
	return Container.image('avatars/' .. self.id, self.avatar)
end

function Webhook:execute(payload, files)
	local client = self._client
	if not self.token then return nil, 'Webhook has no token' end
	return client:_message(client._api:executeWebhook(self.id, self.token, client:_payload(payload), files, {wait = true}))
end

function Webhook:edit(payload, reason)
	local client = self._client
	return client:_object(Webhook, nil, client._api:updateWebhook(self.id, payload, reason))
end

function Webhook:delete(reason)
	return self._client:_done(self._client._api:deleteWebhook(self.id, reason))
end

return Webhook
