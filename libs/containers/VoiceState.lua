--[=[
@c VoiceState x Container
@d A user's connection to a voice channel. Its ID is the ID of the user.
]=]

local Container = require('./Container')
local Member = require('./Member')
local class = require('../class')

local VoiceState, get = class('VoiceState', Container)

Container._fields(get, {'guild_id', 'channel_id', 'user_id', 'session_id', 'deaf', 'mute', 'self_deaf', 'self_mute', 'self_stream', 'self_video', 'suppress', 'request_to_speak_timestamp'})

--[=[@p guildId string? The ID of the guild.]=]
--[=[@p channelId string? The ID of the voice channel. `nil` once the user left.]=]
--[=[@p userId string The ID of the user.]=]
--[=[@p sessionId string The voice session ID.]=]
--[=[@p deaf boolean Whether the guild deafened the user.]=]
--[=[@p mute boolean Whether the guild muted the user.]=]
--[=[@p selfDeaf boolean Whether the user deafened themselves.]=]
--[=[@p selfMute boolean Whether the user muted themselves.]=]
--[=[@p selfStream boolean? Whether the user is streaming with Go Live.]=]
--[=[@p selfVideo boolean Whether the user's camera is on.]=]
--[=[@p suppress boolean Whether the user cannot speak in a stage channel.]=]
--[=[@p requestToSpeakTimestamp string? When the user asked to speak in a stage channel.]=]

function VoiceState:__init(data, client)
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

--[=[@p member Member? The user as a guild member.]=]
function get:member()
	if self._member then return self._member end
	local members = self._client._members[self.guildId]
	return members and members[self.id]
end

--[=[
@m getGuild
@t http
@r Guild
@d Returns the guild.
]=]
function VoiceState:getGuild()
	return self._client:getGuild(self.guildId)
end

--[=[
@m getChannel
@t http
@r Channel?
@d Returns the voice channel. `nil` once the user left.
]=]
function VoiceState:getChannel()
	return self.channelId and self._client:getChannel(self.channelId)
end

return VoiceState
