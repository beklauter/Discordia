# Events

Listen with `client:on(name, callback)`, `client:once(name, callback)` or wait with `client:waitFor(name, timeout, predicate)`.

### auditLogEntryCreate(entry)

Emitted when a new audit log entry is added. Needs the View Audit Log permission.

- `entry` [AuditLogEntry](AuditLogEntry.md)

### autoModerationActionExecution(execution)

Emitted when an auto moderation rule acts. Needs the `autoModerationExecution` intent.

- `execution` [AutoModerationExecution](AutoModerationExecution.md)

### autoModerationRuleCreate(rule)

Emitted when an auto moderation rule is created. Needs the `autoModerationConfiguration` intent.

- `rule` [AutoModerationRule](AutoModerationRule.md)

### autoModerationRuleDelete(rule)

Emitted when an auto moderation rule is deleted.

- `rule` [AutoModerationRule](AutoModerationRule.md)

### autoModerationRuleUpdate(rule)

Emitted when an auto moderation rule changes.

- `rule` [AutoModerationRule](AutoModerationRule.md)

### channelCreate(channel)

Emitted when a channel is created.

- `channel` [Channel](Channel.md)

### channelDelete(channel)

Emitted when a channel is deleted.

- `channel` [Channel](Channel.md)

### channelInfo(guildId, channels)

Emitted with the status and start time of a guild's voice channels, after `guild:requestChannelInfo`.

- `guildId` string
- `channels` table[]

### channelUpdate(channel)

Emitted when a channel changes.

- `channel` [Channel](Channel.md)

### commandPermissionsUpdate(id, guildId, permissions)

Emitted when the permissions of one of the bot's commands change in a guild.

- `id` string: The ID of the command, or of the application for all commands.
- `guildId` string
- `permissions` table[]

### dispatch(name, data, shardId)

Emitted for every gateway event before it is handled, with Discord's raw data. Useful for events Discordia does not know yet.

- `name` string: The event name, like `MESSAGE_CREATE`.
- `data` table
- `shardId` integer

### emojisUpdate(guild)

Emitted when a guild's emojis change.

- `guild` [Guild](Guild.md)

### entitlementCreate(entitlement)

Emitted when a user or guild buys or is given an SKU.

- `entitlement` [Entitlement](Entitlement.md)

### entitlementDelete(entitlement)

Emitted when an entitlement is removed.

- `entitlement` [Entitlement](Entitlement.md)

### entitlementUpdate(entitlement)

Emitted when an entitlement changes, like when a subscription renews.

- `entitlement` [Entitlement](Entitlement.md)

### guildAvailable(guild)

Emitted when a guild is loaded after connecting, or is back after an outage.

- `guild` [Guild](Guild.md)

### guildCreate(guild)

Emitted when the bot joins a guild.

- `guild` [Guild](Guild.md)

### guildDelete(guild)

Emitted when the bot leaves or is removed from a guild. Its channels, roles and members are removed from the cache.

- `guild` [Guild](Guild.md)

### guildUnavailable(guild)

Emitted when a guild becomes unavailable because of an outage.

- `guild` [Guild](Guild.md)

### guildUpdate(guild)

Emitted when a guild changes.

- `guild` [Guild](Guild.md)

### integrationCreate(integration)

Emitted when an integration is added.

- `integration` [Integration](Integration.md)

### integrationDelete(integration)

Emitted when an integration is removed. Only `id`, `guildId` and `applicationId` are set.

- `integration` [Integration](Integration.md)

### integrationUpdate(integration)

Emitted when an integration changes.

- `integration` [Integration](Integration.md)

### integrationsUpdate(guildId)

Emitted when a guild's integrations change.

- `guildId` string

### interactionCreate(interaction)

Emitted for slash commands, context menu commands, component clicks, autocomplete and modal submits.

- `interaction` [Interaction](Interaction.md)

### inviteCreate(invite)

Emitted when an invite is created.

- `invite` [Invite](Invite.md)

### inviteDelete(invite)

Emitted when an invite is deleted. Only `code`, `channelId` and `guildId` are set.

- `invite` [Invite](Invite.md)

### memberJoin(member)

Emitted when a user joins a guild. Needs the `guildMembers` intent.

- `member` [Member](Member.md)

### memberLeave(member)

Emitted when a member leaves or is removed. Needs the `guildMembers` intent.

