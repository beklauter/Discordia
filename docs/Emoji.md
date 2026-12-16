# Emoji

Extends [Container](Container.md)

A custom emoji of a guild or of the bot's application.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string? | The ID of the guild. `nil` for application emojis. |
| name | string | The emoji's name. |
| roles | string[]? | The IDs of the roles allowed to use it. |
| requireColons | boolean? | Whether it needs colons around its name. |
| managed | boolean? | Whether an integration manages it. |
| animated | boolean? | Whether it is animated. |
| available | boolean? | Whether it can be used, false when boosts ran out. |
| user | [User](User.md)? | The user who uploaded it. |
| mention | string | The emoji as used in a message, like `<:name:id>`. |
| url | string | A link to the image. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Emoji:edit(payload, reason?)

Changes the emoji. `payload` takes `name` and, for guild emojis, `roles`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Emoji](Emoji.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Emoji:delete(reason?)

Deletes the emoji.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
