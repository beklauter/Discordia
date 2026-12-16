# Invite

Extends [Container](Container.md)

An invite to a guild or group DM. Its ID is its code.

## Properties

| Name | Type | Description |
|---|---|---|
| code | string | The invite code. |
| type | integer | A value of `enums.inviteType`. |
| guildId | string? | The ID of the guild. |
| channelId | string? | The ID of the channel. |
| targetType | integer? | A value of `enums.inviteTargetType`, for stream and activity invites. |
| maxAge | integer? | Seconds until the invite expires, 0 for never. |
| maxUses | integer? | The maximum number of uses, 0 for unlimited. |
| temporary | boolean? | Whether members are kicked when they go offline without a role. |
| uses | integer? | How often the invite was used. |
| createdAt | string? | When the invite was created, as an ISO 8601 timestamp. |
| expiresAt | string? | When the invite expires. |
| approximateMemberCount | integer? | The approximate member count, with `with_counts`. |
| approximatePresenceCount | integer? | The approximate online count, with `with_counts`. |
| id | string | The invite code. |
| url | string | The invite link. |
| inviter | [User](User.md)? | The user who created the invite. |
| targetUser | [User](User.md)? | The user whose stream the invite is for. |

Inherited from [Container](Container.md): `client`, `toString()`

## Methods

### Invite:delete(reason?)

Deletes the invite.

- `reason` string (optional): Reason shown in the audit log.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