- `member` [Member](Member.md)

### memberUpdate(member)

Emitted when a member changes. Needs the `guildMembers` intent.

- `member` [Member](Member.md)

### messageCreate(message)

Emitted when a message is sent.

- `message` [Message](Message.md)

### messageDelete(message)

Emitted for each deleted message, also for bulk deletes. Uncached messages only have `id`, `channelId` and `guildId`.

- `message` [Message](Message.md)

### messageUpdate(message)

Emitted when a message changes.

- `message` [Message](Message.md)

### pinsUpdate(channel)

Emitted when a message is pinned or unpinned.

- `channel` [Channel](Channel.md)

### pollVoteAdd(userId, channelId, messageId, answerId, guildId)

Emitted when someone votes in a poll. Needs the `guildMessagePolls` or `directMessagePolls` intent.

- `userId` string
- `channelId` string
- `messageId` string
- `answerId` integer
- `guildId` string?: The ID of the guild.

### pollVoteRemove(userId, channelId, messageId, answerId, guildId)

Emitted when someone removes their vote.

- `userId` string
- `channelId` string
- `messageId` string
- `answerId` integer
- `guildId` string?: The ID of the guild.

### presenceUpdate(presence, old)

Emitted when a member's status or activities change. Needs the `guildPresences` intent.

- `presence` [Presence](Presence.md)
- `old` [Presence](Presence.md)?: The previous presence, if the member was not offline.

### rateLimited(opcode, retryAfter, meta)

Emitted when a gateway request, like `requestMembers`, was rate limited.

- `opcode` integer
- `retryAfter` number: Seconds to wait.
- `meta` table

### reactionAdd(reaction)

Emitted when someone reacts to a message.

- `reaction` [Reaction](Reaction.md)

### reactionRemove(reaction)

Emitted when someone removes a reaction.

- `reaction` [Reaction](Reaction.md)

### reactionRemoveAll(reaction)

Emitted when every reaction of a message is removed. The reaction has no emoji or user.

- `reaction` [Reaction](Reaction.md)

### reactionRemoveEmoji(reaction)

Emitted when every reaction of one emoji is removed. The reaction has no user.

- `reaction` [Reaction](Reaction.md)

### ready()

Emitted once, when every shard is connected and every guild is loaded or timed out.

### roleCreate(role)

Emitted when a role is created.

- `role` [Role](Role.md)

### roleDelete(role)

Emitted when a role is deleted.

- `role` [Role](Role.md)

### roleUpdate(role)

Emitted when a role changes.

- `role` [Role](Role.md)

### scheduledEventCreate(event)

Emitted when a scheduled event is created.

- `event` [ScheduledEvent](ScheduledEvent.md)

### scheduledEventDelete(event)

Emitted when a scheduled event is deleted.

- `event` [ScheduledEvent](ScheduledEvent.md)

### scheduledEventUpdate(event)

Emitted when a scheduled event changes, also when it starts or ends.

- `event` [ScheduledEvent](ScheduledEvent.md)

### scheduledEventUserAdd(eventId, userId, guildId)

Emitted when a user is interested in a scheduled event.

- `eventId` string
- `userId` string
- `guildId` string

### scheduledEventUserRemove(eventId, userId, guildId)

Emitted when a user is no longer interested in a scheduled event.

- `eventId` string
- `userId` string
- `guildId` string

### shardDisconnect(shardId, code, reason)

Emitted when a shard's gateway connection closes. The shard reconnects on its own unless the code is fatal.

- `shardId` integer
- `code` integer?
- `reason` string?

### shardReady(shardId)

Emitted when a shard has identified. Its guilds are still loading.

- `shardId` integer

### shardResumed(shardId)

Emitted when a shard resumed its session after a reconnect. Missed events are replayed.

- `shardId` integer

### soundboardSoundCreate(sound)

Emitted when a soundboard sound is added.

- `sound` [SoundboardSound](SoundboardSound.md)

### soundboardSoundDelete(sound)

Emitted when a soundboard sound is deleted.

- `sound` [SoundboardSound](SoundboardSound.md)

### soundboardSoundUpdate(sound)

Emitted when a soundboard sound changes.

- `sound` [SoundboardSound](SoundboardSound.md)

### soundboardSounds(guildId, sounds)

