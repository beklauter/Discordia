# Message

Extends [Container](Container.md)

A message in a channel.

## Properties

| Name | Type | Description |
|---|---|---|
| channelId | string | The ID of the channel. |
| guildId | string? | The ID of the guild. `nil` in DMs and in messages requested over REST. |
| content | string | The text. Empty without the `messageContent` intent, except in DMs and when the bot is mentioned. |
| timestamp | string | When the message was sent, as an ISO 8601 timestamp. |
| editedTimestamp | string? | When the message was last edited. |
| tts | boolean | Whether it is a text-to-speech message. |
| mentionEveryone | boolean | Whether it mentions @everyone or @here. |
| mentions | table[] | The raw users mentioned. |
| mentionRoles | string[] | The IDs of the roles mentioned. |
| attachments | table[] | The raw attachments, with `url`, `filename` and `size`. |
| embeds | table[] | The raw embeds. |
| reactions | table[]? | The raw reaction counts. |
| pinned | boolean | Whether the message is pinned. |
| webhookId | string? | The ID of the webhook that sent it. |
| type | integer | A value of `enums.messageType`. |
| flags | integer? | Message flags as a bit field, see `enums.messageFlag`. |
| components | table[]? | The raw components. |
| messageReference | table? | The raw reference of a reply, crosspost or forward. |
| referencedMessage | table? | The raw message this one replies to. |
| poll | table? | The raw poll. |
| author | [User](User.md) | The author. For webhook messages, a user made from the webhook's name and avatar. |
| member | [Member](Member.md)? | The author as a guild member. Only set for messages from the gateway. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Message:getChannel()

Returns the message's channel.

Returns [Channel](Channel.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:getGuild()

Returns the message's guild. `nil` in DMs.

Returns [Guild](Guild.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:reply(payload, files?)

Sends a message that replies to this one.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:edit(payload, files?)

Changes the message. Only works for the bot's own messages, except for `flags`.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:delete(reason?)

Deletes the message.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:pin(reason?)

Pins the message.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:unpin(reason?)

Unpins the message.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:crosspost()

Publishes a message in an announcement channel to the following channels.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:createThread(payload, reason?)

Starts a thread from this message. `payload` takes `name` and `auto_archive_duration`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Channel](Channel.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:endPoll()

Ends the message's poll now.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:getPollVoters(answerId, query?)

Requests the users who voted for an answer of the poll.

- `answerId` integer
- `query` table (optional): Discord's paging fields `limit` and `after`.

Returns [Iterable](Iterable.md)&lt;[User](User.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:getReactionUsers(emoji, query?)

Requests the users who reacted with an emoji.

- `emoji` string: A unicode emoji, or `name:id` for a custom emoji.
- `query` table (optional): Discord's fields `type`, `limit` and `after`.

Returns [Iterable](Iterable.md)&lt;[User](User.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:addReaction(emoji)

Reacts with an emoji.

- `emoji` string: A unicode emoji, or `name:id` for a custom emoji.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:removeReaction(emoji, userId?)

Removes the bot's reaction, or another user's reaction when `userId` is given.

- `emoji` string: A unicode emoji, or `name:id` for a custom emoji.
- `userId` string (optional)

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Message:clearReactions(emoji?)

Removes every reaction, or only those of one emoji.

- `emoji` string (optional): A unicode emoji, or `name:id` for a custom emoji.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
