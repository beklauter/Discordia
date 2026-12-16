--[=[
@c Integration x Container
@d An integration of a guild, like a bot, Twitch or YouTube.
]=]

local Container = require('./Container')
local class = require('../class')

local Integration, get = class('Integration', Container)

Container._fields(get, {'guild_id', 'name', 'type', 'enabled', 'syncing', 'role_id', 'enable_emoticons', 'expire_behavior', 'expire_grace_period', 'account', 'synced_at', 'subscriber_count', 'revoked', 'application', 'application_id', 'scopes'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p name string The integration's name.]=]
--[=[@p type string `twitch`, `youtube`, `discord` or `guild_subscription`.]=]
--[=[@p enabled boolean Whether it is on.]=]
--[=[@p syncing boolean? Whether it is syncing.]=]
--[=[@p roleId string? The ID of the role for subscribers.]=]
--[=[@p enableEmoticons boolean? Whether Twitch emoticons are synced.]=]
--[=[@p expireBehavior integer? A value of `enums.integrationExpireBehaviorType`.]=]
--[=[@p expireGracePeriod integer? Days before an expired subscriber is removed.]=]
--[=[@p account table The raw account, with `id` and `name`.]=]
--[=[@p syncedAt string? When it was last synced.]=]
--[=[@p subscriberCount integer? The number of subscribers.]=]
--[=[@p revoked boolean? Whether it was revoked.]=]
--[=[@p application table? The raw application of a bot integration.]=]
--[=[@p applicationId string? The ID of the application, in integration events.]=]
--[=[@p scopes string[]? The OAuth2 scopes the application was given.]=]

function Integration:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

--[=[@p user User? The user who added the integration.]=]
function get:user()
	return self._user
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Removes the integration, and kicks its bot.
]=]
function Integration:delete(reason)
	return self._client:_done(self._client._api:deleteGuildIntegration(self.guildId, self.id, reason))
end

return Integration
