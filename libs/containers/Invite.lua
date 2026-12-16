--[=[
@c Invite x Container
@d An invite to a guild or group DM. Its ID is its code.
]=]

local Container = require('./Container')
local class = require('../class')

local Invite, get = class('Invite', Container)

Container._fields(get, {'code', 'type', 'guild_id', 'channel_id', 'target_type', 'max_age', 'max_uses', 'temporary', 'uses', 'created_at', 'expires_at', 'approximate_member_count', 'approximate_presence_count'})

--[=[@p code string The invite code.]=]
--[=[@p type integer A value of `enums.inviteType`.]=]
--[=[@p guildId string? The ID of the guild.]=]
--[=[@p channelId string? The ID of the channel.]=]
--[=[@p targetType integer? A value of `enums.inviteTargetType`, for stream and activity invites.]=]
--[=[@p maxAge integer? Seconds until the invite expires, 0 for never.]=]
--[=[@p maxUses integer? The maximum number of uses, 0 for unlimited.]=]
--[=[@p temporary boolean? Whether members are kicked when they go offline without a role.]=]
--[=[@p uses integer? How often the invite was used.]=]
--[=[@p createdAt string? When the invite was created, as an ISO 8601 timestamp.]=]
--[=[@p expiresAt string? When the invite expires.]=]
--[=[@p approximateMemberCount integer? The approximate member count, with `with_counts`.]=]
--[=[@p approximatePresenceCount integer? The approximate online count, with `with_counts`.]=]

function Invite:__init(data, client)
	Container.__init(self, data, client)
	data.guild_id = data.guild_id or data.guild and data.guild.id
	data.channel_id = data.channel_id or data.channel and data.channel.id
	if data.inviter then
		self._inviter = client:_newUser(data.inviter)
	end
	if data.target_user then
		self._targetUser = client:_newUser(data.target_user)
	end
end

--[=[@p id string The invite code.]=]
function get:id()
	return self._data.code
end

--[=[@p url string The invite link.]=]
function get:url()
	return 'https://discord.gg/' .. self.code
end

--[=[@p inviter User? The user who created the invite.]=]
function get:inviter()
	return self._inviter
end

--[=[@p targetUser User? The user whose stream the invite is for.]=]
function get:targetUser()
	return self._targetUser
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the invite.
]=]
function Invite:delete(reason)
	return self._client:_done(self._client._api:inviteRevoke(self.code, reason))
end

return Invite
