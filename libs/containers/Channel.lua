--[=[
@c Channel x Container
@d A guild channel, thread, DM or group DM. `type` tells which, as a value of `enums.channelType`.
]=]

local json = require('json')
local Container = require('./Container')
local Invite = require('./Invite')
local Message = require('./Message')
local Webhook = require('./Webhook')
local Iterable = require('../utils/Iterable')
local class = require('../class')

local Channel, get = class('Channel', Container)

Container._fields(get, {'type', 'guild_id', 'position', 'name', 'topic', 'nsfw', 'last_message_id', 'bitrate', 'user_limit', 'rate_limit_per_user', 'parent_id', 'owner_id', 'last_pin_timestamp', 'rtc_region', 'flags', 'permission_overwrites'})

--[=[@p type integer A value of `enums.channelType`.]=]
--[=[@p guildId string? The ID of the guild. `nil` for DMs.]=]
--[=[@p position integer? The sorting position.]=]
--[=[@p name string? The channel's name. `nil` for DMs.]=]
--[=[@p topic string? The topic.]=]
--[=[@p nsfw boolean? Whether the channel is age-restricted.]=]
--[=[@p lastMessageId string? The ID of the newest message.]=]
--[=[@p bitrate integer? The bitrate of a voice channel.]=]
--[=[@p userLimit integer? The user limit of a voice channel.]=]
--[=[@p rateLimitPerUser integer? The slowmode in seconds.]=]
--[=[@p parentId string? The category of a channel, or the parent channel of a thread.]=]
--[=[@p ownerId string? The creator of a thread or group DM.]=]
--[=[@p lastPinTimestamp string? When a message was last pinned, as an ISO 8601 timestamp.]=]
--[=[@p rtcRegion string? The voice region, `nil` for automatic.]=]
--[=[@p flags integer? Channel flags as a bit field.]=]
--[=[@p permissionOverwrites table[]? The raw permission overwrites.]=]

--[=[@p mention string A mention of the channel, like `<#id>`.]=]
function get:mention()
	return '<#' .. self.id .. '>'
end

--[=[
@m getGuild
@t http
@r Guild?
@d Returns the channel's guild. `nil` for DMs.
]=]
function Channel:getGuild()
	return self.guildId and self._client:getGuild(self.guildId)
end

--[=[
@m send
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r Message
@d Sends a message to the channel.
]=]
function Channel:send(payload, files)
	return self._client:_message(self._client._api:createMessage(self.id, self._client:_payload(payload), files))
end

--[=[
@m getMessage
@t http
@p id string
@r Message
@d Returns a message from the message cache, or requests it.
]=]
function Channel:getMessage(id)
	return self._client:getMessage(self.id, id)
end

--[=[
@m getVoiceStates
@t mem
@r Iterable<VoiceState>
@d Returns the voice states of everyone in this voice channel.
]=]
function Channel:getVoiceStates()
	local states = {}
	for _, state in pairs(self._client._voiceStates[self.guildId] or {}) do
		if state.channelId == self.id then
			table.insert(states, state)
		end
	end
	return Iterable(states, 'id')
end

--[=[
@m join
@t ws
@r VoiceConnection?
@r string? err
@d Joins this voice channel and waits until the connection is ready. Needs libsodium, libopus and libdave.
]=]
function Channel:join()
	return self._client:_joinVoice(self.guildId, self.id)
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the channel, or closes a DM.
]=]
function Channel:delete(reason)
	return self._client:_done(self._client._api:deleteChannel(self.id, reason))
end

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Channel
@d Changes the channel. `payload` takes the fields of Discord's Modify Channel request, like `name` or `topic`.
]=]
function Channel:edit(payload, reason)
	local client = self._client
	return client:_object(Channel, self.guildId, client._api:updateChannel(self.id, payload, reason))
end

--[=[
@m getMessages
@t http
@op query table Discord's paging fields `limit` (up to 100), `before`, `after` and `around`.
@r Iterable<Message>
@d Requests messages, newest first.
]=]
function Channel:getMessages(query)
	local client = self._client
	return client:_list(Message, self.guildId, client._api:listMessages(self.id, query))
end

--[=[
@m getPinnedMessages
@t http
@op query table Discord's paging fields `limit` and `before`.
@r Iterable<Message>
@d Requests the pinned messages.
]=]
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

--[=[
@m bulkDelete
@t http
@p ids string[]
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes 2 to 100 messages that are less than two weeks old.
]=]
function Channel:bulkDelete(ids, reason)
	return self._client:_done(self._client._api:bulkDeleteMessages(self.id, {messages = ids}, reason))
end

