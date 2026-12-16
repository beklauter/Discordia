--[=[
@c Ban x Container
@d A ban in a guild. Its ID is the ID of the banned user.
]=]

local Container = require('./Container')
local class = require('../class')

local Ban, get = class('Ban', Container)

Container._fields(get, {'guild_id', 'reason'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p reason string? The reason of the ban.]=]

function Ban:__init(data, client)
	Container.__init(self, data, client)
	self._user = client:_newUser(data.user)
end

--[=[@p id string The ID of the banned user.]=]
function get:id()
	return self._user.id
end

--[=[@p user User The banned user.]=]
function get:user()
	return self._user
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Removes the ban.
]=]
function Ban:delete(reason)
	return self._client:_done(self._client._api:unbanUserFromGuild(self.guildId, self.id, reason))
end

return Ban
