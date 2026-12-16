--[=[
@c Emoji x Container
@d A custom emoji of a guild or of the bot's application.
]=]

local Container = require('./Container')
local class = require('../class')
local constants = require('../constants')

local Emoji, get = class('Emoji', Container)

Container._fields(get, {'guild_id', 'name', 'roles', 'require_colons', 'managed', 'animated', 'available'})

--[=[@p guildId string? The ID of the guild. `nil` for application emojis.]=]
--[=[@p name string The emoji's name.]=]
--[=[@p roles string[]? The IDs of the roles allowed to use it.]=]
--[=[@p requireColons boolean? Whether it needs colons around its name.]=]
--[=[@p managed boolean? Whether an integration manages it.]=]
--[=[@p animated boolean? Whether it is animated.]=]
--[=[@p available boolean? Whether it can be used, false when boosts ran out.]=]

function Emoji:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

--[=[@p user User? The user who uploaded it.]=]
function get:user()
	return self._user
end

--[=[@p mention string The emoji as used in a message, like `<:name:id>`.]=]
function get:mention()
	return string.format('<%s:%s:%s>', self.animated and 'a' or '', self.name, self.id)
end

--[=[@p url string A link to the image.]=]
function get:url()
	return string.format('%s/emojis/%s.%s', constants.CDN_URL, self.id, self.animated and 'gif' or 'png')
end

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Emoji
@d Changes the emoji. `payload` takes `name` and, for guild emojis, `roles`.
]=]
function Emoji:edit(payload, reason)
	local client, api = self._client, self._client._api
	if self.guildId then
		return client:_object(Emoji, self.guildId, api:updateGuildEmoji(self.guildId, self.id, payload, reason))
	end
	local id, err = client:_appId()
	if not id then return nil, err end
	return client:_object(Emoji, nil, api:updateApplicationEmoji(id, self.id, payload, reason))
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the emoji.
]=]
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
