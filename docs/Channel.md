# Channel

Extends [Container](Container.md)

A guild channel, thread, DM or group DM. `type` tells which, as a value of `enums.channelType`.

## Properties

| Name | Type | Description |
|---|---|---|
| type | integer | A value of `enums.channelType`. |
| guildId | string? | The ID of the guild. `nil` for DMs. |
| position | integer? | The sorting position. |
| name | string? | The channel's name. `nil` for DMs. |
| topic | string? | The topic. |
| nsfw | boolean? | Whether the channel is age-restricted. |
| lastMessageId | string? | The ID of the newest message. |
| bitrate | integer? | The bitrate of a voice channel. |
| userLimit | integer? | The user limit of a voice channel. |
| rateLimitPerUser | integer? | The slowmode in seconds. |
| parentId | string? | The category of a channel, or the parent channel of a thread. |
| ownerId | string? | The creator of a thread or group DM. |
| lastPinTimestamp | string? | When a message was last pinned, as an ISO 8601 timestamp. |
| rtcRegion | string? | The voice region, `nil` for automatic. |
| flags | integer? | Channel flags as a bit field. |
| permissionOverwrites | table[]? | The raw permission overwrites. |
| mention | string | A mention of the channel, like `<#id>`. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Channel:getGuild()

Returns the channel's guild. `nil` for DMs.

Returns [Guild](Guild.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:send(payload, files?)

Sends a message to the channel.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:getMessage(id)

Returns a message from the message cache, or requests it.

- `id` string

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:getVoiceStates()

Returns the voice states of everyone in this voice channel.

Returns [Iterable](Iterable.md)&lt;[VoiceState](VoiceState.md)&gt;

*Reads the cache only, never makes a request.*

### Channel:join()

Joins this voice channel and waits until the connection is ready. Needs libsodium, libopus and libdave.

Returns [VoiceConnection](VoiceConnection.md)?, string?

*Sends a gateway message.*

### Channel:delete(reason?)

Deletes the channel, or closes a DM.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:edit(payload, reason?)

Changes the channel. `payload` takes the fields of Discord's Modify Channel request, like `name` or `topic`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Channel](Channel.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:getMessages(query?)

Requests messages, newest first.

- `query` table (optional): Discord's paging fields `limit` (up to 100), `before`, `after` and `around`.

Returns [Iterable](Iterable.md)&lt;[Message](Message.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:getPinnedMessages(query?)

Requests the pinned messages.

- `query` table (optional): Discord's paging fields `limit` and `before`.

Returns [Iterable](Iterable.md)&lt;[Message](Message.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:bulkDelete(ids, reason?)

Deletes 2 to 100 messages that are less than two weeks old.

- `ids` string[]
- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:broadcastTyping()

Shows the typing indicator for about 10 seconds.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:createInvite(payload?, reason?)

Creates an invite. `payload` takes `max_age`, `max_uses`, `temporary` and `unique`.

- `payload` table (optional)
- `reason` string (optional): Reason shown in the audit log.

Returns [Invite](Invite.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:getInvites()

Requests the channel's invites.

Returns [Iterable](Iterable.md)&lt;[Invite](Invite.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:createWebhook(payload, reason?)

Creates a webhook. `payload` takes `name` and `avatar`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Webhook](Webhook.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:getWebhooks()

Requests the channel's webhooks.

Returns [Iterable](Iterable.md)&lt;[Webhook](Webhook.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:createThread(payload, files?, reason?)

Creates a thread without a message, or a post in a forum channel. `payload` takes `name`, `type`, `auto_archive_duration` and, for forums, `message`.

- `payload` table
- `files` table (optional): A list of `{name, content}` pairs to upload.
- `reason` string (optional): Reason shown in the audit log.

Returns [Channel](Channel.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:joinThread()

Adds the bot to this thread.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:leaveThread()

Removes the bot from this thread.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:addThreadMember(userId)

Adds a member to this thread.

- `userId` string

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:removeThreadMember(userId)

Removes a member from this thread.

- `userId` string

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:follow(targetChannelId)

Follows this announcement channel: its messages are crossposted to the target channel.

- `targetChannelId` string

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:setPermissions(id, payload, reason?)

Creates or replaces the permission overwrite of a role or member. `payload` takes `type` (0 role, 1 member), `allow` and `deny` as permission strings.

- `id` string
- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:deletePermissions(id, reason?)

Deletes the permission overwrite of a role or member.

- `id` string
- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:setVoiceStatus(status?, reason?)

Sets the status text of this voice channel. Call it without a status to remove it.

- `status` string (optional)
- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Channel:sendSoundboardSound(soundId, sourceGuildId?)

Plays a soundboard sound in this voice channel. The bot has to be connected to it.

- `soundId` string
- `sourceGuildId` string (optional): Needed for sounds of another guild.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
