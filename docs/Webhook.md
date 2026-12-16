# Webhook

Extends [Container](Container.md)

A webhook of a channel.

## Properties

| Name | Type | Description |
|---|---|---|
| type | integer | A value of `enums.webhookType`. |
| guildId | string? | The ID of the guild. |
| channelId | string? | The ID of the channel. |
| name | string? | The default name. |
| avatar | string? | The default avatar hash. |
| token | string? | The token. Only known to the bot for webhooks it can manage. |
| applicationId | string? | The ID of the application that created it. |
| url | string? | The URL to execute it. |
| user | [User](User.md)? | The user who created it. |
| avatarURL | string? | A link to the avatar. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Webhook:execute(payload, files?)

Sends a message with the webhook. `payload` can also take `username` and `avatar_url`. Needs the webhook's token.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Webhook:edit(payload, reason?)

Changes the webhook. `payload` takes `name`, `avatar` and `channel_id`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Webhook](Webhook.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Webhook:delete(reason?)

Deletes the webhook.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
