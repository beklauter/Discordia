local Container = require('./Container')
local Member = require('./Member')
local class = require('../class')

local ThreadMember, get = class('ThreadMember', Container)

Container.fields(get, {'guild_id', 'join_timestamp', 'flags'})

function ThreadMember:__init(data, client)
	Container.__init(self, data, client)
	if data.member then
		data.member.guild_id = data.guild_id
		self._member = Member(data.member, client)
	end
end

function get:id()
	return self._data.user_id
end

function get:threadId()
	return self._data.id
end

function get:member()
	return self._member
end

return ThreadMember
