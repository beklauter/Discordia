# AutoModerationExecution

Extends [Container](Container.md)

An action that an auto moderation rule took, received in the `autoModerationActionExecution` event. It has no ID of its own.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| action | table | The raw action that was taken. |
| ruleId | string | The ID of the rule. |
| ruleTriggerType | integer | A value of `enums.automodTriggerType`. |
| userId | string | The ID of the user who triggered the rule. |
| channelId | string? | The ID of the channel. |
| messageId | string? | The ID of the message. `nil` when the message was blocked. |
| alertSystemMessageId | string? | The ID of the alert message. |
| content | string | The content that triggered the rule. Empty without the `messageContent` intent. |
| matchedKeyword | string? | The keyword that matched. |
| matchedContent | string? | The part of the content that matched. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### AutoModerationExecution:getRule()

Requests the rule.

Returns [AutoModerationRule](AutoModerationRule.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
