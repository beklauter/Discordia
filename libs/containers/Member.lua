--[=[
@c Member x Container
@d A user in a guild. The ID is the user's ID.
]=]

local json = require('json')
local Container = require('./Container')
local Date = require('../utils/Date')
local Permissions = require('../utils/Permissions')
local class = require('../class')

local THREADS = {[10] = true, [11] = true, [12] = true}

local Member, get = class('Member', Container)

Container._fields(get, {'guild_id', 'nick', 'avatar', 'roles', 'joined_at', 'premium_since', 'deaf', 'mute', 'pending', 'communication_disabled_until', 'flags'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p nick string? The nickname.]=]
--[=[@p avatar string? The guild avatar hash.]=]
--[=[@p roles string[] The IDs of the member's roles, without the @everyone role.]=]
--[=[@p joinedAt string? When the member joined, as an ISO 8601 timestamp.]=]
--[=[@p premiumSince string? When the member started boosting.]=]
--[=[@p deaf boolean? Whether the member is deafened in voice channels.]=]
--[=[@p mute boolean? Whether the member is muted in voice channels.]=]
--[=[@p pending boolean? Whether the member has not passed membership screening yet.]=]
--[=[@p communicationDisabledUntil string? When the timeout ends, as an ISO 8601 timestamp.]=]
--[=[@p flags integer? Member flags as a bit field.]=]

function Member:__init(data, client)
	Container.__init(self, data, client)
	self._user = client:_newUser(data.user)
end

--[=[@p id string The user's ID.]=]
function get:id()
	return self._user.id
end

--[=[@p user User The user.]=]
function get:user()
	return self._user
end

--[=[@p name string The nickname, or the user's display name.]=]
function get:name()
	return self.nick or self._user.name
end

--[=[@p mention string A mention of the member.]=]
function get:mention()
	return self._user.mention
end

--[=[@p avatarURL string A link to the guild avatar, or to the user's avatar.]=]
function get:avatarURL()
	return Container._image(string.format('guilds/%s/users/%s/avatars', self.guildId, self.id), self.avatar) or self._user.avatarURL
end

--[=[
@m send
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r Message
@d Sends a direct message to the member.
]=]
function Member:send(payload, files)
	return self._user:send(payload, files)
end

--[=[
@m hasRole
@p id string
@r boolean
@d Returns whether the member has the role.
]=]
function Member:hasRole(id)
	for _, v in ipairs(self._data.roles or {}) do
		if v == id then
			return true
		end
	end
	return false
end

--[=[
@m getVoiceState
@t mem
@r VoiceState?
@d Returns the member's voice state if they are in a voice channel.
]=]
function Member:getVoiceState()
	local states = self._client._voiceStates[self.guildId]
	return states and states[self.id]
end

--[=[
@m getPresence
@t mem
@r Presence?
@d Returns the member's cached presence if they are not offline.
]=]
function Member:getPresence()
	local presences = self._client._presences[self.guildId]
	return presences and presences[self.id]
end

--[=[
@m getGuild
@t http
@r Guild
@d Returns the member's guild.
]=]
function Member:getGuild()
	return self._client:getGuild(self.guildId)
end

--[=[
@m addRole
@t http
@p id string
@op reason string Reason shown in the audit log.
@r boolean
@d Gives the member a role.
]=]
function Member:addRole(id, reason)
	return self._client:_done(self._client._api:addGuildMemberRole(self.guildId, self.id, id, reason))
end

--[=[
@m removeRole
@t http
@p id string
@op reason string Reason shown in the audit log.
@r boolean
@d Takes a role from the member.
]=]
function Member:removeRole(id, reason)
	return self._client:_done(self._client._api:deleteGuildMemberRole(self.guildId, self.id, id, reason))
end

--[=[
@m kick
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Removes the member from the guild.
]=]
function Member:kick(reason)
	return self._client:_done(self._client._api:deleteGuildMember(self.guildId, self.id, reason))
end

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Member
@d Changes the member. `payload` takes `nick`, `roles`, `mute`, `deaf`, `channel_id`, `communication_disabled_until` and `flags`.
]=]
function Member:edit(payload, reason)
	local client = self._client
	return client:_object(Member, self.guildId, client._api:updateGuildMember(self.guildId, self.id, payload, reason))
end

--[=[
@m setNickname
@t http
@op nick string
@op reason string Reason shown in the audit log.
@r Member
@d Sets the nickname. Call it without a nickname to remove it.
]=]
function Member:setNickname(nick, reason)
	return self:edit({nick = nick or json.null}, reason)
end

--[=[
@m setVoiceChannel
@t http
@op channelId string
@op reason string Reason shown in the audit log.
@r Member
@d Moves the member to another voice channel. Call it without a channel to disconnect them.
]=]
function Member:setVoiceChannel(channelId, reason)
	return self:edit({channel_id = channelId or json.null}, reason)
end

--[=[
@m setMute
@t http
@p mute boolean
@op reason string Reason shown in the audit log.
@r Member
@d Mutes or unmutes the member in voice channels.
]=]
function Member:setMute(mute, reason)
	return self:edit({mute = mute}, reason)
end

--[=[
@m setDeaf
@t http
@p deaf boolean
@op reason string Reason shown in the audit log.
@r Member
@d Deafens or undeafens the member in voice channels.
]=]
function Member:setDeaf(deaf, reason)
	return self:edit({deaf = deaf}, reason)
end

--[=[
@m timeout
@t http
@p seconds integer
@op reason string Reason shown in the audit log.
@r Member
@d Times the member out for some seconds, up to 28 days.
]=]
function Member:timeout(seconds, reason)
	return self:edit({communication_disabled_until = os.date('!%Y-%m-%dT%H:%M:%SZ', os.time() + seconds)}, reason)
end

--[=[
@m removeTimeout
@t http
@op reason string Reason shown in the audit log.
@r Member
@d Ends the member's timeout.
]=]
function Member:removeTimeout(reason)
	return self:edit({communication_disabled_until = json.null}, reason)
end

--[=[
@m isTimedOut
@r boolean
@d Returns whether the member is timed out right now.
]=]
function Member:isTimedOut()
	local untilTime = self.communicationDisabledUntil
	return untilTime ~= nil and Date.fromISO(untilTime):toSeconds() > os.time()
end

local function overwrite(perms, allow, deny)
	return Permissions(perms:difference(Permissions(deny)):union(Permissions(allow)))
end

--[=[
@m getPermissions
@op channel Channel
@r Permissions?
@r string? err
@d Calculates the member's permissions from the cached guild and roles, in a channel when one is given. Owners and administrators have all permissions; a timed out member only keeps `viewChannel` and `readMessageHistory`.
]=]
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

--[=[
@m hasPermission
@p channel Channel?
@p ... string|integer
@r boolean?
@r string? err
@d Returns whether the member has every given permission, by name or value, like `member:hasPermission(channel, 'sendMessages')`.
]=]
function Member:hasPermission(channel, ...)
	local perms, err = self:getPermissions(channel)
	if not perms then
		return nil, err
	end
	return perms:has(...)
end

--[=[
@m ban
@t http
@op reason string Reason shown in the audit log.
@op deleteMessageSeconds integer Delete the member's messages of the last seconds, up to 604800.
@r boolean
@d Bans the member.
]=]
function Member:ban(reason, deleteMessageSeconds)
	local body = {delete_message_seconds = deleteMessageSeconds}
	return self._client:_done(self._client._api:banUserFromGuild(self.guildId, self.id, body, reason))
end

return Member
