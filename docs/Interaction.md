# Interaction

Extends [Container](Container.md)

A slash command, context menu command, component click, autocomplete request or modal submit, received in the `interactionCreate` event. Answer it within 3 seconds with `reply`, `defer`, `update`, `deferUpdate`, `showModal` or `autocomplete`; after that, `editReply` and `followUp` work for 15 minutes.

## Properties

| Name | Type | Description |
|---|---|---|
| applicationId | string | The ID of the bot's application. |
| type | integer | A value of `enums.interactionType`. |
| data | table? | The raw interaction data. |
| guildId | string? | The ID of the guild. `nil` in DMs. |
| channelId | string? | The ID of the channel. |
| token | string | The token used to answer. |
| version | integer | Always 1. |
| appPermissions | string | The bot's permissions in the channel, as a decimal string. |
| locale | string? | The user's language, like `en-US`. |
| guildLocale | string? | The guild's language. |
| context | integer? | A value of `enums.interactionContextType`. |
| entitlements | table[] | The raw entitlements of the user and guild. |
| user | [User](User.md) | The user who triggered the interaction. |
| member | [Member](Member.md)? | The user as a guild member. `nil` in DMs. |
| message | [Message](Message.md)? | The message of a clicked component. |
| commandName | string? | The name of the command. |
| subcommand | string? | The subcommand path, like `group sub`. |
| options | table | The option values of the command, by option name, from every subcommand level. |
| focused | string? | The name of the option the user is typing in, for autocomplete. |
| customId | string? | The custom ID of the clicked component or submitted modal. |
| values | string[]? | The selected values of a select menu. |
| fields | table | The values of a submitted modal, by custom ID. Select menus inside the modal give a list. |
| targetId | string? | The ID of the user or message of a context menu command. |
| resolved | table? | The raw users, members, roles, channels, messages and attachments of the options. |

Inherited from [Container](Container.md): `id`, `createdAt`, `client`, `toString()`

## Methods

### Interaction:reply(payload, files?)

Answers with a message.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Interaction:defer(ephemeral?)

Answers with "thinking…" to send the message later with `editReply`.

- `ephemeral` boolean (optional): Make the later message ephemeral.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Interaction:update(payload, files?)

Answers a component click by changing the component's message.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Interaction:deferUpdate()

Answers a component click without changing the message yet.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Interaction:showModal(modal)

Answers with a modal. `modal` takes `custom_id`, `title` and `components`.

- `modal` table

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Interaction:autocomplete(choices)

Answers an autocomplete request with up to 25 choices of `{name, value}`.

- `choices` table[]

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Interaction:editReply(payload, files?)

Changes the first answer message.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Interaction:deleteReply()

Deletes the first answer message.

Returns boolean, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*

### Interaction:followUp(payload, files?)

Sends another message after the first answer.

- `payload` string \| table: Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
- `files` table (optional): A list of `{name, content}` pairs to upload.

Returns [Message](Message.md)?, string?

*Makes a REST request. Returns `nil` and an error message when the request fails.*
