# Subscription

Extends [Container](Container.md)

A user's subscription to SKUs of the bot's application.

## Properties

| Name | Type | Description |
|---|---|---|
| userId | string | The ID of the user. |
| skuIds | string[] | The IDs of the subscribed SKUs. |
| entitlementIds | string[] | The IDs of the granted entitlements. |
| renewalSkuIds | string[]? | The IDs of the SKUs at the next renewal. |
| currentPeriodStart | string | When the current period started, as an ISO 8601 timestamp. |
| currentPeriodEnd | string | When the current period ends. |
| status | integer | 0 active, 1 ending, 2 inactive. |
| canceledAt | string? | When it was canceled. |
| country | string? | The country code of the payment. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`
