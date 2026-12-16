# Client

Extends [Emitter](Emitter.md)

The bot. It connects to Discord, keeps the cache up to date and emits the [events](Events.md). Options: `tokenPrefix` (default `'Bot '`), `logLevel` (default `enums.logLevel.info`), `gatewayIntents` (default: every intent that is not privileged), `shardCount` (default: what Discord recommends) and `messageCacheSize` (default `1000`).

## Constructor

`discordia.Client(options?)`

- `options` table

## Properties

| Name | Type | Description |
|---|---|---|
| api | API | The REST client, with a method for every Discord endpoint. See the [API](API.md) page. |
| user | [User](User.md)? | The bot's user. Set when the first shard is ready. |

Inherited from [Emitter](Emitter.md): `on()`, `once()`, `emit()`, `getListeners()`, `removeListener()`, `removeAllListeners()`, `waitFor()`

## Methods

### Client:run(token)

Logs in and connects every shard. Returns at once; the `ready` event tells when every guild is loaded.

- `token` string: The bot token from the Developer Portal.

### Client:stop()

Disconnects every shard.

### Client:getGuild(id)

Returns a guild from the cache, or requests it when it is not cached.

- `id` string

Returns [Guild](Guild.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:getGuilds()

Returns every cached guild.

Returns [Iterable](Iterable.md)&lt;[Guild](Guild.md)&gt;

*Reads the cache only, never makes a request.*

### Client:getChannel(id)

Returns a channel or thread from the cache, or requests it when it is not cached.

- `id` string

Returns [Channel](Channel.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:getUser(id)

Returns a user from the cache, or requests it when it is not cached.

- `id` string

Returns [User](User.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:getMessage(channelId, id)

Returns a message from the message cache, or requests it when it is not cached.

- `channelId` string
- `id` string

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:getMember(guildId, userId)

Returns a guild member from the cache, or requests it when it is not cached.

- `guildId` string
- `userId` string

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:setStatus(status)

Sets the bot's status on every shard. It is kept across reconnects.

- `status` string: `online`, `idle`, `dnd` or `invisible`.

*Sends a gateway message.*

### Client:setActivity(activity?)

Sets the bot's activity on every shard. A string becomes a "Playing" activity, a table takes Discord's activity fields (`name`, `type`, `state`, `url`). Call it without an argument to remove the activity.

- `activity` string \| table (optional)

*Sends a gateway message.*

### Client:setCommands(commands, guildId?)

Replaces the bot's slash and context menu commands, globally or in one guild. `commands` is a list of Discord application command objects. Returns the registered commands.

- `commands` table
- `guildId` string (optional): Register the commands in this guild only.

Returns table?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:editProfile(payload)

Changes the bot's user: `username`, `avatar` or `banner` (images as data URIs).

- `payload` table

Returns [User](User.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:getInvite(code, query?)

Requests an invite by its code.

- `code` string
- `query` table (optional): Discord's query parameters, like `with_counts = true`.

Returns [Invite](Invite.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:getWebhook(id, token?)

Requests a webhook. With its token, the bot does not need the Manage Webhooks permission.

- `id` string
- `token` string (optional)

Returns [Webhook](Webhook.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:getSticker(id)

Requests a sticker, including the standard stickers of Discord's packs.

- `id` string

Returns [Sticker](Sticker.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:getEntitlements(query?)

Requests the entitlements of the bot's application.

- `query` table (optional): Discord's filters, like `user_id` or `guild_id`.

Returns [Iterable](Iterable.md)&lt;[Entitlement](Entitlement.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:getApplicationEmojis()

Requests the emojis owned by the bot's application.

Returns [Iterable](Iterable.md)&lt;[Emoji](Emoji.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:createApplicationEmoji(payload)

Uploads an emoji to the bot's application. `payload` takes `name` and `image` (a data URI).

- `payload` table

Returns [Emoji](Emoji.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Client:requestSoundboardSounds(guildIds)

Asks Discord for the soundboard sounds of these guilds. They arrive in `soundboardSounds` events.

- `guildIds` string[]

*Sends a gateway message.*

### Client:getVoiceConnection(guildId)

Returns the voice connection in a guild, if there is one.

- `guildId` string

Returns [VoiceConnection](VoiceConnection.md)?

*Reads the cache only, never makes a request.*

### Client:log(level, message, ...?)

Writes a message to the client's logger if `level` is at or below the `logLevel` option. Extra arguments are formatted into `message` with `string.format`.

- `level` string \| integer: A name or value of `enums.logLevel`.
- `message` string
- `...` any (optional)
