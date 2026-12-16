# ScheduledEvent

Extends [Container](Container.md)

A scheduled event of a guild.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| channelId | string? | The ID of the stage or voice channel. |
| creatorId | string? | The ID of the user who created it. |
| name | string | The event's name. |
| description | string? | The description. |
| scheduledStartTime | string | When it starts, as an ISO 8601 timestamp. |
| scheduledEndTime | string? | When it ends. |
| privacyLevel | integer | A value of `enums.guildScheduledEventPrivacyLevel`. |
| status | integer | A value of `enums.guildScheduledEventStatus`. |
| entityType | integer | A value of `enums.guildScheduledEventEntityType`. |
| entityId | string? | The ID of the stage instance. |
| entityMetadata | table? | The raw metadata, with the `location` of external events. |
| userCount | integer? | The number of interested users, with `with_user_count`. |
| image | string? | The cover image hash. |
| recurrenceRule | table? | The raw rule for repeating events. |
| creator | [User](User.md)? | The user who created it. |
| imageURL | string? | A link to the cover image. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### ScheduledEvent:edit(payload, reason?)

Changes the event; set `status` to start, end or cancel it. `payload` takes the fields of Discord's Modify Guild Scheduled Event request.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [ScheduledEvent](ScheduledEvent.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### ScheduledEvent:delete(reason?)

Deletes the event.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### ScheduledEvent:getUsers(query?)

Requests the users interested in the event.

- `query` table (optional): Discord's fields `limit`, `with_member`, `before` and `after`.

Returns [Iterable](Iterable.md)&lt;[User](User.md)&gt;?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
