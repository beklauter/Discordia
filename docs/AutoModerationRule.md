# AutoModerationRule

Extends [Container](Container.md)

An auto moderation rule of a guild.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| name | string | The rule's name. |
| creatorId | string | The ID of the user who created it. |
| eventType | integer | A value of `enums.automodEventType`. |
| triggerType | integer | A value of `enums.automodTriggerType`. |
| triggerMetadata | table | The raw trigger settings, like `keyword_filter`. |
| actions | table[] | The raw actions. |
| enabled | boolean | Whether the rule is on. |
| exemptRoles | string[] | The IDs of the roles the rule ignores. |
| exemptChannels | string[] | The IDs of the channels the rule ignores. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### AutoModerationRule:edit(payload, reason?)

Changes the rule. `payload` takes the fields of Discord's Modify Auto Moderation Rule request.

- `payload` table
- `reason` string (optional): Reason shown in the audit log.

Returns [AutoModerationRule](AutoModerationRule.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### AutoModerationRule:delete(reason?)

Deletes the rule.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