Emitted with a guild's soundboard sounds, after `client:requestSoundboardSounds`.

- `guildId` string
- `sounds` [Iterable](Iterable.md)&lt;[SoundboardSound](SoundboardSound.md)&gt;

### soundboardSoundsUpdate(guildId, sounds)

Emitted when several soundboard sounds of a guild change at once.

- `guildId` string
- `sounds` [Iterable](Iterable.md)&lt;[SoundboardSound](SoundboardSound.md)&gt;

### stageInstanceCreate(stage)

Emitted when a stage goes live.

- `stage` [StageInstance](StageInstance.md)

### stageInstanceDelete(stage)

Emitted when a stage ends.

- `stage` [StageInstance](StageInstance.md)

### stageInstanceUpdate(stage)

Emitted when a stage changes.

- `stage` [StageInstance](StageInstance.md)

### stickersUpdate(guild)

Emitted when a guild's stickers change.

- `guild` [Guild](Guild.md)

### subscriptionCreate(subscription)

Emitted when a user subscribes.

- `subscription` [Subscription](Subscription.md)

### subscriptionDelete(subscription)

Emitted when a subscription is deleted.

- `subscription` [Subscription](Subscription.md)

### subscriptionUpdate(subscription)

Emitted when a subscription changes.

- `subscription` [Subscription](Subscription.md)

### threadCreate(thread)

Emitted when a thread is created, or the bot is added to a private thread.

- `thread` [Channel](Channel.md)

### threadDelete(thread)

Emitted when a thread is deleted.

- `thread` [Channel](Channel.md)

### threadListSync(guildId, threads)

Emitted when the bot gains access to a channel and gets its active threads.

- `guildId` string
- `threads` [Iterable](Iterable.md)&lt;[Channel](Channel.md)&gt;

### threadMemberUpdate(member)

Emitted when the bot's own thread membership changes.

- `member` [ThreadMember](ThreadMember.md)

### threadMembersUpdate(thread, added, removedIds)

Emitted when users join or leave a thread. Needs the `guildMembers` intent for other users.

- `thread` [Channel](Channel.md)
- `added` [Iterable](Iterable.md)&lt;[ThreadMember](ThreadMember.md)&gt;
- `removedIds` string[]

### threadUpdate(thread)

Emitted when a thread changes.

- `thread` [Channel](Channel.md)

### typingStart(userId, channelId, timestamp, guildId)

Emitted when someone starts typing.

- `userId` string
- `channelId` string
- `timestamp` integer: Unix time in seconds.
- `guildId` string?: The ID of the guild.

### userBan(ban)

Emitted when a user is banned.

- `ban` [Ban](Ban.md)

### userUnban(ban)

Emitted when a ban is removed.

- `ban` [Ban](Ban.md)

### userUpdate(user)

Emitted when the bot's user changes.

- `user` [User](User.md)

### voiceChannelEffect(effect)

Emitted when someone sends an emoji reaction or soundboard sound in a voice channel the bot is in.

- `effect` [VoiceChannelEffect](VoiceChannelEffect.md)

### voiceChannelJoin(state)

Emitted when someone joins or moves into a voice channel.

- `state` [VoiceState](VoiceState.md)

### voiceChannelLeave(state)

Emitted when someone leaves or moves out of a voice channel.

- `state` [VoiceState](VoiceState.md): The state in the channel that was left.

### voiceChannelStartTimeUpdate(channelId, startTime, guildId)

Emitted when a voice channel becomes active or empty.

- `channelId` string
- `startTime` integer?: Unix time in seconds, `nil` when the channel is empty.
- `guildId` string

### voiceChannelStatusUpdate(channelId, status, guildId)

Emitted when the status text of a voice channel changes.

- `channelId` string
- `status` string?
- `guildId` string

### voiceDisconnect(guildId, reason)

Emitted when a voice connection closes for good: after `close`, after the bot was moved out or kicked, or when reconnecting failed.

- `guildId` string
- `reason` string

### voiceStateUpdate(state, old)

Emitted when someone joins, leaves or moves between voice channels, or mutes, deafens or streams.

- `state` [VoiceState](VoiceState.md)
- `old` [VoiceState](VoiceState.md)?: The previous state, if the user was in a voice channel.

### webhooksUpdate(channelId, guildId)

Emitted when a channel's webhooks change.

- `channelId` string
- `guildId` string
