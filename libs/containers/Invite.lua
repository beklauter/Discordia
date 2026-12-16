local Container = require('./Container')
local class = require('../class')

local Invite, get = class('Invite', Container)

Container.fields(get, {'code', 'type', 'guild_id', 'channel_id', 'target_type', 'max_age', 'max_uses', 'temporary', 'uses', 'created_at', 'expires_at', 'approximate_member_count', 'approximate_presence_count'})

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

function get:id()
	return self._data.code
end

function get:url()
	return 'https://discord.gg/' .. self.code
end

function get:inviter()
	return self._inviter
end

function get:targetUser()
	return self._targetUser
end

function Invite:delete(reason)
	return self._client:_done(self._client._api:inviteRevoke(self.code, reason))
end

return Invite
