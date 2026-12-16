# Ban

Extends [Container](Container.md)

A ban in a guild. Its ID is the ID of the banned user.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| reason | string? | The reason of the ban. |
| id | string | The ID of the banned user. |
| user | [User](User.md) | The banned user. |

Inherited from [Container](Container.md): `createdAt`, `client`, `toString()`

## Methods

### Ban:delete(reason?)

Removes the ban.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