--[=[
@m broadcastTyping
@t http
@r boolean
@d Shows the typing indicator for about 10 seconds.
]=]
function Channel:broadcastTyping()
	return self._client:_done(self._client._api:triggerTypingIndicator(self.id))
end

--[=[
@m createInvite
@t http
@op payload table
@op reason string Reason shown in the audit log.
@r Invite
@d Creates an invite. `payload` takes `max_age`, `max_uses`, `temporary` and `unique`.
]=]
function Channel:createInvite(payload, reason)
	local client = self._client
	return client:_object(Invite, self.guildId, client._api:createChannelInvite(self.id, payload or {}, nil, reason))
end

--[=[
@m getInvites
@t http
@r Iterable<Invite>
@d Requests the channel's invites.
]=]
function Channel:getInvites()
	local client = self._client
	return client:_list(Invite, self.guildId, client._api:listChannelInvites(self.id))
end

--[=[
@m createWebhook
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r Webhook
@d Creates a webhook. `payload` takes `name` and `avatar`.
]=]
function Channel:createWebhook(payload, reason)
	local client = self._client
	return client:_object(Webhook, self.guildId, client._api:createWebhook(self.id, payload, reason))
end

--[=[
@m getWebhooks
@t http
@r Iterable<Webhook>
@d Requests the channel's webhooks.
]=]
function Channel:getWebhooks()
	local client = self._client
	return client:_list(Webhook, self.guildId, client._api:listChannelWebhooks(self.id))
end

--[=[
@m createThread
@t http
@p payload table
@op files table A list of `{name, content}` pairs to upload.
@op reason string Reason shown in the audit log.
@r Channel
@d Creates a thread without a message, or a post in a forum channel. `payload` takes `name`, `type`, `auto_archive_duration` and, for forums, `message`.
]=]
function Channel:createThread(payload, files, reason)
	local client = self._client
	return client:_object(Channel, self.guildId, client._api:createThread(self.id, payload, files, reason))
end

--[=[
@m joinThread
@t http
@r boolean
@d Adds the bot to this thread.
]=]
function Channel:joinThread()
	return self._client:_done(self._client._api:joinThread(self.id))
end

--[=[
@m leaveThread
@t http
@r boolean
@d Removes the bot from this thread.
]=]
function Channel:leaveThread()
	return self._client:_done(self._client._api:leaveThread(self.id))
end

--[=[
@m addThreadMember
@t http
@p userId string
@r boolean
@d Adds a member to this thread.
]=]
function Channel:addThreadMember(userId)
	return self._client:_done(self._client._api:addThreadMember(self.id, userId))
end

--[=[
@m removeThreadMember
@t http
@p userId string
@r boolean
@d Removes a member from this thread.
]=]
function Channel:removeThreadMember(userId)
	return self._client:_done(self._client._api:deleteThreadMember(self.id, userId))
end

--[=[
@m follow
@t http
@p targetChannelId string
@r boolean
@d Follows this announcement channel: its messages are crossposted to the target channel.
]=]
function Channel:follow(targetChannelId)
	return self._client:_done(self._client._api:followChannel(self.id, {webhook_channel_id = targetChannelId}))
end

--[=[
@m setPermissions
@t http
@p id string
@p payload table
@op reason string Reason shown in the audit log.
@r boolean
@d Creates or replaces the permission overwrite of a role or member. `payload` takes `type` (0 role, 1 member), `allow` and `deny` as permission strings.
]=]
function Channel:setPermissions(id, payload, reason)
	return self._client:_done(self._client._api:setChannelPermissionOverwrite(self.id, id, payload, reason))
end

--[=[
@m deletePermissions
@t http
@p id string
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the permission overwrite of a role or member.
]=]
function Channel:deletePermissions(id, reason)
	return self._client:_done(self._client._api:deleteChannelPermissionOverwrite(self.id, id, reason))
end

--[=[
@m setVoiceStatus
@t http
@op status string
@op reason string Reason shown in the audit log.
@r boolean
@d Sets the status text of this voice channel. Call it without a status to remove it.
]=]
function Channel:setVoiceStatus(status, reason)
	return self._client:_done(self._client._api:updateVoiceChannelStatus(self.id, {status = status or json.null}, reason))
end

--[=[
@m sendSoundboardSound
@t http
@p soundId string
@op sourceGuildId string Needed for sounds of another guild.
@r boolean
@d Plays a soundboard sound in this voice channel. The bot has to be connected to it.
]=]
function Channel:sendSoundboardSound(soundId, sourceGuildId)
	return self._client:_done(self._client._api:sendSoundboardSound(self.id, {sound_id = soundId, source_guild_id = sourceGuildId}))
end

return Channel
