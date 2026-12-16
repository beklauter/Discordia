local Container = require('./Container')
local Member = require('./Member')
local class = require('../class')

local Message, get = class('Message', Container)

Container.fields(get, {'channel_id', 'guild_id', 'content', 'timestamp', 'edited_timestamp', 'tts', 'mention_everyone', 'mentions', 'mention_roles', 'attachments', 'embeds', 'reactions', 'pinned', 'webhook_id', 'type', 'flags', 'components', 'message_reference', 'referenced_message', 'poll'})

function Message:__init(data, client)
	Container.__init(self, data, client)
	if data.author then
		self._author = client:_newUser(data.author)
		if data.member and data.guild_id then
			data.member.user, data.member.guild_id = data.author, data.guild_id
			self._member = Member(data.member, client)
		end
	end
end

function get:author()
	return self._author
end

function get:member()
	return self._member
end

function Message:getChannel()
	return self._client:getChannel(self.channelId)
end

function Message:getGuild()
	return self.guildId and self._client:getGuild(self.guildId)
end

function Message:reply(payload, files)
	if type(payload) == 'string' then
		payload = {content = payload}
	end
	payload.message_reference = {message_id = self.id}
	return self._client:_message(self._client._api:createMessage(self.channelId, payload, files))
end

function Message:edit(payload, files)
	if type(payload) == 'string' then
		payload = {content = payload}
	end
	return self._client:_message(self._client._api:updateMessage(self.channelId, self.id, payload, files))
end

function Message:delete(reason)
	return self._client:_done(self._client._api:deleteMessage(self.channelId, self.id, reason))
end

function Message:addReaction(emoji)
	return self._client:_done(self._client._api:addMyMessageReaction(self.channelId, self.id, emoji))
end

return Message
