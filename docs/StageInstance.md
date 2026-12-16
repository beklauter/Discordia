# StageInstance

Extends [Container](Container.md)

A live stage in a stage channel.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| channelId | string | The ID of the stage channel. |
| topic | string | The topic. |
| privacyLevel | integer | A value of `enums.stageInstancesPrivacyLevel`. |
| guildScheduledEventId | string? | The ID of the scheduled event that started it. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### StageInstance:edit(payload, reason?)

Changes the stage. `payload` takes `topic` and `privacy_level`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [StageInstance](StageInstance.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### StageInstance:delete(reason?)

Ends the stage.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
