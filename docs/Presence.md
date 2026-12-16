# Presence

Extends [Container](Container.md)

The status and activities of a guild member. Its ID is the ID of the user. Needs the `guildPresences` intent.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| status | string | `online`, `idle`, `dnd` or `offline`. |
| activities | table[] | The raw activities, with `name`, `type` and `state`. |
| clientStatus | table | The status per platform: `desktop`, `mobile` and `web`. |
| id | string | The ID of the user. |

Inherited from [Container](Container.md): `createdAt`, `client`, `toString()`

## Methods

### Presence:getMember()

Returns the member.

Returns [Member](Member.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
