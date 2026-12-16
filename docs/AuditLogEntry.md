# AuditLogEntry

Extends [Container](Container.md)

An entry of a guild's audit log.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| targetId | string? | The ID of the changed object. |
| changes | table[]? | The changes, each with `key`, `old_value` and `new_value`. |
| userId | string? | The ID of the user who made the change. |
| actionType | integer | A value of `enums.auditLogActionType`. |
| options | table? | Extra information for some action types. |
| reason | string? | The reason given for the change. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`
