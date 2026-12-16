local Container = require('./Container')
local class = require('../class')

local Member, get = class('Member', Container)

Container.fields(get, {'guild_id', 'nick', 'avatar', 'roles', 'joined_at', 'premium_since', 'deaf', 'mute', 'pending', 'communication_disabled_until', 'flags'})

function Member:__init(data, client)
	Container.__init(self, data, client)
	self._user = client:_newUser(data.user)
end

function get:id()
	return self._user.id
end

function get:user()
	return self._user
end

function get:name()
	return self.nick or self._user.name
end

function get:mention()
	return self._user.mention
end

function get:avatarURL()
	return Container.image(string.format('guilds/%s/users/%s/avatars', self.guildId, self.id), self.avatar) or self._user.avatarURL
end

function Member:send(payload, files)
	return self._user:send(payload, files)
end

function Member:hasRole(id)
	for _, v in ipairs(self._data.roles or {}) do
		if v == id then
			return true
		end
	end
	return false
end

function Member:getVoiceState()
	local states = self._client._voiceStates[self.guildId]
	return states and states[self.id]
end

function Member:getPresence()
	local presences = self._client._presences[self.guildId]
	return presences and presences[self.id]
end

function Member:getGuild()
	return self._client:getGuild(self.guildId)
end

function Member:addRole(id, reason)
	return self._client:_done(self._client._api:addGuildMemberRole(self.guildId, self.id, id, reason))
end

function Member:removeRole(id, reason)
	return self._client:_done(self._client._api:deleteGuildMemberRole(self.guildId, self.id, id, reason))
end

function Member:kick(reason)
	return self._client:_done(self._client._api:deleteGuildMember(self.guildId, self.id, reason))
end

function Member:ban(reason, deleteMessageSeconds)
	local body = {delete_message_seconds = deleteMessageSeconds}
	return self._client:_done(self._client._api:banUserFromGuild(self.guildId, self.id, body, reason))
end

return Member
