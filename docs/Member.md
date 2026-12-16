# Member

Extends [Container](Container.md)

A user in a guild. The ID is the user's ID.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| nick | string? | The nickname. |
| avatar | string? | The guild avatar hash. |
| roles | string[] | The IDs of the member's roles, without the @everyone role. |
| joinedAt | string? | When the member joined, as an ISO 8601 timestamp. |
| premiumSince | string? | When the member started boosting. |
| deaf | boolean? | Whether the member is deafened in voice channels. |
| mute | boolean? | Whether the member is muted in voice channels. |
| pending | boolean? | Whether the member has not passed membership screening yet. |
| communicationDisabledUntil | string? | When the timeout ends, as an ISO 8601 timestamp. |
| flags | integer? | Member flags as a bit field. |
| id | string | The user's ID. |
| user | [User](User.md) | The user. |
| name | string | The nickname, or the user's display name. |
| mention | string | A mention of the member. |
| avatarURL | string | A link to the guild avatar, or to the user's avatar. |

Inherited from [Container](Container.md): `createdAt`, `client`, `toString()`

## Methods

### Member:send(payload, files?)

Sends a direct message to the member.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:hasRole(id)

Returns whether the member has the role.

- `id` string

Returns boolean

### Member:getVoiceState()

Returns the member's voice state if they are in a voice channel.

Returns [VoiceState](VoiceState.md)?

*Reads the cache only, never makes a request.*

### Member:getPresence()

Returns the member's cached presence if they are not offline.

Returns [Presence](Presence.md)?

*Reads the cache only, never makes a request.*

### Member:getGuild()

Returns the member's guild.

Returns [Guild](Guild.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:addRole(id, reason?)

Gives the member a role.

- `id` string
- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:removeRole(id, reason?)

Takes a role from the member.

- `id` string
- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:kick(reason?)

Removes the member from the guild.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:edit(payload, reason?)

Changes the member. `payload` takes `nick`, `roles`, `mute`, `deaf`, `channel_id`, `communication_disabled_until` and `flags`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:setNickname(nick?, reason?)

Sets the nickname. Call it without a nickname to remove it.

- `nick` string (optional)
- `reason` string (optional): Reason shown in the audit log.

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:setVoiceChannel(channelId?, reason?)

Moves the member to another voice channel. Call it without a channel to disconnect them.

- `channelId` string (optional)
- `reason` string (optional): Reason shown in the audit log.

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:setMute(mute, reason?)

Mutes or unmutes the member in voice channels.

- `mute` boolean
- `reason` string (optional): Reason shown in the audit log.

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:setDeaf(deaf, reason?)

Deafens or undeafens the member in voice channels.

- `deaf` boolean
- `reason` string (optional): Reason shown in the audit log.

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:timeout(seconds, reason?)

Times the member out for some seconds, up to 28 days.

- `seconds` integer
- `reason` string (optional): Reason shown in the audit log.

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:removeTimeout(reason?)

Ends the member's timeout.

- `reason` string (optional): Reason shown in the audit log.

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Member:isTimedOut()

Returns whether the member is timed out right now.

Returns boolean

### Member:getPermissions(channel?)

Calculates the member's permissions from the cached guild and roles, in a channel when one is given. Owners and administrators have all permissions; a timed out member only keeps `viewChannel` and `readMessageHistory`.

- `channel` [Channel](Channel.md) (optional)

Returns [Permissions](Permissions.md)?, string?

### Member:hasPermission(channel, ...)

Returns whether the member has every given permission, by name or value, like `member:hasPermission(channel, 'sendMessages')`.

- `channel` [Channel](Channel.md)?
- `...` string \| integer

Returns boolean?, string?

### Member:ban(reason?, deleteMessageSeconds?)

Bans the member.

- `reason` string (optional): Reason shown in the audit log.
- `deleteMessageSeconds` integer (optional): Delete the member's messages of the last seconds, up to 604800.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
