# Entitlement

Extends [Container](Container.md)

Access of a user or guild to a premium offering (SKU) of the bot's application.

## Properties

| Name | Type | Description |
|---|---|---|
| skuId | string | The ID of the SKU. |
| applicationId | string | The ID of the application. |
| userId | string? | The ID of the user. |
| guildId | string? | The ID of the guild. |
| type | integer | A value of `enums.entitlementType`. |
| deleted | boolean | Whether it was deleted. |
| startsAt | string? | When it starts, as an ISO 8601 timestamp. |
| endsAt | string? | When it ends. |
| consumed | boolean? | Whether a consumable entitlement was used up. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Entitlement:consume()

Marks a consumable entitlement as used up.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Entitlement:delete()

Deletes a test entitlement.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
