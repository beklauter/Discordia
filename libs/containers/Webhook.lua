--[=[
@c Webhook x Container
@d A webhook of a channel.
]=]

local Container = require('./Container')
local class = require('../class')

local Webhook, get = class('Webhook', Container)

Container._fields(get, {'type', 'guild_id', 'channel_id', 'name', 'avatar', 'token', 'application_id', 'url'})

--[=[@p type integer A value of `enums.webhookType`.]=]
--[=[@p guildId string? The ID of the guild.]=]
--[=[@p channelId string? The ID of the channel.]=]
--[=[@p name string? The default name.]=]
--[=[@p avatar string? The default avatar hash.]=]
--[=[@p token string? The token. Only known to the bot for webhooks it can manage.]=]
--[=[@p applicationId string? The ID of the application that created it.]=]
--[=[@p url string? The URL to execute it.]=]

function Webhook:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

--[=[@p user User? The user who created it.]=]
function get:user()
	return self._user
end

--[=[@p avatarURL string? A link to the avatar.]=]
function get:avatarURL()
	return Container._image('avatars/' .. self.id, self.avatar)
end

--[=[
@m execute
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r Message
@d Sends a message with the webhook. `payload` can also take `username` and `avatar_url`. Needs the webhook's token.
]=]
function Webhook:execute(payload, files)
	local client = self._client
	if not self.token then return nil, 'Webhook has no token' end
	return client:_message(client._api:executeWebhook(self.id, self.token, client:_payload(payload), files, {wait = true}))
end

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Webhook
@d Changes the webhook. `payload` takes `name`, `avatar` and `channel_id`.
]=]
function Webhook:edit(payload, reason)
	local client = self._client
	return client:_object(Webhook, nil, client._api:updateWebhook(self.id, payload, reason))
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the webhook.
]=]
function Webhook:delete(reason)
	return self._client:_done(self._client._api:deleteWebhook(self.id, reason))
end

return Webhook
