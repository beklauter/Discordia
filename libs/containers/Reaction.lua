local json = require('json')
local Container = require('./Container')
local Member = require('./Member')
local class = require('../class')

local Reaction, get = class('Reaction', Container)

local null = json.null

Container.fields(get, {'user_id', 'channel_id', 'message_id', 'guild_id', 'message_author_id', 'emoji', 'burst', 'type'})

function Reaction:__init(data, client)
	Container.__init(self, data, client)
	if data.member and data.guild_id then
		data.member.guild_id = data.guild_id
		self._member = Member(data.member, client)
	end
end

function Reaction:toString()
	return self.emojiName
end

function get:member()
	return self._member
end

function get:emojiName()
	local emoji = self._data.emoji
	if not emoji then return end
	if emoji.id and emoji.id ~= null then
		return emoji.name .. ':' .. emoji.id
	end
	return emoji.name
end

function Reaction:getUsers(query)
	local client = self._client
	return client:_list(require('./User'), nil, client._api:listMessageReactionsByEmoji(self.channelId, self.messageId, self.emojiName, query))
end

function Reaction:getMessage()
	return self._client:getMessage(self.channelId, self.messageId)
end

function Reaction:remove()
	local client = self._client
	if client.user and self.userId == client.user.id then
		return client:_done(client._api:deleteMyMessageReaction(self.channelId, self.messageId, self.emojiName))
	end
	return client:_done(client._api:deleteUserMessageReaction(self.channelId, self.messageId, self.emojiName, self.userId))
end

return Reaction
