# Discordia 3 (rebuild)

A rebuild of [Discordia](https://github.com/SinisterRectus/Discordia), the Discord API library for Lua on [Luvit](https://luvit.io), based on its `sandbox` branch.

Work in progress: bots can connect, cache guilds and answer messages. For a complete library, use Discordia 2.x.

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
  - users, guilds, channels and threads, roles, members, messages
- [ ] Interactions and components: slash commands, buttons, select menus and modals built in, no extra library
- [ ] Voice

## Development

Install the dependencies into `deps/` once:

```
lit install
```

Run the tests (no login, no network):

```
luvit tests/run.lua
```

Regenerate the endpoints in `libs/client/API.lua` and the enumerations in `libs/enums.lua` from Discord's spec:

```
luvit tools/generate.lua path/to/openapi.json
```

`openapi.json` is [`specs/openapi.json`](https://github.com/discord/discord-api-spec/blob/main/specs/openapi.json) from discord-api-spec. Only the code between the `generated code` markers is replaced.

## License

MIT, see `package.lua`.
