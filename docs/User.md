# User

Extends [Container](Container.md)

A Discord user.

## Properties

| Name | Type | Description |
|---|---|---|
| username | string | The unique username. |
| globalName | string? | The display name, if the user set one. |
| discriminator | string | `0` for users with a unique username, else the old four-digit tag. |
| avatar | string? | The avatar hash. Use `avatarURL` for a link. |
| banner | string? | The banner hash. |
| accentColor | integer? | The banner color as an RGB integer. |
| bot | boolean? | Whether the user is a bot. |
| system | boolean? | Whether the user is Discord's official system user. |
| name | string | The display name, or the username when there is none. |
| avatarURL | string | A link to the avatar, or to the default avatar. |
| mention | string | A mention of the user, like `<@id>`. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### User:send(payload, files?)

Sends a direct message to the user.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
