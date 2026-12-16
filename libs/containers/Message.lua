--[=[
@c Message x Container
@d A message in a channel.
]=]

local Container = require('./Container')
local Member = require('./Member')
local User = require('./User')
local class = require('../class')

local Message, get = class('Message', Container)

Container._fields(get, {'channel_id', 'guild_id', 'content', 'timestamp', 'edited_timestamp', 'tts', 'mention_everyone', 'mentions', 'mention_roles', 'attachments', 'embeds', 'reactions', 'pinned', 'webhook_id', 'type', 'flags', 'components', 'message_reference', 'referenced_message', 'poll'})

--[=[@p channelId string The ID of the channel.]=]
--[=[@p guildId string? The ID of the guild. `nil` in DMs and in messages requested over REST.]=]
--[=[@p content string The text. Empty without the `messageContent` intent, except in DMs and when the bot is mentioned.]=]
--[=[@p timestamp string When the message was sent, as an ISO 8601 timestamp.]=]
--[=[@p editedTimestamp string? When the message was last edited.]=]
--[=[@p tts boolean Whether it is a text-to-speech message.]=]
--[=[@p mentionEveryone boolean Whether it mentions @everyone or @here.]=]
--[=[@p mentions table[] The raw users mentioned.]=]
--[=[@p mentionRoles string[] The IDs of the roles mentioned.]=]
--[=[@p attachments table[] The raw attachments, with `url`, `filename` and `size`.]=]
--[=[@p embeds table[] The raw embeds.]=]
--[=[@p reactions table[]? The raw reaction counts.]=]
--[=[@p pinned boolean Whether the message is pinned.]=]
--[=[@p webhookId string? The ID of the webhook that sent it.]=]
--[=[@p type integer A value of `enums.messageType`.]=]
--[=[@p flags integer? Message flags as a bit field, see `enums.messageFlag`.]=]
--[=[@p components table[]? The raw components.]=]
--[=[@p messageReference table? The raw reference of a reply, crosspost or forward.]=]
--[=[@p referencedMessage table? The raw message this one replies to.]=]
--[=[@p poll table? The raw poll.]=]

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

--[=[@p author User The author. For webhook messages, a user made from the webhook's name and avatar.]=]
function get:author()
	return self._author
end

--[=[@p member Member? The author as a guild member. Only set for messages from the gateway.]=]
function get:member()
	return self._member
end

--[=[
@m getChannel
@t http
@r Channel
@d Returns the message's channel.
]=]
function Message:getChannel()
	return self._client:getChannel(self.channelId)
end

--[=[
@m getGuild
@t http
@r Guild?
@d Returns the message's guild. `nil` in DMs.
]=]
function Message:getGuild()
	return self.guildId and self._client:getGuild(self.guildId)
end

--[=[
@m reply
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r Message
@d Sends a message that replies to this one.
]=]
function Message:reply(payload, files)
	payload = self._client:_payload(payload)
	payload.message_reference = {message_id = self.id}
	return self._client:_message(self._client._api:createMessage(self.channelId, payload, files))
end

--[=[
@m edit
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r Message
@d Changes the message. Only works for the bot's own messages, except for `flags`.
]=]
function Message:edit(payload, files)
	return self._client:_message(self._client._api:updateMessage(self.channelId, self.id, self._client:_payload(payload), files))
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the message.
]=]
function Message:delete(reason)
	return self._client:_done(self._client._api:deleteMessage(self.channelId, self.id, reason))
end

--[=[
@m pin
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Pins the message.
]=]
function Message:pin(reason)
	return self._client:_done(self._client._api:createPin(self.channelId, self.id, reason))
end

--[=[
@m unpin
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Unpins the message.
]=]
function Message:unpin(reason)
	return self._client:_done(self._client._api:deletePin(self.channelId, self.id, reason))
end

--[=[
@m crosspost
@t http
@r Message
@d Publishes a message in an announcement channel to the following channels.
]=]
function Message:crosspost()
	return self._client:_message(self._client._api:crosspostMessage(self.channelId, self.id))
end

--[=[
@m createThread
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Channel
@d Starts a thread from this message. `payload` takes `name` and `auto_archive_duration`.
]=]
function Message:createThread(payload, reason)
	local client = self._client
	return client:_object(require('./Channel'), self.guildId, client._api:createThreadFromMessage(self.channelId, self.id, payload, reason))
end

--[=[
@m endPoll
@t http
@r Message
@d Ends the message's poll now.
]=]
function Message:endPoll()
	return self._client:_message(self._client._api:pollExpire(self.channelId, self.id))
end

--[=[
@m getPollVoters
@t http
@p answerId integer
@op query table Discord's paging fields `limit` and `after`.
@r Iterable<User>
@d Requests the users who voted for an answer of the poll.
]=]
function Message:getPollVoters(answerId, query)
	local client = self._client
	local data, err = client._api:getAnswerVoters(self.channelId, self.id, answerId, query)
	return client:_list(User, nil, data and data.users, err)
end

--[=[
@m getReactionUsers
@t http
@p emoji string A unicode emoji, or `name:id` for a custom emoji.
@op query table Discord's fields `type`, `limit` and `after`.
@r Iterable<User>
@d Requests the users who reacted with an emoji.
]=]
function Message:getReactionUsers(emoji, query)
	local client = self._client
	return client:_list(User, nil, client._api:listMessageReactionsByEmoji(self.channelId, self.id, emoji, query))
end

--[=[
@m addReaction
@t http
@p emoji string A unicode emoji, or `name:id` for a custom emoji.
@r boolean
@d Reacts with an emoji.
]=]
function Message:addReaction(emoji)
	return self._client:_done(self._client._api:addMyMessageReaction(self.channelId, self.id, emoji))
end

--[=[
@m removeReaction
@t http
@p emoji string A unicode emoji, or `name:id` for a custom emoji.
@op userId string
@r boolean
@d Removes the bot's reaction, or another user's reaction when `userId` is given.
]=]
function Message:removeReaction(emoji, userId)
	local api = self._client._api
	if userId then
		return self._client:_done(api:deleteUserMessageReaction(self.channelId, self.id, emoji, userId))
	end
	return self._client:_done(api:deleteMyMessageReaction(self.channelId, self.id, emoji))
end

--[=[
@m clearReactions
@t http
@op emoji string A unicode emoji, or `name:id` for a custom emoji.
@r boolean
@d Removes every reaction, or only those of one emoji.
]=]
function Message:clearReactions(emoji)
	local api = self._client._api
	if emoji then
		return self._client:_done(api:deleteAllMessageReactionsByEmoji(self.channelId, self.id, emoji))
	end
	return self._client:_done(api:deleteAllMessageReactions(self.channelId, self.id))
end

return Message
