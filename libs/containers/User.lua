--[=[
@c User x Container
@d A Discord user.
]=]

local Container = require('./Container')
local class = require('../class')
local constants = require('../constants')
local helpers = require('../helpers')

local User, get = class('User', Container)

Container._fields(get, {'username', 'global_name', 'discriminator', 'avatar', 'banner', 'accent_color', 'bot', 'system'})

--[=[@p username string The unique username.]=]
--[=[@p globalName string? The display name, if the user set one.]=]
--[=[@p discriminator string `0` for users with a unique username, else the old four-digit tag.]=]
--[=[@p avatar string? The avatar hash. Use `avatarURL` for a link.]=]
--[=[@p banner string? The banner hash.]=]
--[=[@p accentColor integer? The banner color as an RGB integer.]=]
--[=[@p bot boolean? Whether the user is a bot.]=]
--[=[@p system boolean? Whether the user is Discord's official system user.]=]

--[=[@p name string The display name, or the username when there is none.]=]
function get:name()
	return self.globalName or self.username
end

--[=[@p avatarURL string A link to the avatar, or to the default avatar.]=]
function get:avatarURL()
	local url = Container._image('avatars/' .. self.id, self.avatar)
	if url then return url end
	local index
	if self.discriminator and self.discriminator ~= '0' then
		index = tonumber(self.discriminator) % 5
	else
		index = helpers.shardIndex(self.id, 6)
	end
	return string.format('%s/embed/avatars/%i.png', constants.CDN_URL, index)
end

--[=[
@m send
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r Message
@d Sends a direct message to the user.
]=]
function User:send(payload, files)
	local client = self._client
	local id, err = client:_dmChannel(self.id)
	if not id then return nil, err end
	return client:_message(client._api:createMessage(id, client:_payload(payload), files))
end

--[=[@p mention string A mention of the user, like `<@id>`.]=]
function get:mention()
	return '<@' .. self.id .. '>'
end

return User
