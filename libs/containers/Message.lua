local Container = require('./Container')
local Member = require('./Member')
local User = require('./User')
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
	payload = self._client:_payload(payload)
	payload.message_reference = {message_id = self.id}
	return self._client:_message(self._client._api:createMessage(self.channelId, payload, files))
end

function Message:edit(payload, files)
	return self._client:_message(self._client._api:updateMessage(self.channelId, self.id, self._client:_payload(payload), files))
end

function Message:delete(reason)
	return self._client:_done(self._client._api:deleteMessage(self.channelId, self.id, reason))
end

function Message:pin(reason)
	return self._client:_done(self._client._api:createPin(self.channelId, self.id, reason))
end

function Message:unpin(reason)
	return self._client:_done(self._client._api:deletePin(self.channelId, self.id, reason))
end

function Message:crosspost()
	return self._client:_message(self._client._api:crosspostMessage(self.channelId, self.id))
end

function Message:createThread(payload, reason)
	local client = self._client
	return client:_object(require('./Channel'), self.guildId, client._api:createThreadFromMessage(self.channelId, self.id, payload, reason))
end

function Message:endPoll()
	return self._client:_message(self._client._api:pollExpire(self.channelId, self.id))
end

function Message:getPollVoters(answerId, query)
	local client = self._client
	local data, err = client._api:getAnswerVoters(self.channelId, self.id, answerId, query)
	return client:_list(User, nil, data and data.users, err)
end

function Message:getReactionUsers(emoji, query)
	local client = self._client
	return client:_list(User, nil, client._api:listMessageReactionsByEmoji(self.channelId, self.id, emoji, query))
end

function Message:addReaction(emoji)
	return self._client:_done(self._client._api:addMyMessageReaction(self.channelId, self.id, emoji))
end

function Message:removeReaction(emoji, userId)
	local api = self._client._api
	if userId then
		return self._client:_done(api:deleteUserMessageReaction(self.channelId, self.id, emoji, userId))
	end
	return self._client:_done(api:deleteMyMessageReaction(self.channelId, self.id, emoji))
end

function Message:clearReactions(emoji)
	local api = self._client._api
	if emoji then
		return self._client:_done(api:deleteAllMessageReactionsByEmoji(self.channelId, self.id, emoji))
	end
	return self._client:_done(api:deleteAllMessageReactions(self.channelId, self.id))
end

return Message
