local Container = require('./Container')
local class = require('../class')
local constants = require('../constants')

local Sticker, get = class('Sticker', Container)

Container.fields(get, {'guild_id', 'pack_id', 'name', 'description', 'tags', 'type', 'format_type', 'available', 'sort_value'})

local EXTENSIONS = {[3] = 'json', [4] = 'gif'}

function Sticker:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

function get:user()
	return self._user
end

function get:url()
	return string.format('%s/stickers/%s.%s', constants.CDN_URL, self.id, EXTENSIONS[self.formatType] or 'png')
end

function Sticker:edit(payload, reason)
	local client = self._client
	return client:_object(Sticker, self.guildId, client._api:updateGuildSticker(self.guildId, self.id, payload, reason))
end

function Sticker:delete(reason)
	return self._client:_done(self._client._api:deleteGuildSticker(self.guildId, self.id, reason))
end

return Sticker
