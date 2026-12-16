# Guild

Extends [Container](Container.md)

A Discord server. A guild's channels, roles, members, voice states and presences are cached separately and are read with the `get` methods.

## Properties

| Name | Type | Description |
|---|---|---|
| name | string | The guild's name. |
| icon | string? | The icon hash. Use `iconURL` for a link. |
| splash | string? | The invite splash hash. |
| banner | string? | The banner hash. |
| description | string? | The description of a community guild. |
| ownerId | string | The ID of the owner. |
| afkChannelId | string? | The ID of the AFK voice channel. |
| systemChannelId | string? | The ID of the channel for join and boost messages. |
| rulesChannelId | string? | The ID of the rules channel of a community guild. |
| verificationLevel | integer | A value of `enums.verificationLevel`. |
| features | string[] | Discord's guild feature names, like `COMMUNITY`. |
| emojis | table[] | The guild's raw emoji objects. `getEmojis` returns them as objects. |
| stickers | table[] | The guild's raw sticker objects. `getStickers` returns them as objects. |
| memberCount | integer? | The number of members. Kept up to date by join and leave events. |
| large | boolean? | Whether the guild counts as large for the gateway. |
| unavailable | boolean? | Whether the guild is unavailable because of an outage. |
| joinedAt | string? | When the bot joined, as an ISO 8601 timestamp. |
| premiumTier | integer | The boost level, 0 to 3. |
| premiumSubscriptionCount | integer? | The number of boosts. |
| preferredLocale | string | The locale of a community guild, like `en-US`. |
| vanityUrlCode | string? | The vanity invite code. |
| nsfwLevel | integer | A value of `enums.guildNSFWContentLevel`. |
| iconURL | string? | A link to the icon. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Guild:getChannels()

Returns the guild's cached channels and threads.

Returns [Iterable](Iterable.md)&lt;[Channel](Channel.md)&gt;

*Reads the cache only, never makes a request.*

### Guild:getRoles()

Returns the guild's cached roles.

Returns [Iterable](Iterable.md)&lt;[Role](Role.md)&gt;

*Reads the cache only, never makes a request.*

### Guild:getMembers()

Returns the guild's cached members. Without the `guildMembers` intent, only some members are cached; `requestMembers` loads more.

Returns [Iterable](Iterable.md)&lt;[Member](Member.md)&gt;

*Reads the cache only, never makes a request.*

### Guild:getChannel(id)

Returns a cached channel or thread of the guild.

- `id` string

Returns [Channel](Channel.md)?

*Reads the cache only, never makes a request.*

### Guild:getRole(id)

Returns a cached role of the guild.

- `id` string

Returns [Role](Role.md)?

*Reads the cache only, never makes a request.*

### Guild:getMember(id)

Returns a member from the cache, or requests it when it is not cached.

- `id` string

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getVoiceStates()

Returns the voice states of everyone in the guild's voice channels.

Returns [Iterable](Iterable.md)&lt;[VoiceState](VoiceState.md)&gt;

*Reads the cache only, never makes a request.*

### Guild:getVoiceState(userId)

Returns the voice state of a user who is in one of the guild's voice channels.

- `userId` string

Returns [VoiceState](VoiceState.md)?

*Reads the cache only, never makes a request.*

### Guild:getPresences()

Returns the cached presences of members who are not offline. Needs the `guildPresences` intent.

Returns [Iterable](Iterable.md)&lt;[Presence](Presence.md)&gt;

*Reads the cache only, never makes a request.*

### Guild:getPresence(userId)

Returns the cached presence of a member who is not offline.

- `userId` string

Returns [Presence](Presence.md)?

*Reads the cache only, never makes a request.*

### Guild:getStageInstances()

Returns the guild's live stage instances.

Returns [Iterable](Iterable.md)&lt;[StageInstance](StageInstance.md)&gt;

*Reads the cache only, never makes a request.*

### Guild:getScheduledEvents()

Returns the guild's scheduled events from the cache, or requests them when the guild is not cached.

