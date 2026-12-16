--[=[
@c Reaction x Container
@d A reaction that a user added or removed. Created for the `reactionAdd` and `reactionRemove` events. It has no ID of its own.
]=]

local json = require('json')
local Container = require('./Container')
local Member = require('./Member')
local class = require('../class')

local Reaction, get = class('Reaction', Container)

local null = json.null

Container._fields(get, {'user_id', 'channel_id', 'message_id', 'guild_id', 'message_author_id', 'emoji', 'burst', 'type'})

--[=[@p userId string The ID of the user who reacted.]=]
--[=[@p channelId string The ID of the channel.]=]
--[=[@p messageId string The ID of the message.]=]
--[=[@p guildId string? The ID of the guild.]=]
--[=[@p messageAuthorId string? The ID of the message's author.]=]
--[=[@p emoji table The raw emoji, with `id` and `name`.]=]
--[=[@p burst boolean Whether it is a super reaction.]=]
--[=[@p type integer A value of `enums.reactionType`.]=]

function Reaction:__init(data, client)
	Container.__init(self, data, client)
	if data.member and data.guild_id then
		data.member.guild_id = data.guild_id
		self._member = Member(data.member, client)
	end
end

--[=[
@m toString
@r string
@d Returns `emojiName`.
]=]
function Reaction:toString()
	return self.emojiName
end

--[=[@p member Member? The user as a guild member, for reactions added in a guild.]=]
function get:member()
	return self._member
end

--[=[@p emojiName string The emoji as used by the reaction methods: the unicode emoji, or `name:id`.]=]
function get:emojiName()
	local emoji = self._data.emoji
	if not emoji then return end
	if emoji.id and emoji.id ~= null then
		return emoji.name .. ':' .. emoji.id
	end
	return emoji.name
end

--[=[
@m getUsers
@t http
@op query table Discord's fields `type`, `limit` and `after`.
@r Iterable<User>
@d Requests the users who reacted with this emoji.
]=]
function Reaction:getUsers(query)
	local client = self._client
	return client:_list(require('./User'), nil, client._api:listMessageReactionsByEmoji(self.channelId, self.messageId, self.emojiName, query))
end

--[=[
@m getMessage
@t http
@r Message
@d Returns the message, from the cache or requested.
]=]
function Reaction:getMessage()
	return self._client:getMessage(self.channelId, self.messageId)
end

--[=[
@m remove
@t http
@r boolean
@d Removes this reaction.
]=]
function Reaction:remove()
	local client = self._client
	if client.user and self.userId == client.user.id then
		return client:_done(client._api:deleteMyMessageReaction(self.channelId, self.messageId, self.emojiName))
	end
	return client:_done(client._api:deleteUserMessageReaction(self.channelId, self.messageId, self.emojiName, self.userId))
end

return Reaction
