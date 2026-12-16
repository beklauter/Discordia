# Examples

Small bots that show Discordia 3. Every file is a whole bot.

| File | Shows |
|---|---|
| [ping.lua](ping.lua) | Message commands, replies, editing and reactions |
| [slash-commands.lua](slash-commands.lua) | Slash commands with options, autocomplete, embeds, `defer` and file uploads |
| [components.lua](components.lua) | Buttons, a select menu and a modal form |
| [components-v2.lua](components-v2.lua) | A profile card made of Components V2 |
| [moderation.lua](moderation.lua) | Kick, ban, timeout and purge, with permissions and audit log reasons |
| [welcome.lua](welcome.lua) | Welcome and goodbye messages |
| [voice.lua](voice.lua) | Playing a file in a voice channel |

## Running one

1. Create an application in the [Developer Portal](https://discord.com/developers/applications), open **Bot** and copy the token.
2. Invite the bot: **OAuth2 → URL Generator**, scopes `bot` and `applications.commands`, and the permissions the example needs.
3. Put the example in your bot folder and install Discordia 3 there:

   ```
   git clone -b v3 https://github.com/beklauter/Discordia deps/discordia
   lit install luvit/coro-http@3.2.4 luvit/coro-websocket@3.1.1 luvit/secure-socket@1.2.5
   ```

4. Give it the token and start it. In PowerShell:

   ```powershell
   $env:DISCORD_TOKEN = "your token"
   luvit ping.lua
   ```

   On Linux and macOS: `DISCORD_TOKEN="your token" luvit ping.lua`

The token stays out of the file, so it cannot end up on GitHub by accident.

## Good to know

- `ping.lua` needs the **Message Content Intent** and `welcome.lua` the **Server Members Intent**. Turn them on in the Developer Portal under **Bot → Privileged Gateway Intents**.
- The slash command examples register their commands on start. If they do not show up in Discord, press Ctrl+R in the Discord app.
- For `moderation.lua`, the bot's role must be above the roles of the members it moderates.
- `voice.lua` needs libopus, libsodium, libdave and FFmpeg (see the [README](../README.md)) and a `song.mp3` next to the bot.
