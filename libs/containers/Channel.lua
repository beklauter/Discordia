local json = require('json')
local Container = require('./Container')
local Invite = require('./Invite')
local Message = require('./Message')
local Webhook = require('./Webhook')
local Iterable = require('../utils/Iterable')
local class = require('../class')

local Channel, get = class('Channel', Container)

Container.fields(get, {'type', 'guild_id', 'position', 'name', 'topic', 'nsfw', 'last_message_id', 'bitrate', 'user_limit', 'rate_limit_per_user', 'parent_id', 'owner_id', 'last_pin_timestamp', 'rtc_region', 'flags', 'permission_overwrites'})

function get:mention()
	return '<#' .. self.id .. '>'
end

function Channel:getGuild()
	return self.guildId and self._client:getGuild(self.guildId)
end

function Channel:send(payload, files)
	return self._client:_message(self._client._api:createMessage(self.id, self._client:_payload(payload), files))
end

function Channel:getMessage(id)
	return self._client:getMessage(self.id, id)
end

function Channel:getVoiceStates()
	local states = {}
	for _, state in pairs(self._client._voiceStates[self.guildId] or {}) do
		if state.channelId == self.id then
			table.insert(states, state)
		end
	end
	return Iterable(states, 'id')
end

function Channel:join()
	return self._client:_joinVoice(self.guildId, self.id)
end

function Channel:delete(reason)
	return self._client:_done(self._client._api:deleteChannel(self.id, reason))
end

function Channel:edit(payload, reason)
	local client = self._client
	return client:_object(Channel, self.guildId, client._api:updateChannel(self.id, payload, reason))
end

function Channel:getMessages(query)
	local client = self._client
	return client:_list(Message, self.guildId, client._api:listMessages(self.id, query))
end

function Channel:getPinnedMessages(query)
	local client = self._client
	local data, err = client._api:listPins(self.id, query)
	if not data then
		return nil, err
	end
	local messages = {}
	for _, pin in ipairs(data.items) do
		table.insert(messages, pin.message)
	end
	return client:_list(Message, self.guildId, messages)
end

function Channel:bulkDelete(ids, reason)
	return self._client:_done(self._client._api:bulkDeleteMessages(self.id, {messages = ids}, reason))
end

function Channel:broadcastTyping()
	return self._client:_done(self._client._api:triggerTypingIndicator(self.id))
end

function Channel:createInvite(payload, reason)
	local client = self._client
	return client:_object(Invite, self.guildId, client._api:createChannelInvite(self.id, payload or {}, nil, reason))
end

function Channel:getInvites()
	local client = self._client
	return client:_list(Invite, self.guildId, client._api:listChannelInvites(self.id))
end

function Channel:createWebhook(payload, reason)
	local client = self._client
	return client:_object(Webhook, self.guildId, client._api:createWebhook(self.id, payload, reason))
end

function Channel:getWebhooks()
	local client = self._client
	return client:_list(Webhook, self.guildId, client._api:listChannelWebhooks(self.id))
end

function Channel:createThread(payload, files, reason)
	local client = self._client
	return client:_object(Channel, self.guildId, client._api:createThread(self.id, payload, files, reason))
end

function Channel:joinThread()
	return self._client:_done(self._client._api:joinThread(self.id))
end

function Channel:leaveThread()
	return self._client:_done(self._client._api:leaveThread(self.id))
end

function Channel:addThreadMember(userId)
	return self._client:_done(self._client._api:addThreadMember(self.id, userId))
end

function Channel:removeThreadMember(userId)
	return self._client:_done(self._client._api:deleteThreadMember(self.id, userId))
end

function Channel:follow(targetChannelId)
	return self._client:_done(self._client._api:followChannel(self.id, {webhook_channel_id = targetChannelId}))
end

function Channel:setPermissions(id, payload, reason)
	return self._client:_done(self._client._api:setChannelPermissionOverwrite(self.id, id, payload, reason))
end

function Channel:deletePermissions(id, reason)
	return self._client:_done(self._client._api:deleteChannelPermissionOverwrite(self.id, id, reason))
end

function Channel:setVoiceStatus(status, reason)
	return self._client:_done(self._client._api:updateVoiceChannelStatus(self.id, {status = status or json.null}, reason))
end

function Channel:sendSoundboardSound(soundId, sourceGuildId)
	return self._client:_done(self._client._api:sendSoundboardSound(self.id, {sound_id = soundId, source_guild_id = sourceGuildId}))
end

return Channel
