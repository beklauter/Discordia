# VoiceState

Extends [Container](Container.md)

A user's connection to a voice channel. Its ID is the ID of the user.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string? | The ID of the guild. |
| channelId | string? | The ID of the voice channel. `nil` once the user left. |
| userId | string | The ID of the user. |
| sessionId | string | The voice session ID. |
| deaf | boolean | Whether the guild deafened the user. |
| mute | boolean | Whether the guild muted the user. |
| selfDeaf | boolean | Whether the user deafened themselves. |
| selfMute | boolean | Whether the user muted themselves. |
| selfStream | boolean? | Whether the user is streaming with Go Live. |
| selfVideo | boolean | Whether the user's camera is on. |
| suppress | boolean | Whether the user cannot speak in a stage channel. |
| requestToSpeakTimestamp | string? | When the user asked to speak in a stage channel. |
| id | string | The ID of the user. |
| member | [Member](Member.md)? | The user as a guild member. |

Inherited from [Container](Container.md): `createdAt`, `client`, `toString()`

## Methods

### VoiceState:getGuild()

Returns the guild.

Returns [Guild](Guild.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### VoiceState:getChannel()

Returns the voice channel. `nil` once the user left.

Returns [Channel](Channel.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
