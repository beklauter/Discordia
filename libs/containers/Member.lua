local json = require('json')
local Container = require('./Container')
local Date = require('../utils/Date')
local Permissions = require('../utils/Permissions')
local class = require('../class')

local THREADS = {[10] = true, [11] = true, [12] = true}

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

function Member:edit(payload, reason)
	local client = self._client
	return client:_object(Member, self.guildId, client._api:updateGuildMember(self.guildId, self.id, payload, reason))
end

function Member:setNickname(nick, reason)
	return self:edit({nick = nick or json.null}, reason)
end

function Member:setVoiceChannel(channelId, reason)
	return self:edit({channel_id = channelId or json.null}, reason)
end

function Member:setMute(mute, reason)
	return self:edit({mute = mute}, reason)
end

function Member:setDeaf(deaf, reason)
	return self:edit({deaf = deaf}, reason)
end

function Member:timeout(seconds, reason)
	return self:edit({communication_disabled_until = os.date('!%Y-%m-%dT%H:%M:%SZ', os.time() + seconds)}, reason)
end

function Member:removeTimeout(reason)
	return self:edit({communication_disabled_until = json.null}, reason)
end

function Member:isTimedOut()
	local untilTime = self.communicationDisabledUntil
	return untilTime ~= nil and Date.fromISO(untilTime):toSeconds() > os.time()
end

local function overwrite(perms, allow, deny)
	return Permissions(perms:difference(Permissions(deny)):union(Permissions(allow)))
end

function Member:getPermissions(channel)
	local client = self._client
	local guild = client._guilds[self.guildId]
	if not guild then
		return nil, 'Guild is not cached'
	end
	if guild.ownerId == self.id then
		return Permissions.all()
	end
	local roles = client._roles[self.guildId] or {}
	local everyone = roles[self.guildId]
	local perms = Permissions(everyone and everyone.permissions)
	for _, id in ipairs(self._data.roles or {}) do
		if roles[id] then
			perms = Permissions(perms:union(Permissions(roles[id].permissions)))
		end
	end
	if perms:has('administrator') then
		return Permissions.all()
	end
	if channel then
		if THREADS[channel.type] then
			channel = client:getChannel(channel.parentId) or channel
		end
		local overwrites = channel.permissionOverwrites or {}
		local allow, deny = Permissions(), Permissions()
		for _, o in ipairs(overwrites) do
			if o.id == self.guildId then
				perms = overwrite(perms, o.allow, o.deny)
			elseif o.type == 0 and self:hasRole(o.id) then
				allow, deny = allow:union(Permissions(o.allow)), deny:union(Permissions(o.deny))
			end
		end
		perms = overwrite(perms, allow, deny)
		for _, o in ipairs(overwrites) do
			if o.type == 1 and o.id == self.id then
				perms = overwrite(perms, o.allow, o.deny)
			end
		end
	end
	if self:isTimedOut() then
		local limited = Permissions()
		limited:enable('viewChannel', 'readMessageHistory')
		perms = Permissions(perms:intersection(limited))
	end
	return perms
end

function Member:hasPermission(channel, ...)
	local perms, err = self:getPermissions(channel)
	if not perms then
		return nil, err
	end
	return perms:has(...)
end

function Member:ban(reason, deleteMessageSeconds)
	local body = {delete_message_seconds = deleteMessageSeconds}
	return self._client:_done(self._client._api:banUserFromGuild(self.guildId, self.id, body, reason))
end

return Member
