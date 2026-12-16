--[=[
@c Presence x Container
@d The status and activities of a guild member. Its ID is the ID of the user. Needs the `guildPresences` intent.
]=]

local Container = require('./Container')
local class = require('../class')

local Presence, get = class('Presence', Container)

Container._fields(get, {'guild_id', 'status', 'activities', 'client_status'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p status string `online`, `idle`, `dnd` or `offline`.]=]
--[=[@p activities table[] The raw activities, with `name`, `type` and `state`.]=]
--[=[@p clientStatus table The status per platform: `desktop`, `mobile` and `web`.]=]

--[=[@p id string The ID of the user.]=]
function get:id()
	return self._data.user.id
end

--[=[
@m getMember
@t http
@r Member
@d Returns the member.
]=]
function Presence:getMember()
	return self._client:getMember(self.guildId, self.id)
end

return Presence
