# SoundboardSound

Extends [Container](Container.md)

A soundboard sound of a guild, or a default sound.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string? | The ID of the guild. `nil` for default sounds. |
| name | string | The sound's name. |
| volume | number | The volume, from 0 to 1. |
| emojiId | string? | The ID of its custom emoji. |
| emojiName | string? | Its unicode emoji. |
| available | boolean | Whether it can be used, false when boosts ran out. |
| id | string | The ID of the sound. |
| user | [User](User.md)? | The user who uploaded it. |
| url | string | A link to the sound file. |

Inherited from [Container](Container.md): `createdAt`, `client`, `toString()`

## Methods

### SoundboardSound:edit(payload, reason?)

Changes the sound. `payload` takes `name`, `volume`, `emoji_id` and `emoji_name`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [SoundboardSound](SoundboardSound.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### SoundboardSound:delete(reason?)

Deletes the sound.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
