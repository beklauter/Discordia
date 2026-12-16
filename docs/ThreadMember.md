# ThreadMember

Extends [Container](Container.md)

A member of a thread. Its ID is the ID of the user.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string? | The ID of the guild. |
| joinTimestamp | string | When the user joined the thread, as an ISO 8601 timestamp. |
| flags | integer | Notification settings as a bit field. |
| id | string | The ID of the user. |
| threadId | string | The ID of the thread. |
| member | [Member](Member.md)? | The user as a guild member, when Discord sends it. |

Inherited from [Container](Container.md): `createdAt`, `client`, `toString()`
