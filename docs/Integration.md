# Integration

Extends [Container](Container.md)

An integration of a guild, like a bot, Twitch or YouTube.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| name | string | The integration's name. |
| type | string | `twitch`, `youtube`, `discord` or `guild_subscription`. |
| enabled | boolean | Whether it is on. |
| syncing | boolean? | Whether it is syncing. |
| roleId | string? | The ID of the role for subscribers. |
| enableEmoticons | boolean? | Whether Twitch emoticons are synced. |
| expireBehavior | integer? | A value of `enums.integrationExpireBehaviorType`. |
| expireGracePeriod | integer? | Days before an expired subscriber is removed. |
| account | table | The raw account, with `id` and `name`. |
| syncedAt | string? | When it was last synced. |
| subscriberCount | integer? | The number of subscribers. |
| revoked | boolean? | Whether it was revoked. |
| application | table? | The raw application of a bot integration. |
| applicationId | string? | The ID of the application, in integration events. |
| scopes | string[]? | The OAuth2 scopes the application was given. |
| user | [User](User.md)? | The user who added the integration. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Integration:delete(reason?)

Removes the integration, and kicks its bot.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
