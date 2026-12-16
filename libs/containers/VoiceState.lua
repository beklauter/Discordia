local Container = require('./Container')
local Member = require('./Member')
local class = require('../class')

local VoiceState, get = class('VoiceState', Container)

Container.fields(get, {'guild_id', 'channel_id', 'user_id', 'session_id', 'deaf', 'mute', 'self_deaf', 'self_mute', 'self_stream', 'self_video', 'suppress', 'request_to_speak_timestamp'})

function VoiceState:__init(data, client)
	Container.__init(self, data, client)
	if data.member then
		data.member.guild_id = data.guild_id
		self._member = Member(data.member, client)
	end
end

function get:id()
	return self._data.user_id
end

function get:member()
	if self._member then return self._member end
	local members = self._client._members[self.guildId]
	return members and members[self.id]
end

function VoiceState:getGuild()
	return self._client:getGuild(self.guildId)
end

function VoiceState:getChannel()
	return self.channelId and self._client:getChannel(self.channelId)
end

return VoiceState
