# Discordia 3 (rebuild)

A rebuild of [Discordia](https://github.com/SinisterRectus/Discordia), the Discord API library for Lua on [Luvit](https://luvit.io), based on its `sandbox` branch.

Work in progress: bots can connect, cache guilds, answer messages, handle slash commands, buttons, select menus and modals without extra libraries, and play audio in voice channels with Discord's end-to-end encryption. For a complete library, use Discordia 2.x.

```lua
local discordia = require('discordia')
local client = discordia.Client({
	gatewayIntents = discordia.enums.gatewayIntent.guilds + discordia.enums.gatewayIntent.guildMessages + discordia.enums.gatewayIntent.messageContent,
})

client:on('messageCreate', function(message)
	if message.content == '!ping' then
		message:reply('Pong!')
	end
end)

client:run('BOT_TOKEN')
```

Slash commands and components:

```lua
client:on('ready', function()
	client:setCommands({
		{name = 'ping', description = 'Replies with Pong!'},
	})
end)

client:on('interactionCreate', function(interaction)
	if interaction.commandName == 'ping' then
		interaction:reply({
			content = 'Pong!',
			ephemeral = true,
			components = {{type = 1, components = {{type = 2, style = 1, label = 'Again', custom_id = 'again'}}}},
		})
	elseif interaction.customId == 'again' then
		interaction:update('Pong again!')
	end
end)
```

Messages that use Components V2 (containers, text displays, sections ...) get the `isComponentsV2` flag automatically.

Voice (needs the `guildVoiceStates` intent, which is part of the default intents):

```lua
client:on('messageCreate', function(message)
	if message.content == '!play' then
		local channel = client:getChannel('VOICE_CHANNEL_ID')
		local voice, err = channel:join()
		if not voice then
			return message:reply(err)
		end
		voice:playFFmpeg('song.mp3')
		voice:close()
	end
end)
```

Voice needs three native libraries next to your bot or on the library path:

- [libopus](https://opus-codec.org) as `opus.dll` or `libopus.so` / `libopus.dylib`
- [libsodium](https://libsodium.org) as `sodium.dll` or `libsodium.so` / `libsodium.dylib`
- [libdave](https://github.com/discord/libdave/releases), Discord's library for end-to-end encryption, as `dave.dll`, `libdave.dll` or `libdave.so` / `libdave.dylib`

`playFFmpeg` also needs [FFmpeg](https://ffmpeg.org) on your `PATH`.

## Documentation

[examples/](examples/README.md) has small, complete bots: slash commands, buttons and modals, Components V2, moderation, welcome messages and voice.

The [documentation](docs/README.md) lists every class, property, method and event, with the [enums](docs/Enums.md) and every [REST endpoint](docs/API.md). It is also online with search at [discordia.brilliant-game.de/v3](https://discordia.brilliant-game.de/v3/), together with a short guide.

`types/discordia.lua` describes the library for the [Lua Language Server](https://luals.github.io), which the Lua extension of VS Code and other editors use. It gives completion, docs on hover, typed event callbacks and warnings for typos like `message.contnet` or `client:on('messageCreated', ...)`. Add it to the `.luarc.json` of your bot:

```json
{
  "runtime.version": "LuaJIT",
  "workspace.library": ["deps/discordia/types"],
  "workspace.ignoreDir": ["deps"]
}
```

## Status

- [x] REST client for every endpoint of the Discord API v10, generated from [discord-api-spec](https://github.com/discord/discord-api-spec)
  - rate limit buckets per route and major parameter, global rate limit, retries on 429 and 5xx
  - audit log reasons, file uploads, readable error messages
- [x] Gateway
  - shards with Discord's identify concurrency, resuming on `resume_gateway_url`
  - reconnects when heartbeats are not acknowledged, stops on fatal close codes
  - events: `shardReady`, `shardResumed`, `shardDisconnect`, and `dispatch` with every raw gateway event
- [x] Objects and cache
  - static objects: an object never changes after it is created, every update creates a new one
  - the cache is filled by gateway events only; `get` methods fall back to REST and do not cache the result
  - users, guilds, channels and threads, roles, members, messages, reactions
  - the last 1000 messages are cached (`messageCacheSize` option), so `messageUpdate` and `messageDelete` know the old content
  - `client:setStatus` and `client:setActivity`, kept across reconnects, within Discord's gateway send limit
  - direct messages with `user:send` and `member:send`; avatar and icon URLs
  - voice states, presences, scheduled events, stage instances and soundboard sounds are cached from gateway events
  - `guild:requestMembers` loads members over the gateway, `client.api` calls any REST endpoint directly
  - every gateway event of the Discord API is handled, including bans, invites, typing, pins, threads, polls, auto moderation, audit log entries, entitlements and subscriptions
- [x] Methods on objects, so most bots never need `client.api`
  - guilds: `edit`, `leave`, create channels, roles, emojis, stickers, scheduled events, soundboard sounds and auto moderation rules; bans, invites, webhooks, audit logs, integrations, member search, active threads, prune
  - channels: `edit`, `getMessages`, `getPinnedMessages`, `bulkDelete`, `broadcastTyping`, invites, webhooks, threads, permission overwrites, `follow`, `setVoiceStatus`, `sendSoundboardSound`
  - messages: `pin`, `unpin`, `crosspost`, `createThread`, `endPoll`, `getPollVoters`, `getReactionUsers`
  - members: `edit`, `setNickname`, `timeout`, `removeTimeout`, `setVoiceChannel`, `setMute`, `setDeaf`
  - `member:getPermissions(channel)` computes permissions from roles, channel overwrites, thread parents and timeouts, `Permissions` works with all 52 flags
- [x] Interactions and components, built in, no extra library
  - `interactionCreate` for slash and context menu commands, buttons, select menus, modals and autocomplete
  - `options` and `subcommand` for slash commands, `values` for select menus, `fields` for modals
  - `reply`, `defer`, `update`, `deferUpdate`, `showModal`, `autocomplete`, `editReply`, `deleteReply`, `followUp`
  - `client:setCommands` registers global or guild commands
- [x] Voice
  - voice gateway v8 with buffered resume and reconnects when heartbeats are not acknowledged
  - failed resumes are retried up to 5 times with growing delays; an invalid or timed out session joins the channel again
  - after close code 4014 or 4022 the connection waits 5 seconds for a new voice server, so moving the bot does not end it
  - end-to-end encryption with the DAVE protocol, which Discord requires since March 2026
  - transport encryption with AES-256-GCM, or XChaCha20-Poly1305 when the server's hardware has no AES support
  - `channel:join`, `client:getVoiceConnection`, `playFFmpeg`, `playPCM`, `pause`, `resume`, `stop`, `setBitrate`, `setComplexity`, `close`
  - event: `voiceDisconnect`
  - sending audio only, receiving is not supported yet
- [x] Documentation and Lua Language Server types, generated from the doc blocks in the source

## Development

Install the dependencies into `deps/` once:

```
lit install
```

Run the tests (no login, no network):

```
luvit tests/run.lua
```

The tests also run every bot in `examples/` against a fake Discord and check each request it sends.

Regenerate the endpoints in `libs/client/API.lua` and the enumerations in `libs/enums.lua` from Discord's spec:

```
luvit tools/generate.lua path/to/openapi.json
```

`openapi.json` is [`specs/openapi.json`](https://github.com/discord/discord-api-spec/blob/main/specs/openapi.json) from discord-api-spec. Only the code between the `generated code` markers is replaced.

The docs and types are generated from the `--[=[ ]=]` doc blocks in `libs/`. After changing a doc block, regenerate them:

```
luvit tools/docgen.lua
```

`luvit tools/docgen.lua --check` only reports whether they are up to date. The tests fail when a public class, property, method or event has no doc block, or a doc block has no code.

Doc block format:

```lua
--[=[
@c Name x Base
@d Description of the class.
]=]

--[=[@p name type Description of a property.]=]

--[=[
@m method
@t http
@p param type Description.
@op optional type Description.
@r type
@d Description of the method.
]=]

--[=[
@e eventName
@p arg type
@d Description of the event.
]=]
```

Types are Lua types, class names, `T?` for nil-able, `T[]` for lists and `A|B` for either. `@t http` marks methods that make a REST request and return `nil` and an error message on failure, `@t ws` gateway messages, `@t mem` cache-only methods and `@t static` functions called with a dot.

## License

MIT, see `package.lua`.
