# VoiceChannelEffect

Extends [Container](Container.md)

An emoji reaction or soundboard sound someone sent in a voice channel. It has no ID of its own.

## Properties

| Name | Type | Description |
|---|---|---|
| guildId | string | The ID of the guild. |
| channelId | string | The ID of the voice channel. |
| userId | string | The ID of the user who sent it. |
| emoji | table? | The raw emoji. |
| animationType | integer? | 0 premium, 1 basic. |
| animationId | integer? | The ID of the animation. |
| soundId | string \| integer? | The ID of the soundboard sound. |
| soundVolume | number? | The volume of the sound, from 0 to 1. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`
