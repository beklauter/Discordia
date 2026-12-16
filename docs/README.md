# Discordia 3 documentation

Generated from the doc blocks in the source by `luvit tools/docgen.lua`.

- [Events](Events.md)
- [Enums](Enums.md)
- [API](API.md): every REST endpoint

## Client

- [Client](Client.md): The bot.

## Discord objects

- [AuditLogEntry](AuditLogEntry.md): An entry of a guild's audit log.
- [AutoModerationExecution](AutoModerationExecution.md): An action that an auto moderation rule took, received in the `autoModerationActionExecution` event.
- [AutoModerationRule](AutoModerationRule.md): An auto moderation rule of a guild.
- [Ban](Ban.md): A ban in a guild.
- [Channel](Channel.md): A guild channel, thread, DM or group DM.
- [Container](Container.md): Base class of every Discord object.
- [Emoji](Emoji.md): A custom emoji of a guild or of the bot's application.
- [Entitlement](Entitlement.md): Access of a user or guild to a premium offering (SKU) of the bot's application.
- [Guild](Guild.md): A Discord server.
- [Integration](Integration.md): An integration of a guild, like a bot, Twitch or YouTube.
- [Interaction](Interaction.md): A slash command, context menu command, component click, autocomplete request or modal submit, received in the `interactionCreate` event.
- [Invite](Invite.md): An invite to a guild or group DM.
- [Member](Member.md): A user in a guild.
- [Message](Message.md): A message in a channel.
- [Presence](Presence.md): The status and activities of a guild member.
- [Reaction](Reaction.md): A reaction that a user added or removed.
- [Role](Role.md): A role in a guild.
- [ScheduledEvent](ScheduledEvent.md): A scheduled event of a guild.
- [SoundboardSound](SoundboardSound.md): A soundboard sound of a guild, or a default sound.
- [StageInstance](StageInstance.md): A live stage in a stage channel.
- [Sticker](Sticker.md): A sticker of a guild or of one of Discord's packs.
- [Subscription](Subscription.md): A user's subscription to SKUs of the bot's application.
- [ThreadMember](ThreadMember.md): A member of a thread.
- [User](User.md): A Discord user.
- [VoiceChannelEffect](VoiceChannelEffect.md): An emoji reaction or soundboard sound someone sent in a voice channel.
- [VoiceState](VoiceState.md): A user's connection to a voice channel.
- [Webhook](Webhook.md): A webhook of a channel.

## Voice

- [VoiceConnection](VoiceConnection.md): A connection to a voice channel, from `channel:join()`.

## Utilities

- [BitArray](BitArray.md): A bit field of any size.
- [Clock](Clock.md): Emits an event when a part of the date changes, checked every second: `sec`, `min`, `hour`, `day`, `month`, `year`, `wday`, `yday` and `isdst`.
- [Color](Color.md): An RGB color, like a role or embed color.
- [Date](Date.md): A point in time with microsecond precision.
- [Emitter](Emitter.md): Calls listeners when an event is emitted.
- [Iterable](Iterable.md): A read-only list of objects.
- [Logger](Logger.md): Writes log lines with date and level to the console and, if set, a file.
- [Mutex](Mutex.md): Lets one coroutine at a time run a piece of code.
- [Permissions](Permissions.md): A set of Discord permissions.
- [Stopwatch](Stopwatch.md): Measures elapsed time with a high-resolution clock.
- [Time](Time.md): A duration, stored in microseconds.
