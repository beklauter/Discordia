local Container = require('./Container')
local class = require('../class')
local constants = require('../constants')

local Emoji, get = class('Emoji', Container)

Container.fields(get, {'guild_id', 'name', 'roles', 'require_colons', 'managed', 'animated', 'available'})

function Emoji:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

function get:user()
	return self._user
end

function get:mention()
	return string.format('<%s:%s:%s>', self.animated and 'a' or '', self.name, self.id)
end

function get:url()
	return string.format('%s/emojis/%s.%s', constants.CDN_URL, self.id, self.animated and 'gif' or 'png')
end

function Emoji:edit(payload, reason)
	local client, api = self._client, self._client._api
	if self.guildId then
		return client:_object(Emoji, api:updateGuildEmoji(self.guildId, self.id, payload, reason), {guild_id = self.guildId})
	end
	local id, err = client:_appId()
	if not id then return nil, err end
	return client:_object(Emoji, api:updateApplicationEmoji(id, self.id, payload, reason))
end

function Emoji:delete(reason)
	local client, api = self._client, self._client._api
	if self.guildId then
		return client:_done(api:deleteGuildEmoji(self.guildId, self.id, reason))
	end
	local id, err = client:_appId()
	if not id then return nil, err end
	return client:_done(api:deleteApplicationEmoji(id, self.id, reason))
end

return Emoji
