# Discordia 3 (rebuild)

A rebuild of [Discordia](https://github.com/SinisterRectus/Discordia), the Discord API library for Lua on [Luvit](https://luvit.io), based on its `sandbox` branch.

Work in progress: bots can connect and receive raw gateway events, but there are no objects or cache yet. For a working library, use Discordia 2.x.

## Status

- [x] REST client for every endpoint of the Discord API v10, generated from [discord-api-spec](https://github.com/discord/discord-api-spec)
  - rate limit buckets per route and major parameter, global rate limit, retries on 429 and 5xx
  - audit log reasons, file uploads, readable error messages
- [x] Gateway
  - shards with Discord's identify concurrency, resuming on `resume_gateway_url`
  - reconnects when heartbeats are not acknowledged, stops on fatal close codes
  - events: `shardReady`, `shardResumed`, `shardDisconnect`, and `dispatch` with every raw gateway event
- [ ] Objects and cache
- [ ] Interactions and components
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
