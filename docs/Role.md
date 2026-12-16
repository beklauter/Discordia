# Role

Extends [Container](Container.md)

A role in a guild. The @everyone role has the guild's ID.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| name | string | The role's name. |
| color | integer | The color as an RGB integer, 0 for none. |
| hoist | boolean | Whether members are shown apart in the member list. |
| icon | string? | The icon hash. |
| unicodeEmoji | string? | The unicode emoji used as icon. |
| position | integer | The sorting position. |
| permissions | string | The permissions as a decimal string. `getPermissions` returns them as an object. |
| managed | boolean | Whether an integration manages the role. |
| mentionable | boolean | Whether everyone can mention the role. |
| flags | integer | Role flags as a bit field. |
| mention | string | A mention of the role, like `<@&id>`. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Role:getGuild()

Returns the role's guild.

Returns [Guild](Guild.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Role:getPermissions()

Returns the role's permissions.

Returns [Permissions](Permissions.md)

### Role:edit(payload, reason?)

Changes the role. `payload` takes `name`, `permissions`, `color`, `hoist`, `icon`, `unicode_emoji` and `mentionable`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Role](Role.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Role:delete(reason?)

Deletes the role.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