Returns [Iterable](Iterable.md)&lt;[ScheduledEvent](ScheduledEvent.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getSoundboardSounds()

Returns the guild's soundboard sounds from the cache, or requests them when the guild is not cached.

Returns [Iterable](Iterable.md)&lt;[SoundboardSound](SoundboardSound.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getEmojis()

Returns the guild's emojis.

Returns [Iterable](Iterable.md)&lt;[Emoji](Emoji.md)&gt;

*Reads the cache only, never makes a request.*

### Guild:getStickers()

Returns the guild's stickers.

Returns [Iterable](Iterable.md)&lt;[Sticker](Sticker.md)&gt;

*Reads the cache only, never makes a request.*

### Guild:edit(payload, reason?)

Changes the guild. `payload` takes the fields of Discord's Modify Guild request, like `name` or `icon`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Guild](Guild.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:leave()

Makes the bot leave the guild.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:createChannel(payload, reason?)

Creates a channel. `payload` takes `name`, `type` and the other fields of Discord's Create Guild Channel request.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Channel](Channel.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:createRole(payload, reason?)

Creates a role. `payload` takes `name`, `permissions`, `color` and the other fields of Discord's Create Guild Role request.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Role](Role.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:createEmoji(payload, reason?)

Uploads an emoji. `payload` takes `name`, `image` (a data URI) and `roles`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Emoji](Emoji.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:createSticker(payload, reason?)

Uploads a sticker. `payload` takes `name`, `description`, `tags` and `file` as `{name, content}`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Sticker](Sticker.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:createScheduledEvent(payload, reason?)

Creates a scheduled event. `payload` takes `name`, `scheduled_start_time`, `entity_type` and the other fields of Discord's request.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [ScheduledEvent](ScheduledEvent.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:createSoundboardSound(payload, reason?)

Uploads a soundboard sound. `payload` takes `name`, `sound` (a data URI) and optional `volume`, `emoji_id` or `emoji_name`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [SoundboardSound](SoundboardSound.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:createAutoModerationRule(payload, reason?)

Creates an auto moderation rule. `payload` takes `name`, `event_type`, `trigger_type`, `actions` and the other fields of Discord's request.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [AutoModerationRule](AutoModerationRule.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getBans(query?)

Requests the guild's bans.

- `query` table (optional): Discord's paging fields `limit`, `before` and `after`.

Returns [Iterable](Iterable.md)&lt;[Ban](Ban.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getInvites()

Requests the guild's invites.

Returns [Iterable](Iterable.md)&lt;[Invite](Invite.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getWebhooks()

Requests the guild's webhooks.

Returns [Iterable](Iterable.md)&lt;[Webhook](Webhook.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getIntegrations()

Requests the guild's integrations.

Returns [Iterable](Iterable.md)&lt;[Integration](Integration.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getAutoModerationRules()

Requests the guild's auto moderation rules.

Returns [Iterable](Iterable.md)&lt;[AutoModerationRule](AutoModerationRule.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:listMembers(query?)

Requests members in the order they joined. Needs the `guildMembers` intent.

- `query` table (optional): Discord's paging fields `limit` (up to 1000) and `after`.

Returns [Iterable](Iterable.md)&lt;[Member](Member.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:searchMembers(query, limit?)

Requests the members whose username or nickname starts with `query`.

- `query` string
- `limit` integer (optional): Up to 1000, default 1.

Returns [Iterable](Iterable.md)&lt;[Member](Member.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getBan(userId)

Requests the ban of one user.

- `userId` string

Returns [Ban](Ban.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:banUser(userId, reason?, deleteMessageSeconds?)

Bans a user, who does not have to be a member.

- `userId` string
- `reason` string (optional): Reason shown in the audit log.
- `deleteMessageSeconds` integer (optional): Delete the user's messages of the last seconds, up to 604800.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:unbanUser(userId, reason?)

Removes a user's ban.

- `userId` string
- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:kickUser(userId, reason?)

Removes a member from the guild.

- `userId` string
- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getAuditLogs(query?)

Requests entries of the audit log.

- `query` table (optional): Discord's filters `user_id`, `action_type`, `before`, `after` and `limit`.

Returns [Iterable](Iterable.md)&lt;[AuditLogEntry](AuditLogEntry.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getActiveThreads()

Requests every active thread of the guild.

Returns [Iterable](Iterable.md)&lt;[Channel](Channel.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:getPruneCount(query?)

Requests how many members a prune would remove.

- `query` table (optional): `days` (1 to 30) and `include_roles`.

Returns integer?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:pruneMembers(payload?, reason?)

Removes inactive members. `payload` takes `days`, `include_roles` and `compute_prune_count`. Returns the number of removed members, or `true` when `compute_prune_count` is `false`.

- `payload` table (optional)
- `reason` string (optional): Reason shown in the audit log.

Returns integer \| boolean?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Guild:requestMembers(options?)

Loads members over the gateway and caches them. Options: `query` (names that start with it, default: everyone), `limit` (default 0, no limit; needs the `guildMembers` intent), `userIds` (a list of IDs instead of a query) and `presences` (also load presences). Waits until every chunk has arrived, at most 10 seconds between chunks.

- `options` table (optional)

Returns [Iterable](Iterable.md)&lt;[Member](Member.md)&gt;?, string?

*Sends a gateway message.*

### Guild:requestChannelInfo()

Asks Discord for the status and start time of the guild's voice channels. They arrive in a `channelInfo` event. Returns `false` when the shard is not connected.

Returns boolean

*Sends a gateway message.*
