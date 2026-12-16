# Sticker

Extends [Container](Container.md)

A sticker of a guild or of one of Discord's packs.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string? | The ID of the guild. `nil` for standard stickers. |
| packId | string? | The ID of the pack of a standard sticker. |
| name | string | The sticker's name. |
| description | string? | The description. |
| tags | string | The autocomplete tags, separated by commas. |
| type | integer | A value of `enums.stickerType`. |
| formatType | integer | A value of `enums.stickerFormatType`. |
| available | boolean? | Whether it can be used, false when boosts ran out. |
| sortValue | integer? | The position in its pack. |
| user | [User](User.md)? | The user who uploaded it. |
| url | string | A link to the image. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Sticker:edit(payload, reason?)

Changes the sticker. `payload` takes `name`, `description` and `tags`.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [Sticker](Sticker.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Sticker:delete(reason?)

Deletes the sticker.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
