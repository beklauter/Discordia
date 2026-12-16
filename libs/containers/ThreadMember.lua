--[=[
@c ThreadMember x Container
@d A member of a thread. Its ID is the ID of the user.
]=]

local Container = require('./Container')
local Member = require('./Member')
local class = require('../class')

local ThreadMember, get = class('ThreadMember', Container)

Container._fields(get, {'guild_id', 'join_timestamp', 'flags'})

--[=[@p guildId string? The ID of the guild.]=]
--[=[@p joinTimestamp string When the user joined the thread, as an ISO 8601 timestamp.]=]
--[=[@p flags integer Notification settings as a bit field.]=]

function ThreadMember:__init(data, client)
	Container.__init(self, data, client)
	if data.member then
		data.member.guild_id = data.guild_id
		self._member = Member(data.member, client)
	end
end

--[=[@p id string The ID of the user.]=]
function get:id()
	return self._data.user_id
end

--[=[@p threadId string The ID of the thread.]=]
function get:threadId()
	return self._data.id
end

--[=[@p member Member? The user as a guild member, when Discord sends it.]=]
function get:member()
	return self._member
end

return ThreadMember
