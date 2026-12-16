# Reaction

Extends [Container](Container.md)

A reaction that a user added or removed. Created for the `reactionAdd` and `reactionRemove` events. It has no ID of its own.

## Properties

| Name | Type | Description |
|---|---|---|
| userId | string | The ID of the user who reacted. |
| channelId | string | The ID of the channel. |
| messageId | string | The ID of the message. |
| guildId | string? | The ID of the guild. |
| messageAuthorId | string? | The ID of the message's author. |
| emoji | table | The raw emoji, with `id` and `name`. |
| burst | boolean | Whether it is a super reaction. |
| type | integer | A value of `enums.reactionType`. |
| member | [Member](Member.md)? | The user as a guild member, for reactions added in a guild. |
| emojiName | string | The emoji as used by the reaction methods: the unicode emoji, or `name:id`. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`

## Methods

### Reaction:toString()

Returns `emojiName`.

Returns string

### Reaction:getUsers(query?)

Requests the users who reacted with this emoji.

- `query` table (optional): Discord's fields `type`, `limit` and `after`.

Returns [Iterable](Iterable.md)&lt;[User](User.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Reaction:getMessage()

Returns the message, from the cache or requested.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Reaction:remove()

Removes this reaction.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
