--[=[
@c Sticker x Container
@d A sticker of a guild or of one of Discord's packs.
]=]

local Container = require('./Container')
local class = require('../class')
local constants = require('../constants')

local Sticker, get = class('Sticker', Container)

Container._fields(get, {'guild_id', 'pack_id', 'name', 'description', 'tags', 'type', 'format_type', 'available', 'sort_value'})

--[=[@p guildId string? The ID of the guild. `nil` for standard stickers.]=]
--[=[@p packId string? The ID of the pack of a standard sticker.]=]
--[=[@p name string The sticker's name.]=]
--[=[@p description string? The description.]=]
--[=[@p tags string The autocomplete tags, separated by commas.]=]
--[=[@p type integer A value of `enums.stickerType`.]=]
--[=[@p formatType integer A value of `enums.stickerFormatType`.]=]
--[=[@p available boolean? Whether it can be used, false when boosts ran out.]=]
--[=[@p sortValue integer? The position in its pack.]=]

local EXTENSIONS = {[3] = 'json', [4] = 'gif'}

function Sticker:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

--[=[@p user User? The user who uploaded it.]=]
function get:user()
	return self._user
end

--[=[@p url string A link to the image.]=]
function get:url()
	return string.format('%s/stickers/%s.%s', constants.CDN_URL, self.id, EXTENSIONS[self.formatType] or 'png')
end

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Sticker
@d Changes the sticker. `payload` takes `name`, `description` and `tags`.
]=]
function Sticker:edit(payload, reason)
	local client = self._client
	return client:_object(Sticker, self.guildId, client._api:updateGuildSticker(self.guildId, self.id, payload, reason))
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the sticker.
]=]
function Sticker:delete(reason)
	return self._client:_done(self._client._api:deleteGuildSticker(self.guildId, self.id, reason))
end

return Sticker
