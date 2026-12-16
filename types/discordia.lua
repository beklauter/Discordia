---@meta discordia

---@class discordia
---@field BitArray discordia.BitArray
---@field Client discordia.Client
---@field Clock discordia.Clock
---@field Color discordia.Color
---@field Date discordia.Date
---@field Emitter discordia.Emitter
---@field Logger discordia.Logger
---@field Mutex discordia.Mutex
---@field Permissions discordia.Permissions
---@field Stopwatch discordia.Stopwatch
---@field Time discordia.Time
---@field enums discordia.enums
---@field class fun(name: string, base?: table): table, table, table
local discordia = {}

---The bot. It connects to Discord, keeps the cache up to date and emits the [events](Events.md). Options: `tokenPrefix` (default `'Bot '`), `logLevel` (default `enums.logLevel.info`), `gatewayIntents` (default: every intent that is not privileged), `shardCount` (default: what Discord recommends) and `messageCacheSize` (default `1000`).
---@class discordia.Client: discordia.Emitter
---@field api discordia.API The REST client, with a method for every Discord endpoint. See the [API](API.md) page.
---@field user discordia.User? The bot's user. Set when the first shard is ready.
---@overload fun(options?: table): discordia.Client
local Client = {}

---Logs in and connects every shard. Returns at once; the `ready` event tells when every guild is loaded.
---@param token string The bot token from the Developer Portal.
function Client:run(token) end

---Disconnects every shard.
function Client:stop() end

---Returns a guild from the cache, or requests it when it is not cached.
---@param id string
---@return discordia.Guild?
---@return string? err
function Client:getGuild(id) end

---Returns every cached guild.
---@return discordia.Iterable<discordia.Guild>
function Client:getGuilds() end

---Returns a channel or thread from the cache, or requests it when it is not cached.
---@param id string
---@return discordia.Channel?
---@return string? err
function Client:getChannel(id) end

---Returns a user from the cache, or requests it when it is not cached.
---@param id string
---@return discordia.User?
---@return string? err
function Client:getUser(id) end

---Returns a message from the message cache, or requests it when it is not cached.
---@param channelId string
---@param id string
---@return discordia.Message?
---@return string? err
function Client:getMessage(channelId, id) end

---Returns a guild member from the cache, or requests it when it is not cached.
---@param guildId string
---@param userId string
---@return discordia.Member?
---@return string? err
function Client:getMember(guildId, userId) end

---Sets the bot's status on every shard. It is kept across reconnects.
---@param status string `online`, `idle`, `dnd` or `invisible`.
function Client:setStatus(status) end

---Sets the bot's activity on every shard. A string becomes a "Playing" activity, a table takes Discord's activity fields (`name`, `type`, `state`, `url`). Call it without an argument to remove the activity.
---@param activity? string|table
function Client:setActivity(activity) end

---Replaces the bot's slash and context menu commands, globally or in one guild. `commands` is a list of Discord application command objects. Returns the registered commands.
---@param commands table
---@param guildId? string Register the commands in this guild only.
---@return table?
---@return string? err
function Client:setCommands(commands, guildId) end

---Changes the bot's user: `username`, `avatar` or `banner` (images as data URIs).
---@param payload table
---@return discordia.User?
---@return string? err
function Client:editProfile(payload) end

---Requests an invite by its code.
---@param code string
---@param query? table Discord's query parameters, like `with_counts = true`.
---@return discordia.Invite?
---@return string? err
function Client:getInvite(code, query) end

---Requests a webhook. With its token, the bot does not need the Manage Webhooks permission.
---@param id string
---@param token? string
---@return discordia.Webhook?
---@return string? err
function Client:getWebhook(id, token) end

---Requests a sticker, including the standard stickers of Discord's packs.
---@param id string
---@return discordia.Sticker?
---@return string? err
function Client:getSticker(id) end

---Requests the entitlements of the bot's application.
---@param query? table Discord's filters, like `user_id` or `guild_id`.
---@return discordia.Iterable<discordia.Entitlement>?
---@return string? err
function Client:getEntitlements(query) end

---Requests the emojis owned by the bot's application.
---@return discordia.Iterable<discordia.Emoji>?
---@return string? err
function Client:getApplicationEmojis() end

---Uploads an emoji to the bot's application. `payload` takes `name` and `image` (a data URI).
---@param payload table
---@return discordia.Emoji?
---@return string? err
function Client:createApplicationEmoji(payload) end

---Asks Discord for the soundboard sounds of these guilds. They arrive in `soundboardSounds` events.
---@param guildIds string[]
function Client:requestSoundboardSounds(guildIds) end

---Returns the voice connection in a guild, if there is one.
---@param guildId string
---@return discordia.VoiceConnection?
function Client:getVoiceConnection(guildId) end

---Writes a message to the client's logger if `level` is at or below the `logLevel` option. Extra arguments are formatted into `message` with `string.format`.
---@param level string|integer A name or value of `enums.logLevel`.
---@param message string
---@param ... any
function Client:log(level, message, ...) end

---Emitted when a new audit log entry is added. Needs the View Audit Log permission.
---@param event "auditLogEntryCreate"
---@param callback fun(entry: discordia.AuditLogEntry): any
---@return function
function Client:on(event, callback) end

---Emitted when a new audit log entry is added. Needs the View Audit Log permission.
---@param event "auditLogEntryCreate"
---@param callback fun(entry: discordia.AuditLogEntry): any
---@return function
function Client:once(event, callback) end

---Emitted when a new audit log entry is added. Needs the View Audit Log permission.
---@param event "auditLogEntryCreate"
---@param timeout? number
---@param predicate? fun(entry: discordia.AuditLogEntry): boolean
---@return boolean success
---@return discordia.AuditLogEntry entry
function Client:waitFor(event, timeout, predicate) end

---Emitted when an auto moderation rule acts. Needs the `autoModerationExecution` intent.
---@param event "autoModerationActionExecution"
---@param callback fun(execution: discordia.AutoModerationExecution): any
---@return function
function Client:on(event, callback) end

---Emitted when an auto moderation rule acts. Needs the `autoModerationExecution` intent.
---@param event "autoModerationActionExecution"
---@param callback fun(execution: discordia.AutoModerationExecution): any
---@return function
function Client:once(event, callback) end

---Emitted when an auto moderation rule acts. Needs the `autoModerationExecution` intent.
---@param event "autoModerationActionExecution"
---@param timeout? number
---@param predicate? fun(execution: discordia.AutoModerationExecution): boolean
---@return boolean success
---@return discordia.AutoModerationExecution execution
function Client:waitFor(event, timeout, predicate) end

---Emitted when an auto moderation rule is created. Needs the `autoModerationConfiguration` intent.
---@param event "autoModerationRuleCreate"
---@param callback fun(rule: discordia.AutoModerationRule): any
---@return function
function Client:on(event, callback) end

---Emitted when an auto moderation rule is created. Needs the `autoModerationConfiguration` intent.
---@param event "autoModerationRuleCreate"
---@param callback fun(rule: discordia.AutoModerationRule): any
---@return function
function Client:once(event, callback) end

---Emitted when an auto moderation rule is created. Needs the `autoModerationConfiguration` intent.
---@param event "autoModerationRuleCreate"
---@param timeout? number
---@param predicate? fun(rule: discordia.AutoModerationRule): boolean
---@return boolean success
---@return discordia.AutoModerationRule rule
function Client:waitFor(event, timeout, predicate) end

---Emitted when an auto moderation rule is deleted.
---@param event "autoModerationRuleDelete"
---@param callback fun(rule: discordia.AutoModerationRule): any
---@return function
function Client:on(event, callback) end

---Emitted when an auto moderation rule is deleted.
---@param event "autoModerationRuleDelete"
---@param callback fun(rule: discordia.AutoModerationRule): any
---@return function
function Client:once(event, callback) end

---Emitted when an auto moderation rule is deleted.
---@param event "autoModerationRuleDelete"
---@param timeout? number
---@param predicate? fun(rule: discordia.AutoModerationRule): boolean
---@return boolean success
---@return discordia.AutoModerationRule rule
function Client:waitFor(event, timeout, predicate) end

---Emitted when an auto moderation rule changes.
---@param event "autoModerationRuleUpdate"
---@param callback fun(rule: discordia.AutoModerationRule): any
---@return function
function Client:on(event, callback) end

---Emitted when an auto moderation rule changes.
---@param event "autoModerationRuleUpdate"
---@param callback fun(rule: discordia.AutoModerationRule): any
---@return function
function Client:once(event, callback) end

---Emitted when an auto moderation rule changes.
---@param event "autoModerationRuleUpdate"
---@param timeout? number
---@param predicate? fun(rule: discordia.AutoModerationRule): boolean
---@return boolean success
---@return discordia.AutoModerationRule rule
function Client:waitFor(event, timeout, predicate) end

---Emitted when a channel is created.
---@param event "channelCreate"
---@param callback fun(channel: discordia.Channel): any
---@return function
function Client:on(event, callback) end

---Emitted when a channel is created.
---@param event "channelCreate"
---@param callback fun(channel: discordia.Channel): any
---@return function
function Client:once(event, callback) end

---Emitted when a channel is created.
---@param event "channelCreate"
---@param timeout? number
---@param predicate? fun(channel: discordia.Channel): boolean
---@return boolean success
---@return discordia.Channel channel
function Client:waitFor(event, timeout, predicate) end

---Emitted when a channel is deleted.
---@param event "channelDelete"
---@param callback fun(channel: discordia.Channel): any
---@return function
function Client:on(event, callback) end

---Emitted when a channel is deleted.
---@param event "channelDelete"
---@param callback fun(channel: discordia.Channel): any
---@return function
function Client:once(event, callback) end

---Emitted when a channel is deleted.
---@param event "channelDelete"
---@param timeout? number
---@param predicate? fun(channel: discordia.Channel): boolean
---@return boolean success
---@return discordia.Channel channel
function Client:waitFor(event, timeout, predicate) end

---Emitted with the status and start time of a guild's voice channels, after `guild:requestChannelInfo`.
---@param event "channelInfo"
---@param callback fun(guildId: string, channels: table[]): any
---@return function
function Client:on(event, callback) end

---Emitted with the status and start time of a guild's voice channels, after `guild:requestChannelInfo`.
---@param event "channelInfo"
---@param callback fun(guildId: string, channels: table[]): any
---@return function
function Client:once(event, callback) end

---Emitted with the status and start time of a guild's voice channels, after `guild:requestChannelInfo`.
---@param event "channelInfo"
---@param timeout? number
---@param predicate? fun(guildId: string, channels: table[]): boolean
---@return boolean success
---@return string guildId
---@return table[] channels
function Client:waitFor(event, timeout, predicate) end

---Emitted when a channel changes.
---@param event "channelUpdate"
---@param callback fun(channel: discordia.Channel): any
---@return function
function Client:on(event, callback) end

---Emitted when a channel changes.
---@param event "channelUpdate"
---@param callback fun(channel: discordia.Channel): any
---@return function
function Client:once(event, callback) end

---Emitted when a channel changes.
---@param event "channelUpdate"
---@param timeout? number
---@param predicate? fun(channel: discordia.Channel): boolean
---@return boolean success
---@return discordia.Channel channel
function Client:waitFor(event, timeout, predicate) end

---Emitted when the permissions of one of the bot's commands change in a guild.
---@param event "commandPermissionsUpdate"
---@param callback fun(id: string, guildId: string, permissions: table[]): any
---@return function
function Client:on(event, callback) end

---Emitted when the permissions of one of the bot's commands change in a guild.
---@param event "commandPermissionsUpdate"
---@param callback fun(id: string, guildId: string, permissions: table[]): any
---@return function
function Client:once(event, callback) end

---Emitted when the permissions of one of the bot's commands change in a guild.
---@param event "commandPermissionsUpdate"
---@param timeout? number
---@param predicate? fun(id: string, guildId: string, permissions: table[]): boolean
---@return boolean success
---@return string id
---@return string guildId
---@return table[] permissions
function Client:waitFor(event, timeout, predicate) end

---Emitted for every gateway event before it is handled, with Discord's raw data. Useful for events Discordia does not know yet.
---@param event "dispatch"
---@param callback fun(name: string, data: table, shardId: integer): any
---@return function
function Client:on(event, callback) end

---Emitted for every gateway event before it is handled, with Discord's raw data. Useful for events Discordia does not know yet.
---@param event "dispatch"
---@param callback fun(name: string, data: table, shardId: integer): any
---@return function
function Client:once(event, callback) end

---Emitted for every gateway event before it is handled, with Discord's raw data. Useful for events Discordia does not know yet.
---@param event "dispatch"
---@param timeout? number
---@param predicate? fun(name: string, data: table, shardId: integer): boolean
---@return boolean success
---@return string name
---@return table data
---@return integer shardId
function Client:waitFor(event, timeout, predicate) end

---Emitted when a guild's emojis change.
---@param event "emojisUpdate"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:on(event, callback) end

---Emitted when a guild's emojis change.
---@param event "emojisUpdate"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:once(event, callback) end

---Emitted when a guild's emojis change.
---@param event "emojisUpdate"
---@param timeout? number
---@param predicate? fun(guild: discordia.Guild): boolean
---@return boolean success
---@return discordia.Guild guild
function Client:waitFor(event, timeout, predicate) end

---Emitted when a user or guild buys or is given an SKU.
---@param event "entitlementCreate"
---@param callback fun(entitlement: discordia.Entitlement): any
---@return function
function Client:on(event, callback) end

---Emitted when a user or guild buys or is given an SKU.
---@param event "entitlementCreate"
---@param callback fun(entitlement: discordia.Entitlement): any
---@return function
function Client:once(event, callback) end

---Emitted when a user or guild buys or is given an SKU.
---@param event "entitlementCreate"
---@param timeout? number
---@param predicate? fun(entitlement: discordia.Entitlement): boolean
---@return boolean success
---@return discordia.Entitlement entitlement
function Client:waitFor(event, timeout, predicate) end

---Emitted when an entitlement is removed.
---@param event "entitlementDelete"
---@param callback fun(entitlement: discordia.Entitlement): any
---@return function
function Client:on(event, callback) end

---Emitted when an entitlement is removed.
---@param event "entitlementDelete"
---@param callback fun(entitlement: discordia.Entitlement): any
---@return function
function Client:once(event, callback) end

---Emitted when an entitlement is removed.
---@param event "entitlementDelete"
---@param timeout? number
---@param predicate? fun(entitlement: discordia.Entitlement): boolean
---@return boolean success
---@return discordia.Entitlement entitlement
function Client:waitFor(event, timeout, predicate) end

---Emitted when an entitlement changes, like when a subscription renews.
---@param event "entitlementUpdate"
---@param callback fun(entitlement: discordia.Entitlement): any
---@return function
function Client:on(event, callback) end

---Emitted when an entitlement changes, like when a subscription renews.
---@param event "entitlementUpdate"
---@param callback fun(entitlement: discordia.Entitlement): any
---@return function
function Client:once(event, callback) end

---Emitted when an entitlement changes, like when a subscription renews.
---@param event "entitlementUpdate"
---@param timeout? number
---@param predicate? fun(entitlement: discordia.Entitlement): boolean
---@return boolean success
---@return discordia.Entitlement entitlement
function Client:waitFor(event, timeout, predicate) end

---Emitted when a guild is loaded after connecting, or is back after an outage.
---@param event "guildAvailable"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:on(event, callback) end

---Emitted when a guild is loaded after connecting, or is back after an outage.
---@param event "guildAvailable"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:once(event, callback) end

---Emitted when a guild is loaded after connecting, or is back after an outage.
---@param event "guildAvailable"
---@param timeout? number
---@param predicate? fun(guild: discordia.Guild): boolean
---@return boolean success
---@return discordia.Guild guild
function Client:waitFor(event, timeout, predicate) end

---Emitted when the bot joins a guild.
---@param event "guildCreate"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:on(event, callback) end

---Emitted when the bot joins a guild.
---@param event "guildCreate"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:once(event, callback) end

---Emitted when the bot joins a guild.
---@param event "guildCreate"
---@param timeout? number
---@param predicate? fun(guild: discordia.Guild): boolean
---@return boolean success
---@return discordia.Guild guild
function Client:waitFor(event, timeout, predicate) end

---Emitted when the bot leaves or is removed from a guild. Its channels, roles and members are removed from the cache.
---@param event "guildDelete"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:on(event, callback) end

---Emitted when the bot leaves or is removed from a guild. Its channels, roles and members are removed from the cache.
---@param event "guildDelete"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:once(event, callback) end

---Emitted when the bot leaves or is removed from a guild. Its channels, roles and members are removed from the cache.
---@param event "guildDelete"
---@param timeout? number
---@param predicate? fun(guild: discordia.Guild): boolean
---@return boolean success
---@return discordia.Guild guild
function Client:waitFor(event, timeout, predicate) end

---Emitted when a guild becomes unavailable because of an outage.
---@param event "guildUnavailable"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:on(event, callback) end

---Emitted when a guild becomes unavailable because of an outage.
---@param event "guildUnavailable"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:once(event, callback) end

---Emitted when a guild becomes unavailable because of an outage.
---@param event "guildUnavailable"
---@param timeout? number
---@param predicate? fun(guild: discordia.Guild): boolean
---@return boolean success
---@return discordia.Guild guild
function Client:waitFor(event, timeout, predicate) end

---Emitted when a guild changes.
---@param event "guildUpdate"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:on(event, callback) end

---Emitted when a guild changes.
---@param event "guildUpdate"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:once(event, callback) end

---Emitted when a guild changes.
---@param event "guildUpdate"
---@param timeout? number
---@param predicate? fun(guild: discordia.Guild): boolean
---@return boolean success
---@return discordia.Guild guild
function Client:waitFor(event, timeout, predicate) end

---Emitted when an integration is added.
---@param event "integrationCreate"
---@param callback fun(integration: discordia.Integration): any
---@return function
function Client:on(event, callback) end

---Emitted when an integration is added.
---@param event "integrationCreate"
---@param callback fun(integration: discordia.Integration): any
---@return function
function Client:once(event, callback) end

---Emitted when an integration is added.
---@param event "integrationCreate"
---@param timeout? number
---@param predicate? fun(integration: discordia.Integration): boolean
---@return boolean success
---@return discordia.Integration integration
function Client:waitFor(event, timeout, predicate) end

---Emitted when an integration is removed. Only `id`, `guildId` and `applicationId` are set.
---@param event "integrationDelete"
---@param callback fun(integration: discordia.Integration): any
---@return function
function Client:on(event, callback) end

---Emitted when an integration is removed. Only `id`, `guildId` and `applicationId` are set.
---@param event "integrationDelete"
---@param callback fun(integration: discordia.Integration): any
---@return function
function Client:once(event, callback) end

---Emitted when an integration is removed. Only `id`, `guildId` and `applicationId` are set.
---@param event "integrationDelete"
---@param timeout? number
---@param predicate? fun(integration: discordia.Integration): boolean
---@return boolean success
---@return discordia.Integration integration
function Client:waitFor(event, timeout, predicate) end

---Emitted when an integration changes.
---@param event "integrationUpdate"
---@param callback fun(integration: discordia.Integration): any
---@return function
function Client:on(event, callback) end

---Emitted when an integration changes.
---@param event "integrationUpdate"
---@param callback fun(integration: discordia.Integration): any
---@return function
function Client:once(event, callback) end

---Emitted when an integration changes.
---@param event "integrationUpdate"
---@param timeout? number
---@param predicate? fun(integration: discordia.Integration): boolean
---@return boolean success
---@return discordia.Integration integration
function Client:waitFor(event, timeout, predicate) end

---Emitted when a guild's integrations change.
---@param event "integrationsUpdate"
---@param callback fun(guildId: string): any
---@return function
function Client:on(event, callback) end

---Emitted when a guild's integrations change.
---@param event "integrationsUpdate"
---@param callback fun(guildId: string): any
---@return function
function Client:once(event, callback) end

---Emitted when a guild's integrations change.
---@param event "integrationsUpdate"
---@param timeout? number
---@param predicate? fun(guildId: string): boolean
---@return boolean success
---@return string guildId
function Client:waitFor(event, timeout, predicate) end

---Emitted for slash commands, context menu commands, component clicks, autocomplete and modal submits.
---@param event "interactionCreate"
---@param callback fun(interaction: discordia.Interaction): any
---@return function
function Client:on(event, callback) end

---Emitted for slash commands, context menu commands, component clicks, autocomplete and modal submits.
---@param event "interactionCreate"
---@param callback fun(interaction: discordia.Interaction): any
---@return function
function Client:once(event, callback) end

---Emitted for slash commands, context menu commands, component clicks, autocomplete and modal submits.
---@param event "interactionCreate"
---@param timeout? number
---@param predicate? fun(interaction: discordia.Interaction): boolean
---@return boolean success
---@return discordia.Interaction interaction
function Client:waitFor(event, timeout, predicate) end

---Emitted when an invite is created.
---@param event "inviteCreate"
---@param callback fun(invite: discordia.Invite): any
---@return function
function Client:on(event, callback) end

---Emitted when an invite is created.
---@param event "inviteCreate"
---@param callback fun(invite: discordia.Invite): any
---@return function
function Client:once(event, callback) end

---Emitted when an invite is created.
---@param event "inviteCreate"
---@param timeout? number
---@param predicate? fun(invite: discordia.Invite): boolean
---@return boolean success
---@return discordia.Invite invite
function Client:waitFor(event, timeout, predicate) end

---Emitted when an invite is deleted. Only `code`, `channelId` and `guildId` are set.
---@param event "inviteDelete"
---@param callback fun(invite: discordia.Invite): any
---@return function
function Client:on(event, callback) end

---Emitted when an invite is deleted. Only `code`, `channelId` and `guildId` are set.
---@param event "inviteDelete"
---@param callback fun(invite: discordia.Invite): any
---@return function
function Client:once(event, callback) end

---Emitted when an invite is deleted. Only `code`, `channelId` and `guildId` are set.
---@param event "inviteDelete"
---@param timeout? number
---@param predicate? fun(invite: discordia.Invite): boolean
---@return boolean success
---@return discordia.Invite invite
function Client:waitFor(event, timeout, predicate) end

---Emitted when a user joins a guild. Needs the `guildMembers` intent.
---@param event "memberJoin"
---@param callback fun(member: discordia.Member): any
---@return function
function Client:on(event, callback) end

---Emitted when a user joins a guild. Needs the `guildMembers` intent.
---@param event "memberJoin"
---@param callback fun(member: discordia.Member): any
---@return function
function Client:once(event, callback) end

---Emitted when a user joins a guild. Needs the `guildMembers` intent.
---@param event "memberJoin"
---@param timeout? number
---@param predicate? fun(member: discordia.Member): boolean
---@return boolean success
---@return discordia.Member member
function Client:waitFor(event, timeout, predicate) end

---Emitted when a member leaves or is removed. Needs the `guildMembers` intent.
---@param event "memberLeave"
---@param callback fun(member: discordia.Member): any
---@return function
function Client:on(event, callback) end

---Emitted when a member leaves or is removed. Needs the `guildMembers` intent.
---@param event "memberLeave"
---@param callback fun(member: discordia.Member): any
---@return function
function Client:once(event, callback) end

---Emitted when a member leaves or is removed. Needs the `guildMembers` intent.
---@param event "memberLeave"
---@param timeout? number
---@param predicate? fun(member: discordia.Member): boolean
---@return boolean success
---@return discordia.Member member
function Client:waitFor(event, timeout, predicate) end

---Emitted when a member changes. Needs the `guildMembers` intent.
---@param event "memberUpdate"
---@param callback fun(member: discordia.Member): any
---@return function
function Client:on(event, callback) end

---Emitted when a member changes. Needs the `guildMembers` intent.
---@param event "memberUpdate"
---@param callback fun(member: discordia.Member): any
---@return function
function Client:once(event, callback) end

---Emitted when a member changes. Needs the `guildMembers` intent.
---@param event "memberUpdate"
---@param timeout? number
---@param predicate? fun(member: discordia.Member): boolean
---@return boolean success
---@return discordia.Member member
function Client:waitFor(event, timeout, predicate) end

---Emitted when a message is sent.
---@param event "messageCreate"
---@param callback fun(message: discordia.Message): any
---@return function
function Client:on(event, callback) end

---Emitted when a message is sent.
---@param event "messageCreate"
---@param callback fun(message: discordia.Message): any
---@return function
function Client:once(event, callback) end

---Emitted when a message is sent.
---@param event "messageCreate"
---@param timeout? number
---@param predicate? fun(message: discordia.Message): boolean
---@return boolean success
---@return discordia.Message message
function Client:waitFor(event, timeout, predicate) end

---Emitted for each deleted message, also for bulk deletes. Uncached messages only have `id`, `channelId` and `guildId`.
---@param event "messageDelete"
---@param callback fun(message: discordia.Message): any
---@return function
function Client:on(event, callback) end

---Emitted for each deleted message, also for bulk deletes. Uncached messages only have `id`, `channelId` and `guildId`.
---@param event "messageDelete"
---@param callback fun(message: discordia.Message): any
---@return function
function Client:once(event, callback) end

---Emitted for each deleted message, also for bulk deletes. Uncached messages only have `id`, `channelId` and `guildId`.
---@param event "messageDelete"
---@param timeout? number
---@param predicate? fun(message: discordia.Message): boolean
---@return boolean success
---@return discordia.Message message
function Client:waitFor(event, timeout, predicate) end

---Emitted when a message changes.
---@param event "messageUpdate"
---@param callback fun(message: discordia.Message): any
---@return function
function Client:on(event, callback) end

---Emitted when a message changes.
---@param event "messageUpdate"
---@param callback fun(message: discordia.Message): any
---@return function
function Client:once(event, callback) end

---Emitted when a message changes.
---@param event "messageUpdate"
---@param timeout? number
---@param predicate? fun(message: discordia.Message): boolean
---@return boolean success
---@return discordia.Message message
function Client:waitFor(event, timeout, predicate) end

---Emitted when a message is pinned or unpinned.
---@param event "pinsUpdate"
---@param callback fun(channel: discordia.Channel): any
---@return function
function Client:on(event, callback) end

---Emitted when a message is pinned or unpinned.
---@param event "pinsUpdate"
---@param callback fun(channel: discordia.Channel): any
---@return function
function Client:once(event, callback) end

---Emitted when a message is pinned or unpinned.
---@param event "pinsUpdate"
---@param timeout? number
---@param predicate? fun(channel: discordia.Channel): boolean
---@return boolean success
---@return discordia.Channel channel
function Client:waitFor(event, timeout, predicate) end

---Emitted when someone votes in a poll. Needs the `guildMessagePolls` or `directMessagePolls` intent.
---@param event "pollVoteAdd"
---@param callback fun(userId: string, channelId: string, messageId: string, answerId: integer, guildId: string?): any
---@return function
function Client:on(event, callback) end

---Emitted when someone votes in a poll. Needs the `guildMessagePolls` or `directMessagePolls` intent.
---@param event "pollVoteAdd"
---@param callback fun(userId: string, channelId: string, messageId: string, answerId: integer, guildId: string?): any
---@return function
function Client:once(event, callback) end

---Emitted when someone votes in a poll. Needs the `guildMessagePolls` or `directMessagePolls` intent.
---@param event "pollVoteAdd"
---@param timeout? number
---@param predicate? fun(userId: string, channelId: string, messageId: string, answerId: integer, guildId: string?): boolean
---@return boolean success
---@return string userId
---@return string channelId
---@return string messageId
---@return integer answerId
---@return string? guildId
function Client:waitFor(event, timeout, predicate) end

---Emitted when someone removes their vote.
---@param event "pollVoteRemove"
---@param callback fun(userId: string, channelId: string, messageId: string, answerId: integer, guildId: string?): any
---@return function
function Client:on(event, callback) end

---Emitted when someone removes their vote.
---@param event "pollVoteRemove"
---@param callback fun(userId: string, channelId: string, messageId: string, answerId: integer, guildId: string?): any
---@return function
function Client:once(event, callback) end

---Emitted when someone removes their vote.
---@param event "pollVoteRemove"
---@param timeout? number
---@param predicate? fun(userId: string, channelId: string, messageId: string, answerId: integer, guildId: string?): boolean
---@return boolean success
---@return string userId
---@return string channelId
---@return string messageId
---@return integer answerId
---@return string? guildId
function Client:waitFor(event, timeout, predicate) end

---Emitted when a member's status or activities change. Needs the `guildPresences` intent.
---@param event "presenceUpdate"
---@param callback fun(presence: discordia.Presence, old: discordia.Presence?): any
---@return function
function Client:on(event, callback) end

---Emitted when a member's status or activities change. Needs the `guildPresences` intent.
---@param event "presenceUpdate"
---@param callback fun(presence: discordia.Presence, old: discordia.Presence?): any
---@return function
function Client:once(event, callback) end

---Emitted when a member's status or activities change. Needs the `guildPresences` intent.
---@param event "presenceUpdate"
---@param timeout? number
---@param predicate? fun(presence: discordia.Presence, old: discordia.Presence?): boolean
---@return boolean success
---@return discordia.Presence presence
---@return discordia.Presence? old
function Client:waitFor(event, timeout, predicate) end

---Emitted when a gateway request, like `requestMembers`, was rate limited.
---@param event "rateLimited"
---@param callback fun(opcode: integer, retryAfter: number, meta: table): any
---@return function
function Client:on(event, callback) end

---Emitted when a gateway request, like `requestMembers`, was rate limited.
---@param event "rateLimited"
---@param callback fun(opcode: integer, retryAfter: number, meta: table): any
---@return function
function Client:once(event, callback) end

---Emitted when a gateway request, like `requestMembers`, was rate limited.
---@param event "rateLimited"
---@param timeout? number
---@param predicate? fun(opcode: integer, retryAfter: number, meta: table): boolean
---@return boolean success
---@return integer opcode
---@return number retryAfter
---@return table meta
function Client:waitFor(event, timeout, predicate) end

---Emitted when someone reacts to a message.
---@param event "reactionAdd"
---@param callback fun(reaction: discordia.Reaction): any
---@return function
function Client:on(event, callback) end

---Emitted when someone reacts to a message.
---@param event "reactionAdd"
---@param callback fun(reaction: discordia.Reaction): any
---@return function
function Client:once(event, callback) end

---Emitted when someone reacts to a message.
---@param event "reactionAdd"
---@param timeout? number
---@param predicate? fun(reaction: discordia.Reaction): boolean
---@return boolean success
---@return discordia.Reaction reaction
function Client:waitFor(event, timeout, predicate) end

---Emitted when someone removes a reaction.
---@param event "reactionRemove"
---@param callback fun(reaction: discordia.Reaction): any
---@return function
function Client:on(event, callback) end

---Emitted when someone removes a reaction.
---@param event "reactionRemove"
---@param callback fun(reaction: discordia.Reaction): any
---@return function
function Client:once(event, callback) end

---Emitted when someone removes a reaction.
---@param event "reactionRemove"
---@param timeout? number
---@param predicate? fun(reaction: discordia.Reaction): boolean
---@return boolean success
---@return discordia.Reaction reaction
function Client:waitFor(event, timeout, predicate) end

---Emitted when every reaction of a message is removed. The reaction has no emoji or user.
---@param event "reactionRemoveAll"
---@param callback fun(reaction: discordia.Reaction): any
---@return function
function Client:on(event, callback) end

---Emitted when every reaction of a message is removed. The reaction has no emoji or user.
---@param event "reactionRemoveAll"
---@param callback fun(reaction: discordia.Reaction): any
---@return function
function Client:once(event, callback) end

---Emitted when every reaction of a message is removed. The reaction has no emoji or user.
---@param event "reactionRemoveAll"
---@param timeout? number
---@param predicate? fun(reaction: discordia.Reaction): boolean
---@return boolean success
---@return discordia.Reaction reaction
function Client:waitFor(event, timeout, predicate) end

---Emitted when every reaction of one emoji is removed. The reaction has no user.
---@param event "reactionRemoveEmoji"
---@param callback fun(reaction: discordia.Reaction): any
---@return function
function Client:on(event, callback) end

---Emitted when every reaction of one emoji is removed. The reaction has no user.
---@param event "reactionRemoveEmoji"
---@param callback fun(reaction: discordia.Reaction): any
---@return function
function Client:once(event, callback) end

---Emitted when every reaction of one emoji is removed. The reaction has no user.
---@param event "reactionRemoveEmoji"
---@param timeout? number
---@param predicate? fun(reaction: discordia.Reaction): boolean
---@return boolean success
---@return discordia.Reaction reaction
function Client:waitFor(event, timeout, predicate) end

---Emitted once, when every shard is connected and every guild is loaded or timed out.
---@param event "ready"
---@param callback fun(): any
---@return function
function Client:on(event, callback) end

---Emitted once, when every shard is connected and every guild is loaded or timed out.
---@param event "ready"
---@param callback fun(): any
---@return function
function Client:once(event, callback) end

---Emitted once, when every shard is connected and every guild is loaded or timed out.
---@param event "ready"
---@param timeout? number
---@param predicate? fun(): boolean
---@return boolean success
function Client:waitFor(event, timeout, predicate) end

---Emitted when a role is created.
---@param event "roleCreate"
---@param callback fun(role: discordia.Role): any
---@return function
function Client:on(event, callback) end

---Emitted when a role is created.
---@param event "roleCreate"
---@param callback fun(role: discordia.Role): any
---@return function
function Client:once(event, callback) end

---Emitted when a role is created.
---@param event "roleCreate"
---@param timeout? number
---@param predicate? fun(role: discordia.Role): boolean
---@return boolean success
---@return discordia.Role role
function Client:waitFor(event, timeout, predicate) end

---Emitted when a role is deleted.
---@param event "roleDelete"
---@param callback fun(role: discordia.Role): any
---@return function
function Client:on(event, callback) end

---Emitted when a role is deleted.
---@param event "roleDelete"
---@param callback fun(role: discordia.Role): any
---@return function
function Client:once(event, callback) end

---Emitted when a role is deleted.
---@param event "roleDelete"
---@param timeout? number
---@param predicate? fun(role: discordia.Role): boolean
---@return boolean success
---@return discordia.Role role
function Client:waitFor(event, timeout, predicate) end

---Emitted when a role changes.
---@param event "roleUpdate"
---@param callback fun(role: discordia.Role): any
---@return function
function Client:on(event, callback) end

---Emitted when a role changes.
---@param event "roleUpdate"
---@param callback fun(role: discordia.Role): any
---@return function
function Client:once(event, callback) end

---Emitted when a role changes.
---@param event "roleUpdate"
---@param timeout? number
---@param predicate? fun(role: discordia.Role): boolean
---@return boolean success
---@return discordia.Role role
function Client:waitFor(event, timeout, predicate) end

---Emitted when a scheduled event is created.
---@param event "scheduledEventCreate"
---@param callback fun(event: discordia.ScheduledEvent): any
---@return function
function Client:on(event, callback) end

---Emitted when a scheduled event is created.
---@param event "scheduledEventCreate"
---@param callback fun(event: discordia.ScheduledEvent): any
---@return function
function Client:once(event, callback) end

---Emitted when a scheduled event is created.
---@param event "scheduledEventCreate"
---@param timeout? number
---@param predicate? fun(event: discordia.ScheduledEvent): boolean
---@return boolean success
---@return discordia.ScheduledEvent event
function Client:waitFor(event, timeout, predicate) end

---Emitted when a scheduled event is deleted.
---@param event "scheduledEventDelete"
---@param callback fun(event: discordia.ScheduledEvent): any
---@return function
function Client:on(event, callback) end

---Emitted when a scheduled event is deleted.
---@param event "scheduledEventDelete"
---@param callback fun(event: discordia.ScheduledEvent): any
---@return function
function Client:once(event, callback) end

---Emitted when a scheduled event is deleted.
---@param event "scheduledEventDelete"
---@param timeout? number
---@param predicate? fun(event: discordia.ScheduledEvent): boolean
---@return boolean success
---@return discordia.ScheduledEvent event
function Client:waitFor(event, timeout, predicate) end

---Emitted when a scheduled event changes, also when it starts or ends.
---@param event "scheduledEventUpdate"
---@param callback fun(event: discordia.ScheduledEvent): any
---@return function
function Client:on(event, callback) end

---Emitted when a scheduled event changes, also when it starts or ends.
---@param event "scheduledEventUpdate"
---@param callback fun(event: discordia.ScheduledEvent): any
---@return function
function Client:once(event, callback) end

---Emitted when a scheduled event changes, also when it starts or ends.
---@param event "scheduledEventUpdate"
---@param timeout? number
---@param predicate? fun(event: discordia.ScheduledEvent): boolean
---@return boolean success
---@return discordia.ScheduledEvent event
function Client:waitFor(event, timeout, predicate) end

---Emitted when a user is interested in a scheduled event.
---@param event "scheduledEventUserAdd"
---@param callback fun(eventId: string, userId: string, guildId: string): any
---@return function
function Client:on(event, callback) end

---Emitted when a user is interested in a scheduled event.
---@param event "scheduledEventUserAdd"
---@param callback fun(eventId: string, userId: string, guildId: string): any
---@return function
function Client:once(event, callback) end

---Emitted when a user is interested in a scheduled event.
---@param event "scheduledEventUserAdd"
---@param timeout? number
---@param predicate? fun(eventId: string, userId: string, guildId: string): boolean
---@return boolean success
---@return string eventId
---@return string userId
---@return string guildId
function Client:waitFor(event, timeout, predicate) end

---Emitted when a user is no longer interested in a scheduled event.
---@param event "scheduledEventUserRemove"
---@param callback fun(eventId: string, userId: string, guildId: string): any
---@return function
function Client:on(event, callback) end

---Emitted when a user is no longer interested in a scheduled event.
---@param event "scheduledEventUserRemove"
---@param callback fun(eventId: string, userId: string, guildId: string): any
---@return function
function Client:once(event, callback) end

---Emitted when a user is no longer interested in a scheduled event.
---@param event "scheduledEventUserRemove"
---@param timeout? number
---@param predicate? fun(eventId: string, userId: string, guildId: string): boolean
---@return boolean success
---@return string eventId
---@return string userId
---@return string guildId
function Client:waitFor(event, timeout, predicate) end

---Emitted when a shard's gateway connection closes. The shard reconnects on its own unless the code is fatal.
---@param event "shardDisconnect"
---@param callback fun(shardId: integer, code: integer?, reason: string?): any
---@return function
function Client:on(event, callback) end

---Emitted when a shard's gateway connection closes. The shard reconnects on its own unless the code is fatal.
---@param event "shardDisconnect"
---@param callback fun(shardId: integer, code: integer?, reason: string?): any
---@return function
function Client:once(event, callback) end

---Emitted when a shard's gateway connection closes. The shard reconnects on its own unless the code is fatal.
---@param event "shardDisconnect"
---@param timeout? number
---@param predicate? fun(shardId: integer, code: integer?, reason: string?): boolean
---@return boolean success
---@return integer shardId
---@return integer? code
---@return string? reason
function Client:waitFor(event, timeout, predicate) end

---Emitted when a shard has identified. Its guilds are still loading.
---@param event "shardReady"
---@param callback fun(shardId: integer): any
---@return function
function Client:on(event, callback) end

---Emitted when a shard has identified. Its guilds are still loading.
---@param event "shardReady"
---@param callback fun(shardId: integer): any
---@return function
function Client:once(event, callback) end

---Emitted when a shard has identified. Its guilds are still loading.
---@param event "shardReady"
---@param timeout? number
---@param predicate? fun(shardId: integer): boolean
---@return boolean success
---@return integer shardId
function Client:waitFor(event, timeout, predicate) end

---Emitted when a shard resumed its session after a reconnect. Missed events are replayed.
---@param event "shardResumed"
---@param callback fun(shardId: integer): any
---@return function
function Client:on(event, callback) end

---Emitted when a shard resumed its session after a reconnect. Missed events are replayed.
---@param event "shardResumed"
---@param callback fun(shardId: integer): any
---@return function
function Client:once(event, callback) end

---Emitted when a shard resumed its session after a reconnect. Missed events are replayed.
---@param event "shardResumed"
---@param timeout? number
---@param predicate? fun(shardId: integer): boolean
---@return boolean success
---@return integer shardId
function Client:waitFor(event, timeout, predicate) end

---Emitted when a soundboard sound is added.
---@param event "soundboardSoundCreate"
---@param callback fun(sound: discordia.SoundboardSound): any
---@return function
function Client:on(event, callback) end

---Emitted when a soundboard sound is added.
---@param event "soundboardSoundCreate"
---@param callback fun(sound: discordia.SoundboardSound): any
---@return function
function Client:once(event, callback) end

---Emitted when a soundboard sound is added.
---@param event "soundboardSoundCreate"
---@param timeout? number
---@param predicate? fun(sound: discordia.SoundboardSound): boolean
---@return boolean success
---@return discordia.SoundboardSound sound
function Client:waitFor(event, timeout, predicate) end

---Emitted when a soundboard sound is deleted.
---@param event "soundboardSoundDelete"
---@param callback fun(sound: discordia.SoundboardSound): any
---@return function
function Client:on(event, callback) end

---Emitted when a soundboard sound is deleted.
---@param event "soundboardSoundDelete"
---@param callback fun(sound: discordia.SoundboardSound): any
---@return function
function Client:once(event, callback) end

---Emitted when a soundboard sound is deleted.
---@param event "soundboardSoundDelete"
---@param timeout? number
---@param predicate? fun(sound: discordia.SoundboardSound): boolean
---@return boolean success
---@return discordia.SoundboardSound sound
function Client:waitFor(event, timeout, predicate) end

---Emitted when a soundboard sound changes.
---@param event "soundboardSoundUpdate"
---@param callback fun(sound: discordia.SoundboardSound): any
---@return function
function Client:on(event, callback) end

---Emitted when a soundboard sound changes.
---@param event "soundboardSoundUpdate"
---@param callback fun(sound: discordia.SoundboardSound): any
---@return function
function Client:once(event, callback) end

---Emitted when a soundboard sound changes.
---@param event "soundboardSoundUpdate"
---@param timeout? number
---@param predicate? fun(sound: discordia.SoundboardSound): boolean
---@return boolean success
---@return discordia.SoundboardSound sound
function Client:waitFor(event, timeout, predicate) end

---Emitted with a guild's soundboard sounds, after `client:requestSoundboardSounds`.
---@param event "soundboardSounds"
---@param callback fun(guildId: string, sounds: discordia.Iterable<discordia.SoundboardSound>): any
---@return function
function Client:on(event, callback) end

---Emitted with a guild's soundboard sounds, after `client:requestSoundboardSounds`.
---@param event "soundboardSounds"
---@param callback fun(guildId: string, sounds: discordia.Iterable<discordia.SoundboardSound>): any
---@return function
function Client:once(event, callback) end

---Emitted with a guild's soundboard sounds, after `client:requestSoundboardSounds`.
---@param event "soundboardSounds"
---@param timeout? number
---@param predicate? fun(guildId: string, sounds: discordia.Iterable<discordia.SoundboardSound>): boolean
---@return boolean success
---@return string guildId
---@return discordia.Iterable<discordia.SoundboardSound> sounds
function Client:waitFor(event, timeout, predicate) end

---Emitted when several soundboard sounds of a guild change at once.
---@param event "soundboardSoundsUpdate"
---@param callback fun(guildId: string, sounds: discordia.Iterable<discordia.SoundboardSound>): any
---@return function
function Client:on(event, callback) end

---Emitted when several soundboard sounds of a guild change at once.
---@param event "soundboardSoundsUpdate"
---@param callback fun(guildId: string, sounds: discordia.Iterable<discordia.SoundboardSound>): any
---@return function
function Client:once(event, callback) end

---Emitted when several soundboard sounds of a guild change at once.
---@param event "soundboardSoundsUpdate"
---@param timeout? number
---@param predicate? fun(guildId: string, sounds: discordia.Iterable<discordia.SoundboardSound>): boolean
---@return boolean success
---@return string guildId
---@return discordia.Iterable<discordia.SoundboardSound> sounds
function Client:waitFor(event, timeout, predicate) end

---Emitted when a stage goes live.
---@param event "stageInstanceCreate"
---@param callback fun(stage: discordia.StageInstance): any
---@return function
function Client:on(event, callback) end

---Emitted when a stage goes live.
---@param event "stageInstanceCreate"
---@param callback fun(stage: discordia.StageInstance): any
---@return function
function Client:once(event, callback) end

---Emitted when a stage goes live.
---@param event "stageInstanceCreate"
---@param timeout? number
---@param predicate? fun(stage: discordia.StageInstance): boolean
---@return boolean success
---@return discordia.StageInstance stage
function Client:waitFor(event, timeout, predicate) end

---Emitted when a stage ends.
---@param event "stageInstanceDelete"
---@param callback fun(stage: discordia.StageInstance): any
---@return function
function Client:on(event, callback) end

---Emitted when a stage ends.
---@param event "stageInstanceDelete"
---@param callback fun(stage: discordia.StageInstance): any
---@return function
function Client:once(event, callback) end

---Emitted when a stage ends.
---@param event "stageInstanceDelete"
---@param timeout? number
---@param predicate? fun(stage: discordia.StageInstance): boolean
---@return boolean success
---@return discordia.StageInstance stage
function Client:waitFor(event, timeout, predicate) end

---Emitted when a stage changes.
---@param event "stageInstanceUpdate"
---@param callback fun(stage: discordia.StageInstance): any
---@return function
function Client:on(event, callback) end

---Emitted when a stage changes.
---@param event "stageInstanceUpdate"
---@param callback fun(stage: discordia.StageInstance): any
---@return function
function Client:once(event, callback) end

---Emitted when a stage changes.
---@param event "stageInstanceUpdate"
---@param timeout? number
---@param predicate? fun(stage: discordia.StageInstance): boolean
---@return boolean success
---@return discordia.StageInstance stage
function Client:waitFor(event, timeout, predicate) end

---Emitted when a guild's stickers change.
---@param event "stickersUpdate"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:on(event, callback) end

---Emitted when a guild's stickers change.
---@param event "stickersUpdate"
---@param callback fun(guild: discordia.Guild): any
---@return function
function Client:once(event, callback) end

---Emitted when a guild's stickers change.
---@param event "stickersUpdate"
---@param timeout? number
---@param predicate? fun(guild: discordia.Guild): boolean
---@return boolean success
---@return discordia.Guild guild
function Client:waitFor(event, timeout, predicate) end

---Emitted when a user subscribes.
---@param event "subscriptionCreate"
---@param callback fun(subscription: discordia.Subscription): any
---@return function
function Client:on(event, callback) end

---Emitted when a user subscribes.
---@param event "subscriptionCreate"
---@param callback fun(subscription: discordia.Subscription): any
---@return function
function Client:once(event, callback) end

---Emitted when a user subscribes.
---@param event "subscriptionCreate"
---@param timeout? number
---@param predicate? fun(subscription: discordia.Subscription): boolean
---@return boolean success
---@return discordia.Subscription subscription
function Client:waitFor(event, timeout, predicate) end

---Emitted when a subscription is deleted.
---@param event "subscriptionDelete"
---@param callback fun(subscription: discordia.Subscription): any
---@return function
function Client:on(event, callback) end

---Emitted when a subscription is deleted.
---@param event "subscriptionDelete"
---@param callback fun(subscription: discordia.Subscription): any
---@return function
function Client:once(event, callback) end

---Emitted when a subscription is deleted.
---@param event "subscriptionDelete"
---@param timeout? number
---@param predicate? fun(subscription: discordia.Subscription): boolean
---@return boolean success
---@return discordia.Subscription subscription
function Client:waitFor(event, timeout, predicate) end

---Emitted when a subscription changes.
---@param event "subscriptionUpdate"
---@param callback fun(subscription: discordia.Subscription): any
---@return function
function Client:on(event, callback) end

---Emitted when a subscription changes.
---@param event "subscriptionUpdate"
---@param callback fun(subscription: discordia.Subscription): any
---@return function
function Client:once(event, callback) end

---Emitted when a subscription changes.
---@param event "subscriptionUpdate"
---@param timeout? number
---@param predicate? fun(subscription: discordia.Subscription): boolean
---@return boolean success
---@return discordia.Subscription subscription
function Client:waitFor(event, timeout, predicate) end

---Emitted when a thread is created, or the bot is added to a private thread.
---@param event "threadCreate"
---@param callback fun(thread: discordia.Channel): any
---@return function
function Client:on(event, callback) end

---Emitted when a thread is created, or the bot is added to a private thread.
---@param event "threadCreate"
---@param callback fun(thread: discordia.Channel): any
---@return function
function Client:once(event, callback) end

---Emitted when a thread is created, or the bot is added to a private thread.
---@param event "threadCreate"
---@param timeout? number
---@param predicate? fun(thread: discordia.Channel): boolean
---@return boolean success
---@return discordia.Channel thread
function Client:waitFor(event, timeout, predicate) end

---Emitted when a thread is deleted.
---@param event "threadDelete"
---@param callback fun(thread: discordia.Channel): any
---@return function
function Client:on(event, callback) end

---Emitted when a thread is deleted.
---@param event "threadDelete"
---@param callback fun(thread: discordia.Channel): any
---@return function
function Client:once(event, callback) end

---Emitted when a thread is deleted.
---@param event "threadDelete"
---@param timeout? number
---@param predicate? fun(thread: discordia.Channel): boolean
---@return boolean success
---@return discordia.Channel thread
function Client:waitFor(event, timeout, predicate) end

---Emitted when the bot gains access to a channel and gets its active threads.
---@param event "threadListSync"
---@param callback fun(guildId: string, threads: discordia.Iterable<discordia.Channel>): any
---@return function
function Client:on(event, callback) end

---Emitted when the bot gains access to a channel and gets its active threads.
---@param event "threadListSync"
---@param callback fun(guildId: string, threads: discordia.Iterable<discordia.Channel>): any
---@return function
function Client:once(event, callback) end

---Emitted when the bot gains access to a channel and gets its active threads.
---@param event "threadListSync"
---@param timeout? number
---@param predicate? fun(guildId: string, threads: discordia.Iterable<discordia.Channel>): boolean
---@return boolean success
---@return string guildId
---@return discordia.Iterable<discordia.Channel> threads
function Client:waitFor(event, timeout, predicate) end

---Emitted when the bot's own thread membership changes.
---@param event "threadMemberUpdate"
---@param callback fun(member: discordia.ThreadMember): any
---@return function
function Client:on(event, callback) end

---Emitted when the bot's own thread membership changes.
---@param event "threadMemberUpdate"
---@param callback fun(member: discordia.ThreadMember): any
---@return function
function Client:once(event, callback) end

---Emitted when the bot's own thread membership changes.
---@param event "threadMemberUpdate"
---@param timeout? number
---@param predicate? fun(member: discordia.ThreadMember): boolean
---@return boolean success
---@return discordia.ThreadMember member
function Client:waitFor(event, timeout, predicate) end

---Emitted when users join or leave a thread. Needs the `guildMembers` intent for other users.
---@param event "threadMembersUpdate"
---@param callback fun(thread: discordia.Channel, added: discordia.Iterable<discordia.ThreadMember>, removedIds: string[]): any
---@return function
function Client:on(event, callback) end

---Emitted when users join or leave a thread. Needs the `guildMembers` intent for other users.
---@param event "threadMembersUpdate"
---@param callback fun(thread: discordia.Channel, added: discordia.Iterable<discordia.ThreadMember>, removedIds: string[]): any
---@return function
function Client:once(event, callback) end

---Emitted when users join or leave a thread. Needs the `guildMembers` intent for other users.
---@param event "threadMembersUpdate"
---@param timeout? number
---@param predicate? fun(thread: discordia.Channel, added: discordia.Iterable<discordia.ThreadMember>, removedIds: string[]): boolean
---@return boolean success
---@return discordia.Channel thread
---@return discordia.Iterable<discordia.ThreadMember> added
---@return string[] removedIds
function Client:waitFor(event, timeout, predicate) end

---Emitted when a thread changes.
---@param event "threadUpdate"
---@param callback fun(thread: discordia.Channel): any
---@return function
function Client:on(event, callback) end

---Emitted when a thread changes.
---@param event "threadUpdate"
---@param callback fun(thread: discordia.Channel): any
---@return function
function Client:once(event, callback) end

---Emitted when a thread changes.
---@param event "threadUpdate"
---@param timeout? number
---@param predicate? fun(thread: discordia.Channel): boolean
---@return boolean success
---@return discordia.Channel thread
function Client:waitFor(event, timeout, predicate) end

---Emitted when someone starts typing.
---@param event "typingStart"
---@param callback fun(userId: string, channelId: string, timestamp: integer, guildId: string?): any
---@return function
function Client:on(event, callback) end

---Emitted when someone starts typing.
---@param event "typingStart"
---@param callback fun(userId: string, channelId: string, timestamp: integer, guildId: string?): any
---@return function
function Client:once(event, callback) end

---Emitted when someone starts typing.
---@param event "typingStart"
---@param timeout? number
---@param predicate? fun(userId: string, channelId: string, timestamp: integer, guildId: string?): boolean
---@return boolean success
---@return string userId
---@return string channelId
---@return integer timestamp
---@return string? guildId
function Client:waitFor(event, timeout, predicate) end

---Emitted when a user is banned.
---@param event "userBan"
---@param callback fun(ban: discordia.Ban): any
---@return function
function Client:on(event, callback) end

---Emitted when a user is banned.
---@param event "userBan"
---@param callback fun(ban: discordia.Ban): any
---@return function
function Client:once(event, callback) end

---Emitted when a user is banned.
---@param event "userBan"
---@param timeout? number
---@param predicate? fun(ban: discordia.Ban): boolean
---@return boolean success
---@return discordia.Ban ban
function Client:waitFor(event, timeout, predicate) end

---Emitted when a ban is removed.
---@param event "userUnban"
---@param callback fun(ban: discordia.Ban): any
---@return function
function Client:on(event, callback) end

---Emitted when a ban is removed.
---@param event "userUnban"
---@param callback fun(ban: discordia.Ban): any
---@return function
function Client:once(event, callback) end

---Emitted when a ban is removed.
---@param event "userUnban"
---@param timeout? number
---@param predicate? fun(ban: discordia.Ban): boolean
---@return boolean success
---@return discordia.Ban ban
function Client:waitFor(event, timeout, predicate) end

---Emitted when the bot's user changes.
---@param event "userUpdate"
---@param callback fun(user: discordia.User): any
---@return function
function Client:on(event, callback) end

---Emitted when the bot's user changes.
---@param event "userUpdate"
---@param callback fun(user: discordia.User): any
---@return function
function Client:once(event, callback) end

---Emitted when the bot's user changes.
---@param event "userUpdate"
---@param timeout? number
---@param predicate? fun(user: discordia.User): boolean
---@return boolean success
---@return discordia.User user
function Client:waitFor(event, timeout, predicate) end

---Emitted when someone sends an emoji reaction or soundboard sound in a voice channel the bot is in.
---@param event "voiceChannelEffect"
---@param callback fun(effect: discordia.VoiceChannelEffect): any
---@return function
function Client:on(event, callback) end

---Emitted when someone sends an emoji reaction or soundboard sound in a voice channel the bot is in.
---@param event "voiceChannelEffect"
---@param callback fun(effect: discordia.VoiceChannelEffect): any
---@return function
function Client:once(event, callback) end

---Emitted when someone sends an emoji reaction or soundboard sound in a voice channel the bot is in.
---@param event "voiceChannelEffect"
---@param timeout? number
---@param predicate? fun(effect: discordia.VoiceChannelEffect): boolean
---@return boolean success
---@return discordia.VoiceChannelEffect effect
function Client:waitFor(event, timeout, predicate) end

---Emitted when someone joins or moves into a voice channel.
---@param event "voiceChannelJoin"
---@param callback fun(state: discordia.VoiceState): any
---@return function
function Client:on(event, callback) end

---Emitted when someone joins or moves into a voice channel.
---@param event "voiceChannelJoin"
---@param callback fun(state: discordia.VoiceState): any
---@return function
function Client:once(event, callback) end

---Emitted when someone joins or moves into a voice channel.
---@param event "voiceChannelJoin"
---@param timeout? number
---@param predicate? fun(state: discordia.VoiceState): boolean
---@return boolean success
---@return discordia.VoiceState state
function Client:waitFor(event, timeout, predicate) end

---Emitted when someone leaves or moves out of a voice channel.
---@param event "voiceChannelLeave"
---@param callback fun(state: discordia.VoiceState): any
---@return function
function Client:on(event, callback) end

---Emitted when someone leaves or moves out of a voice channel.
---@param event "voiceChannelLeave"
---@param callback fun(state: discordia.VoiceState): any
---@return function
function Client:once(event, callback) end

---Emitted when someone leaves or moves out of a voice channel.
---@param event "voiceChannelLeave"
---@param timeout? number
---@param predicate? fun(state: discordia.VoiceState): boolean
---@return boolean success
---@return discordia.VoiceState state
function Client:waitFor(event, timeout, predicate) end

---Emitted when a voice channel becomes active or empty.
---@param event "voiceChannelStartTimeUpdate"
---@param callback fun(channelId: string, startTime: integer?, guildId: string): any
---@return function
function Client:on(event, callback) end

---Emitted when a voice channel becomes active or empty.
---@param event "voiceChannelStartTimeUpdate"
---@param callback fun(channelId: string, startTime: integer?, guildId: string): any
---@return function
function Client:once(event, callback) end

---Emitted when a voice channel becomes active or empty.
---@param event "voiceChannelStartTimeUpdate"
---@param timeout? number
---@param predicate? fun(channelId: string, startTime: integer?, guildId: string): boolean
---@return boolean success
---@return string channelId
---@return integer? startTime
---@return string guildId
function Client:waitFor(event, timeout, predicate) end

---Emitted when the status text of a voice channel changes.
---@param event "voiceChannelStatusUpdate"
---@param callback fun(channelId: string, status: string?, guildId: string): any
---@return function
function Client:on(event, callback) end

---Emitted when the status text of a voice channel changes.
---@param event "voiceChannelStatusUpdate"
---@param callback fun(channelId: string, status: string?, guildId: string): any
---@return function
function Client:once(event, callback) end

---Emitted when the status text of a voice channel changes.
---@param event "voiceChannelStatusUpdate"
---@param timeout? number
---@param predicate? fun(channelId: string, status: string?, guildId: string): boolean
---@return boolean success
---@return string channelId
---@return string? status
---@return string guildId
function Client:waitFor(event, timeout, predicate) end

---Emitted when a voice connection closes for good: after `close`, after the bot was moved out or kicked, or when reconnecting failed.
---@param event "voiceDisconnect"
---@param callback fun(guildId: string, reason: string): any
---@return function
function Client:on(event, callback) end

---Emitted when a voice connection closes for good: after `close`, after the bot was moved out or kicked, or when reconnecting failed.
---@param event "voiceDisconnect"
---@param callback fun(guildId: string, reason: string): any
---@return function
function Client:once(event, callback) end

---Emitted when a voice connection closes for good: after `close`, after the bot was moved out or kicked, or when reconnecting failed.
---@param event "voiceDisconnect"
---@param timeout? number
---@param predicate? fun(guildId: string, reason: string): boolean
---@return boolean success
---@return string guildId
---@return string reason
function Client:waitFor(event, timeout, predicate) end

---Emitted when someone joins, leaves or moves between voice channels, or mutes, deafens or streams.
---@param event "voiceStateUpdate"
---@param callback fun(state: discordia.VoiceState, old: discordia.VoiceState?): any
---@return function
function Client:on(event, callback) end

---Emitted when someone joins, leaves or moves between voice channels, or mutes, deafens or streams.
---@param event "voiceStateUpdate"
---@param callback fun(state: discordia.VoiceState, old: discordia.VoiceState?): any
---@return function
function Client:once(event, callback) end

---Emitted when someone joins, leaves or moves between voice channels, or mutes, deafens or streams.
---@param event "voiceStateUpdate"
---@param timeout? number
---@param predicate? fun(state: discordia.VoiceState, old: discordia.VoiceState?): boolean
---@return boolean success
---@return discordia.VoiceState state
---@return discordia.VoiceState? old
function Client:waitFor(event, timeout, predicate) end

---Emitted when a channel's webhooks change.
---@param event "webhooksUpdate"
---@param callback fun(channelId: string, guildId: string): any
---@return function
function Client:on(event, callback) end

---Emitted when a channel's webhooks change.
---@param event "webhooksUpdate"
---@param callback fun(channelId: string, guildId: string): any
---@return function
function Client:once(event, callback) end

---Emitted when a channel's webhooks change.
---@param event "webhooksUpdate"
---@param timeout? number
---@param predicate? fun(channelId: string, guildId: string): boolean
---@return boolean success
---@return string channelId
---@return string guildId
function Client:waitFor(event, timeout, predicate) end

---An entry of a guild's audit log.
---@class discordia.AuditLogEntry: discordia.Container
---@field guildId string The ID of the guild.
---@field targetId string? The ID of the changed object.
---@field changes table[]? The changes, each with `key`, `old_value` and `new_value`.
---@field userId string? The ID of the user who made the change.
---@field actionType integer A value of `enums.auditLogActionType`.
---@field options table? Extra information for some action types.
---@field reason string? The reason given for the change.
local AuditLogEntry = {}

---An action that an auto moderation rule took, received in the `autoModerationActionExecution` event. It has no ID of its own.
---@class discordia.AutoModerationExecution: discordia.Container
---@field guildId string The ID of the guild.
---@field action table The raw action that was taken.
---@field ruleId string The ID of the rule.
---@field ruleTriggerType integer A value of `enums.automodTriggerType`.
---@field userId string The ID of the user who triggered the rule.
---@field channelId string? The ID of the channel.
---@field messageId string? The ID of the message. `nil` when the message was blocked.
---@field alertSystemMessageId string? The ID of the alert message.
---@field content string The content that triggered the rule. Empty without the `messageContent` intent.
---@field matchedKeyword string? The keyword that matched.
---@field matchedContent string? The part of the content that matched.
local AutoModerationExecution = {}

---Requests the rule.
---@return discordia.AutoModerationRule?
---@return string? err
function AutoModerationExecution:getRule() end

---An auto moderation rule of a guild.
---@class discordia.AutoModerationRule: discordia.Container
---@field guildId string The ID of the guild.
---@field name string The rule's name.
---@field creatorId string The ID of the user who created it.
---@field eventType integer A value of `enums.automodEventType`.
---@field triggerType integer A value of `enums.automodTriggerType`.
---@field triggerMetadata table The raw trigger settings, like `keyword_filter`.
---@field actions table[] The raw actions.
---@field enabled boolean Whether the rule is on.
---@field exemptRoles string[] The IDs of the roles the rule ignores.
---@field exemptChannels string[] The IDs of the channels the rule ignores.
local AutoModerationRule = {}

---Changes the rule. `payload` takes the fields of Discord's Modify Auto Moderation Rule request.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.AutoModerationRule?
---@return string? err
function AutoModerationRule:edit(payload, reason) end

---Deletes the rule.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function AutoModerationRule:delete(reason) end

---A ban in a guild. Its ID is the ID of the banned user.
---@class discordia.Ban: discordia.Container
---@field guildId string The ID of the guild.
---@field reason string? The reason of the ban.
---@field id string The ID of the banned user.
---@field user discordia.User The banned user.
local Ban = {}

---Removes the ban.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Ban:delete(reason) end

---A guild channel, thread, DM or group DM. `type` tells which, as a value of `enums.channelType`.
---@class discordia.Channel: discordia.Container
---@field type integer A value of `enums.channelType`.
---@field guildId string? The ID of the guild. `nil` for DMs.
---@field position integer? The sorting position.
---@field name string? The channel's name. `nil` for DMs.
---@field topic string? The topic.
---@field nsfw boolean? Whether the channel is age-restricted.
---@field lastMessageId string? The ID of the newest message.
---@field bitrate integer? The bitrate of a voice channel.
---@field userLimit integer? The user limit of a voice channel.
---@field rateLimitPerUser integer? The slowmode in seconds.
---@field parentId string? The category of a channel, or the parent channel of a thread.
---@field ownerId string? The creator of a thread or group DM.
---@field lastPinTimestamp string? When a message was last pinned, as an ISO 8601 timestamp.
---@field rtcRegion string? The voice region, `nil` for automatic.
---@field flags integer? Channel flags as a bit field.
---@field permissionOverwrites table[]? The raw permission overwrites.
---@field mention string A mention of the channel, like `<#id>`.
local Channel = {}

---Returns the channel's guild. `nil` for DMs.
---@return discordia.Guild?
---@return string? err
function Channel:getGuild() end

---Sends a message to the channel.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return discordia.Message?
---@return string? err
function Channel:send(payload, files) end

---Returns a message from the message cache, or requests it.
---@param id string
---@return discordia.Message?
---@return string? err
function Channel:getMessage(id) end

---Returns the voice states of everyone in this voice channel.
---@return discordia.Iterable<discordia.VoiceState>
function Channel:getVoiceStates() end

---Joins this voice channel and waits until the connection is ready. Needs libsodium, libopus and libdave.
---@return discordia.VoiceConnection?
---@return string? err
function Channel:join() end

---Deletes the channel, or closes a DM.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Channel:delete(reason) end

---Changes the channel. `payload` takes the fields of Discord's Modify Channel request, like `name` or `topic`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Channel?
---@return string? err
function Channel:edit(payload, reason) end

---Requests messages, newest first.
---@param query? table Discord's paging fields `limit` (up to 100), `before`, `after` and `around`.
---@return discordia.Iterable<discordia.Message>?
---@return string? err
function Channel:getMessages(query) end

---Requests the pinned messages.
---@param query? table Discord's paging fields `limit` and `before`.
---@return discordia.Iterable<discordia.Message>?
---@return string? err
function Channel:getPinnedMessages(query) end

---Deletes 2 to 100 messages that are less than two weeks old.
---@param ids string[]
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Channel:bulkDelete(ids, reason) end

---Shows the typing indicator for about 10 seconds.
---@return boolean
---@return string? err
function Channel:broadcastTyping() end

---Creates an invite. `payload` takes `max_age`, `max_uses`, `temporary` and `unique`.
---@param payload? table
---@param reason? string Reason shown in the audit log.
---@return discordia.Invite?
---@return string? err
function Channel:createInvite(payload, reason) end

---Requests the channel's invites.
---@return discordia.Iterable<discordia.Invite>?
---@return string? err
function Channel:getInvites() end

---Creates a webhook. `payload` takes `name` and `avatar`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Webhook?
---@return string? err
function Channel:createWebhook(payload, reason) end

---Requests the channel's webhooks.
---@return discordia.Iterable<discordia.Webhook>?
---@return string? err
function Channel:getWebhooks() end

---Creates a thread without a message, or a post in a forum channel. `payload` takes `name`, `type`, `auto_archive_duration` and, for forums, `message`.
---@param payload table
---@param files? table A list of `{name, content}` pairs to upload.
---@param reason? string Reason shown in the audit log.
---@return discordia.Channel?
---@return string? err
function Channel:createThread(payload, files, reason) end

---Adds the bot to this thread.
---@return boolean
---@return string? err
function Channel:joinThread() end

---Removes the bot from this thread.
---@return boolean
---@return string? err
function Channel:leaveThread() end

---Adds a member to this thread.
---@param userId string
---@return boolean
---@return string? err
function Channel:addThreadMember(userId) end

---Removes a member from this thread.
---@param userId string
---@return boolean
---@return string? err
function Channel:removeThreadMember(userId) end

---Follows this announcement channel: its messages are crossposted to the target channel.
---@param targetChannelId string
---@return boolean
---@return string? err
function Channel:follow(targetChannelId) end

---Creates or replaces the permission overwrite of a role or member. `payload` takes `type` (0 role, 1 member), `allow` and `deny` as permission strings.
---@param id string
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Channel:setPermissions(id, payload, reason) end

---Deletes the permission overwrite of a role or member.
---@param id string
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Channel:deletePermissions(id, reason) end

---Sets the status text of this voice channel. Call it without a status to remove it.
---@param status? string
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Channel:setVoiceStatus(status, reason) end

---Plays a soundboard sound in this voice channel. The bot has to be connected to it.
---@param soundId string
---@param sourceGuildId? string Needed for sounds of another guild.
---@return boolean
---@return string? err
function Channel:sendSoundboardSound(soundId, sourceGuildId) end

---Base class of every Discord object. Objects never change after they are created: each update creates a new object, and the old one keeps its values.
---@class discordia.Container
---@field id string The object's ID.
---@field createdAt discordia.Date When the object was created, read from its snowflake ID.
---@field client discordia.Client The client that created the object.
local Container = {}

---Returns the object's ID. Used by `tostring(object)`.
---@return string
function Container:toString() end

---A custom emoji of a guild or of the bot's application.
---@class discordia.Emoji: discordia.Container
---@field guildId string? The ID of the guild. `nil` for application emojis.
---@field name string The emoji's name.
---@field roles string[]? The IDs of the roles allowed to use it.
---@field requireColons boolean? Whether it needs colons around its name.
---@field managed boolean? Whether an integration manages it.
---@field animated boolean? Whether it is animated.
---@field available boolean? Whether it can be used, false when boosts ran out.
---@field user discordia.User? The user who uploaded it.
---@field mention string The emoji as used in a message, like `<:name:id>`.
---@field url string A link to the image.
local Emoji = {}

---Changes the emoji. `payload` takes `name` and, for guild emojis, `roles`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Emoji?
---@return string? err
function Emoji:edit(payload, reason) end

---Deletes the emoji.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Emoji:delete(reason) end

---Access of a user or guild to a premium offering (SKU) of the bot's application.
---@class discordia.Entitlement: discordia.Container
---@field skuId string The ID of the SKU.
---@field applicationId string The ID of the application.
---@field userId string? The ID of the user.
---@field guildId string? The ID of the guild.
---@field type integer A value of `enums.entitlementType`.
---@field deleted boolean Whether it was deleted.
---@field startsAt string? When it starts, as an ISO 8601 timestamp.
---@field endsAt string? When it ends.
---@field consumed boolean? Whether a consumable entitlement was used up.
local Entitlement = {}

---Marks a consumable entitlement as used up.
---@return boolean
---@return string? err
function Entitlement:consume() end

---Deletes a test entitlement.
---@return boolean
---@return string? err
function Entitlement:delete() end

---A Discord server. A guild's channels, roles, members, voice states and presences are cached separately and are read with the `get` methods.
---@class discordia.Guild: discordia.Container
---@field name string The guild's name.
---@field icon string? The icon hash. Use `iconURL` for a link.
---@field splash string? The invite splash hash.
---@field banner string? The banner hash.
---@field description string? The description of a community guild.
---@field ownerId string The ID of the owner.
---@field afkChannelId string? The ID of the AFK voice channel.
---@field systemChannelId string? The ID of the channel for join and boost messages.
---@field rulesChannelId string? The ID of the rules channel of a community guild.
---@field verificationLevel integer A value of `enums.verificationLevel`.
---@field features string[] Discord's guild feature names, like `COMMUNITY`.
---@field emojis table[] The guild's raw emoji objects. `getEmojis` returns them as objects.
---@field stickers table[] The guild's raw sticker objects. `getStickers` returns them as objects.
---@field memberCount integer? The number of members. Kept up to date by join and leave events.
---@field large boolean? Whether the guild counts as large for the gateway.
---@field unavailable boolean? Whether the guild is unavailable because of an outage.
---@field joinedAt string? When the bot joined, as an ISO 8601 timestamp.
---@field premiumTier integer The boost level, 0 to 3.
---@field premiumSubscriptionCount integer? The number of boosts.
---@field preferredLocale string The locale of a community guild, like `en-US`.
---@field vanityUrlCode string? The vanity invite code.
---@field nsfwLevel integer A value of `enums.guildNSFWContentLevel`.
---@field iconURL string? A link to the icon.
local Guild = {}

---Returns the guild's cached channels and threads.
---@return discordia.Iterable<discordia.Channel>
function Guild:getChannels() end

---Returns the guild's cached roles.
---@return discordia.Iterable<discordia.Role>
function Guild:getRoles() end

---Returns the guild's cached members. Without the `guildMembers` intent, only some members are cached; `requestMembers` loads more.
---@return discordia.Iterable<discordia.Member>
function Guild:getMembers() end

---Returns a cached channel or thread of the guild.
---@param id string
---@return discordia.Channel?
function Guild:getChannel(id) end

---Returns a cached role of the guild.
---@param id string
---@return discordia.Role?
function Guild:getRole(id) end

---Returns a member from the cache, or requests it when it is not cached.
---@param id string
---@return discordia.Member?
---@return string? err
function Guild:getMember(id) end

---Returns the voice states of everyone in the guild's voice channels.
---@return discordia.Iterable<discordia.VoiceState>
function Guild:getVoiceStates() end

---Returns the voice state of a user who is in one of the guild's voice channels.
---@param userId string
---@return discordia.VoiceState?
function Guild:getVoiceState(userId) end

---Returns the cached presences of members who are not offline. Needs the `guildPresences` intent.
---@return discordia.Iterable<discordia.Presence>
function Guild:getPresences() end

---Returns the cached presence of a member who is not offline.
---@param userId string
---@return discordia.Presence?
function Guild:getPresence(userId) end

---Returns the guild's live stage instances.
---@return discordia.Iterable<discordia.StageInstance>
function Guild:getStageInstances() end

---Returns the guild's scheduled events from the cache, or requests them when the guild is not cached.
---@return discordia.Iterable<discordia.ScheduledEvent>?
---@return string? err
function Guild:getScheduledEvents() end

---Returns the guild's soundboard sounds from the cache, or requests them when the guild is not cached.
---@return discordia.Iterable<discordia.SoundboardSound>?
---@return string? err
function Guild:getSoundboardSounds() end

---Returns the guild's emojis.
---@return discordia.Iterable<discordia.Emoji>
function Guild:getEmojis() end

---Returns the guild's stickers.
---@return discordia.Iterable<discordia.Sticker>
function Guild:getStickers() end

---Changes the guild. `payload` takes the fields of Discord's Modify Guild request, like `name` or `icon`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Guild?
---@return string? err
function Guild:edit(payload, reason) end

---Makes the bot leave the guild.
---@return boolean
---@return string? err
function Guild:leave() end

---Creates a channel. `payload` takes `name`, `type` and the other fields of Discord's Create Guild Channel request.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Channel?
---@return string? err
function Guild:createChannel(payload, reason) end

---Creates a role. `payload` takes `name`, `permissions`, `color` and the other fields of Discord's Create Guild Role request.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Role?
---@return string? err
function Guild:createRole(payload, reason) end

---Uploads an emoji. `payload` takes `name`, `image` (a data URI) and `roles`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Emoji?
---@return string? err
function Guild:createEmoji(payload, reason) end

---Uploads a sticker. `payload` takes `name`, `description`, `tags` and `file` as `{name, content}`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Sticker?
---@return string? err
function Guild:createSticker(payload, reason) end

---Creates a scheduled event. `payload` takes `name`, `scheduled_start_time`, `entity_type` and the other fields of Discord's request.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.ScheduledEvent?
---@return string? err
function Guild:createScheduledEvent(payload, reason) end

---Uploads a soundboard sound. `payload` takes `name`, `sound` (a data URI) and optional `volume`, `emoji_id` or `emoji_name`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.SoundboardSound?
---@return string? err
function Guild:createSoundboardSound(payload, reason) end

---Creates an auto moderation rule. `payload` takes `name`, `event_type`, `trigger_type`, `actions` and the other fields of Discord's request.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.AutoModerationRule?
---@return string? err
function Guild:createAutoModerationRule(payload, reason) end

---Requests the guild's bans.
---@param query? table Discord's paging fields `limit`, `before` and `after`.
---@return discordia.Iterable<discordia.Ban>?
---@return string? err
function Guild:getBans(query) end

---Requests the guild's invites.
---@return discordia.Iterable<discordia.Invite>?
---@return string? err
function Guild:getInvites() end

---Requests the guild's webhooks.
---@return discordia.Iterable<discordia.Webhook>?
---@return string? err
function Guild:getWebhooks() end

---Requests the guild's integrations.
---@return discordia.Iterable<discordia.Integration>?
---@return string? err
function Guild:getIntegrations() end

---Requests the guild's auto moderation rules.
---@return discordia.Iterable<discordia.AutoModerationRule>?
---@return string? err
function Guild:getAutoModerationRules() end

---Requests members in the order they joined. Needs the `guildMembers` intent.
---@param query? table Discord's paging fields `limit` (up to 1000) and `after`.
---@return discordia.Iterable<discordia.Member>?
---@return string? err
function Guild:listMembers(query) end

---Requests the members whose username or nickname starts with `query`.
---@param query string
---@param limit? integer Up to 1000, default 1.
---@return discordia.Iterable<discordia.Member>?
---@return string? err
function Guild:searchMembers(query, limit) end

---Requests the ban of one user.
---@param userId string
---@return discordia.Ban?
---@return string? err
function Guild:getBan(userId) end

---Bans a user, who does not have to be a member.
---@param userId string
---@param reason? string Reason shown in the audit log.
---@param deleteMessageSeconds? integer Delete the user's messages of the last seconds, up to 604800.
---@return boolean
---@return string? err
function Guild:banUser(userId, reason, deleteMessageSeconds) end

---Removes a user's ban.
---@param userId string
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Guild:unbanUser(userId, reason) end

---Removes a member from the guild.
---@param userId string
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Guild:kickUser(userId, reason) end

---Requests entries of the audit log.
---@param query? table Discord's filters `user_id`, `action_type`, `before`, `after` and `limit`.
---@return discordia.Iterable<discordia.AuditLogEntry>?
---@return string? err
function Guild:getAuditLogs(query) end

---Requests every active thread of the guild.
---@return discordia.Iterable<discordia.Channel>?
---@return string? err
function Guild:getActiveThreads() end

---Requests how many members a prune would remove.
---@param query? table `days` (1 to 30) and `include_roles`.
---@return integer?
---@return string? err
function Guild:getPruneCount(query) end

---Removes inactive members. `payload` takes `days`, `include_roles` and `compute_prune_count`. Returns the number of removed members, or `true` when `compute_prune_count` is `false`.
---@param payload? table
---@param reason? string Reason shown in the audit log.
---@return integer|boolean?
---@return string? err
function Guild:pruneMembers(payload, reason) end

---Loads members over the gateway and caches them. Options: `query` (names that start with it, default: everyone), `limit` (default 0, no limit; needs the `guildMembers` intent), `userIds` (a list of IDs instead of a query) and `presences` (also load presences). Waits until every chunk has arrived, at most 10 seconds between chunks.
---@param options? table
---@return discordia.Iterable<discordia.Member>?
---@return string? err
function Guild:requestMembers(options) end

---Asks Discord for the status and start time of the guild's voice channels. They arrive in a `channelInfo` event. Returns `false` when the shard is not connected.
---@return boolean
function Guild:requestChannelInfo() end

---An integration of a guild, like a bot, Twitch or YouTube.
---@class discordia.Integration: discordia.Container
---@field guildId string The ID of the guild.
---@field name string The integration's name.
---@field type string `twitch`, `youtube`, `discord` or `guild_subscription`.
---@field enabled boolean Whether it is on.
---@field syncing boolean? Whether it is syncing.
---@field roleId string? The ID of the role for subscribers.
---@field enableEmoticons boolean? Whether Twitch emoticons are synced.
---@field expireBehavior integer? A value of `enums.integrationExpireBehaviorType`.
---@field expireGracePeriod integer? Days before an expired subscriber is removed.
---@field account table The raw account, with `id` and `name`.
---@field syncedAt string? When it was last synced.
---@field subscriberCount integer? The number of subscribers.
---@field revoked boolean? Whether it was revoked.
---@field application table? The raw application of a bot integration.
---@field applicationId string? The ID of the application, in integration events.
---@field scopes string[]? The OAuth2 scopes the application was given.
---@field user discordia.User? The user who added the integration.
local Integration = {}

---Removes the integration, and kicks its bot.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Integration:delete(reason) end

---A slash command, context menu command, component click, autocomplete request or modal submit, received in the `interactionCreate` event. Answer it within 3 seconds with `reply`, `defer`, `update`, `deferUpdate`, `showModal` or `autocomplete`; after that, `editReply` and `followUp` work for 15 minutes.
---@class discordia.Interaction: discordia.Container
---@field applicationId string The ID of the bot's application.
---@field type integer A value of `enums.interactionType`.
---@field data table? The raw interaction data.
---@field guildId string? The ID of the guild. `nil` in DMs.
---@field channelId string? The ID of the channel.
---@field token string The token used to answer.
---@field version integer Always 1.
---@field appPermissions string The bot's permissions in the channel, as a decimal string.
---@field locale string? The user's language, like `en-US`.
---@field guildLocale string? The guild's language.
---@field context integer? A value of `enums.interactionContextType`.
---@field entitlements table[] The raw entitlements of the user and guild.
---@field user discordia.User The user who triggered the interaction.
---@field member discordia.Member? The user as a guild member. `nil` in DMs.
---@field message discordia.Message? The message of a clicked component.
---@field commandName string? The name of the command.
---@field subcommand string? The subcommand path, like `group sub`.
---@field options table The option values of the command, by option name, from every subcommand level.
---@field focused string? The name of the option the user is typing in, for autocomplete.
---@field customId string? The custom ID of the clicked component or submitted modal.
---@field values string[]? The selected values of a select menu.
---@field fields table The values of a submitted modal, by custom ID. Select menus inside the modal give a list.
---@field targetId string? The ID of the user or message of a context menu command.
---@field resolved table? The raw users, members, roles, channels, messages and attachments of the options.
local Interaction = {}

---Answers with a message.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return boolean
---@return string? err
function Interaction:reply(payload, files) end

---Answers with "thinking…" to send the message later with `editReply`.
---@param ephemeral? boolean Make the later message ephemeral.
---@return boolean
---@return string? err
function Interaction:defer(ephemeral) end

---Answers a component click by changing the component's message.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return boolean
---@return string? err
function Interaction:update(payload, files) end

---Answers a component click without changing the message yet.
---@return boolean
---@return string? err
function Interaction:deferUpdate() end

---Answers with a modal. `modal` takes `custom_id`, `title` and `components`.
---@param modal table
---@return boolean
---@return string? err
function Interaction:showModal(modal) end

---Answers an autocomplete request with up to 25 choices of `{name, value}`.
---@param choices table[]
---@return boolean
---@return string? err
function Interaction:autocomplete(choices) end

---Changes the first answer message.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return discordia.Message?
---@return string? err
function Interaction:editReply(payload, files) end

---Deletes the first answer message.
---@return boolean
---@return string? err
function Interaction:deleteReply() end

---Sends another message after the first answer.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return discordia.Message?
---@return string? err
function Interaction:followUp(payload, files) end

---An invite to a guild or group DM. Its ID is its code.
---@class discordia.Invite: discordia.Container
---@field code string The invite code.
---@field type integer A value of `enums.inviteType`.
---@field guildId string? The ID of the guild.
---@field channelId string? The ID of the channel.
---@field targetType integer? A value of `enums.inviteTargetType`, for stream and activity invites.
---@field maxAge integer? Seconds until the invite expires, 0 for never.
---@field maxUses integer? The maximum number of uses, 0 for unlimited.
---@field temporary boolean? Whether members are kicked when they go offline without a role.
---@field uses integer? How often the invite was used.
---@field createdAt string? When the invite was created, as an ISO 8601 timestamp.
---@field expiresAt string? When the invite expires.
---@field approximateMemberCount integer? The approximate member count, with `with_counts`.
---@field approximatePresenceCount integer? The approximate online count, with `with_counts`.
---@field id string The invite code.
---@field url string The invite link.
---@field inviter discordia.User? The user who created the invite.
---@field targetUser discordia.User? The user whose stream the invite is for.
local Invite = {}

---Deletes the invite.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Invite:delete(reason) end

---A user in a guild. The ID is the user's ID.
---@class discordia.Member: discordia.Container
---@field guildId string The ID of the guild.
---@field nick string? The nickname.
---@field avatar string? The guild avatar hash.
---@field roles string[] The IDs of the member's roles, without the @everyone role.
---@field joinedAt string? When the member joined, as an ISO 8601 timestamp.
---@field premiumSince string? When the member started boosting.
---@field deaf boolean? Whether the member is deafened in voice channels.
---@field mute boolean? Whether the member is muted in voice channels.
---@field pending boolean? Whether the member has not passed membership screening yet.
---@field communicationDisabledUntil string? When the timeout ends, as an ISO 8601 timestamp.
---@field flags integer? Member flags as a bit field.
---@field id string The user's ID.
---@field user discordia.User The user.
---@field name string The nickname, or the user's display name.
---@field mention string A mention of the member.
---@field avatarURL string A link to the guild avatar, or to the user's avatar.
local Member = {}

---Sends a direct message to the member.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return discordia.Message?
---@return string? err
function Member:send(payload, files) end

---Returns whether the member has the role.
---@param id string
---@return boolean
function Member:hasRole(id) end

---Returns the member's voice state if they are in a voice channel.
---@return discordia.VoiceState?
function Member:getVoiceState() end

---Returns the member's cached presence if they are not offline.
---@return discordia.Presence?
function Member:getPresence() end

---Returns the member's guild.
---@return discordia.Guild?
---@return string? err
function Member:getGuild() end

---Gives the member a role.
---@param id string
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Member:addRole(id, reason) end

---Takes a role from the member.
---@param id string
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Member:removeRole(id, reason) end

---Removes the member from the guild.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Member:kick(reason) end

---Changes the member. `payload` takes `nick`, `roles`, `mute`, `deaf`, `channel_id`, `communication_disabled_until` and `flags`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Member?
---@return string? err
function Member:edit(payload, reason) end

---Sets the nickname. Call it without a nickname to remove it.
---@param nick? string
---@param reason? string Reason shown in the audit log.
---@return discordia.Member?
---@return string? err
function Member:setNickname(nick, reason) end

---Moves the member to another voice channel. Call it without a channel to disconnect them.
---@param channelId? string
---@param reason? string Reason shown in the audit log.
---@return discordia.Member?
---@return string? err
function Member:setVoiceChannel(channelId, reason) end

---Mutes or unmutes the member in voice channels.
---@param mute boolean
---@param reason? string Reason shown in the audit log.
---@return discordia.Member?
---@return string? err
function Member:setMute(mute, reason) end

---Deafens or undeafens the member in voice channels.
---@param deaf boolean
---@param reason? string Reason shown in the audit log.
---@return discordia.Member?
---@return string? err
function Member:setDeaf(deaf, reason) end

---Times the member out for some seconds, up to 28 days.
---@param seconds integer
---@param reason? string Reason shown in the audit log.
---@return discordia.Member?
---@return string? err
function Member:timeout(seconds, reason) end

---Ends the member's timeout.
---@param reason? string Reason shown in the audit log.
---@return discordia.Member?
---@return string? err
function Member:removeTimeout(reason) end

---Returns whether the member is timed out right now.
---@return boolean
function Member:isTimedOut() end

---Calculates the member's permissions from the cached guild and roles, in a channel when one is given. Owners and administrators have all permissions; a timed out member only keeps `viewChannel` and `readMessageHistory`.
---@param channel? discordia.Channel
---@return discordia.Permissions?
---@return string? err
function Member:getPermissions(channel) end

---Returns whether the member has every given permission, by name or value, like `member:hasPermission(channel, 'sendMessages')`.
---@param channel discordia.Channel?
---@param ... string|integer
---@return boolean?
---@return string? err
function Member:hasPermission(channel, ...) end

---Bans the member.
---@param reason? string Reason shown in the audit log.
---@param deleteMessageSeconds? integer Delete the member's messages of the last seconds, up to 604800.
---@return boolean
---@return string? err
function Member:ban(reason, deleteMessageSeconds) end

---A message in a channel.
---@class discordia.Message: discordia.Container
---@field channelId string The ID of the channel.
---@field guildId string? The ID of the guild. `nil` in DMs and in messages requested over REST.
---@field content string The text. Empty without the `messageContent` intent, except in DMs and when the bot is mentioned.
---@field timestamp string When the message was sent, as an ISO 8601 timestamp.
---@field editedTimestamp string? When the message was last edited.
---@field tts boolean Whether it is a text-to-speech message.
---@field mentionEveryone boolean Whether it mentions @everyone or @here.
---@field mentions table[] The raw users mentioned.
---@field mentionRoles string[] The IDs of the roles mentioned.
---@field attachments table[] The raw attachments, with `url`, `filename` and `size`.
---@field embeds table[] The raw embeds.
---@field reactions table[]? The raw reaction counts.
---@field pinned boolean Whether the message is pinned.
---@field webhookId string? The ID of the webhook that sent it.
---@field type integer A value of `enums.messageType`.
---@field flags integer? Message flags as a bit field, see `enums.messageFlag`.
---@field components table[]? The raw components.
---@field messageReference table? The raw reference of a reply, crosspost or forward.
---@field referencedMessage table? The raw message this one replies to.
---@field poll table? The raw poll.
---@field author discordia.User The author. For webhook messages, a user made from the webhook's name and avatar.
---@field member discordia.Member? The author as a guild member. Only set for messages from the gateway.
local Message = {}

---Returns the message's channel.
---@return discordia.Channel?
---@return string? err
function Message:getChannel() end

---Returns the message's guild. `nil` in DMs.
---@return discordia.Guild?
---@return string? err
function Message:getGuild() end

---Sends a message that replies to this one.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return discordia.Message?
---@return string? err
function Message:reply(payload, files) end

---Changes the message. Only works for the bot's own messages, except for `flags`.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return discordia.Message?
---@return string? err
function Message:edit(payload, files) end

---Deletes the message.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Message:delete(reason) end

---Pins the message.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Message:pin(reason) end

---Unpins the message.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Message:unpin(reason) end

---Publishes a message in an announcement channel to the following channels.
---@return discordia.Message?
---@return string? err
function Message:crosspost() end

---Starts a thread from this message. `payload` takes `name` and `auto_archive_duration`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Channel?
---@return string? err
function Message:createThread(payload, reason) end

---Ends the message's poll now.
---@return discordia.Message?
---@return string? err
function Message:endPoll() end

---Requests the users who voted for an answer of the poll.
---@param answerId integer
---@param query? table Discord's paging fields `limit` and `after`.
---@return discordia.Iterable<discordia.User>?
---@return string? err
function Message:getPollVoters(answerId, query) end

---Requests the users who reacted with an emoji.
---@param emoji string A unicode emoji, or `name:id` for a custom emoji.
---@param query? table Discord's fields `type`, `limit` and `after`.
---@return discordia.Iterable<discordia.User>?
---@return string? err
function Message:getReactionUsers(emoji, query) end

---Reacts with an emoji.
---@param emoji string A unicode emoji, or `name:id` for a custom emoji.
---@return boolean
---@return string? err
function Message:addReaction(emoji) end

---Removes the bot's reaction, or another user's reaction when `userId` is given.
---@param emoji string A unicode emoji, or `name:id` for a custom emoji.
---@param userId? string
---@return boolean
---@return string? err
function Message:removeReaction(emoji, userId) end

---Removes every reaction, or only those of one emoji.
---@param emoji? string A unicode emoji, or `name:id` for a custom emoji.
---@return boolean
---@return string? err
function Message:clearReactions(emoji) end

---The status and activities of a guild member. Its ID is the ID of the user. Needs the `guildPresences` intent.
---@class discordia.Presence: discordia.Container
---@field guildId string The ID of the guild.
---@field status string `online`, `idle`, `dnd` or `offline`.
---@field activities table[] The raw activities, with `name`, `type` and `state`.
---@field clientStatus table The status per platform: `desktop`, `mobile` and `web`.
---@field id string The ID of the user.
local Presence = {}

---Returns the member.
---@return discordia.Member?
---@return string? err
function Presence:getMember() end

---A reaction that a user added or removed. Created for the `reactionAdd` and `reactionRemove` events. It has no ID of its own.
---@class discordia.Reaction: discordia.Container
---@field userId string The ID of the user who reacted.
---@field channelId string The ID of the channel.
---@field messageId string The ID of the message.
---@field guildId string? The ID of the guild.
---@field messageAuthorId string? The ID of the message's author.
---@field emoji table The raw emoji, with `id` and `name`.
---@field burst boolean Whether it is a super reaction.
---@field type integer A value of `enums.reactionType`.
---@field member discordia.Member? The user as a guild member, for reactions added in a guild.
---@field emojiName string The emoji as used by the reaction methods: the unicode emoji, or `name:id`.
local Reaction = {}

---Returns `emojiName`.
---@return string
function Reaction:toString() end

---Requests the users who reacted with this emoji.
---@param query? table Discord's fields `type`, `limit` and `after`.
---@return discordia.Iterable<discordia.User>?
---@return string? err
function Reaction:getUsers(query) end

---Returns the message, from the cache or requested.
---@return discordia.Message?
---@return string? err
function Reaction:getMessage() end

---Removes this reaction.
---@return boolean
---@return string? err
function Reaction:remove() end

---A role in a guild. The @everyone role has the guild's ID.
---@class discordia.Role: discordia.Container
---@field guildId string The ID of the guild.
---@field name string The role's name.
---@field color integer The color as an RGB integer, 0 for none.
---@field hoist boolean Whether members are shown apart in the member list.
---@field icon string? The icon hash.
---@field unicodeEmoji string? The unicode emoji used as icon.
---@field position integer The sorting position.
---@field permissions string The permissions as a decimal string. `getPermissions` returns them as an object.
---@field managed boolean Whether an integration manages the role.
---@field mentionable boolean Whether everyone can mention the role.
---@field flags integer Role flags as a bit field.
---@field mention string A mention of the role, like `<@&id>`.
local Role = {}

---Returns the role's guild.
---@return discordia.Guild?
---@return string? err
function Role:getGuild() end

---Returns the role's permissions.
---@return discordia.Permissions
function Role:getPermissions() end

---Changes the role. `payload` takes `name`, `permissions`, `color`, `hoist`, `icon`, `unicode_emoji` and `mentionable`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Role?
---@return string? err
function Role:edit(payload, reason) end

---Deletes the role.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Role:delete(reason) end

---A scheduled event of a guild.
---@class discordia.ScheduledEvent: discordia.Container
---@field guildId string The ID of the guild.
---@field channelId string? The ID of the stage or voice channel.
---@field creatorId string? The ID of the user who created it.
---@field name string The event's name.
---@field description string? The description.
---@field scheduledStartTime string When it starts, as an ISO 8601 timestamp.
---@field scheduledEndTime string? When it ends.
---@field privacyLevel integer A value of `enums.guildScheduledEventPrivacyLevel`.
---@field status integer A value of `enums.guildScheduledEventStatus`.
---@field entityType integer A value of `enums.guildScheduledEventEntityType`.
---@field entityId string? The ID of the stage instance.
---@field entityMetadata table? The raw metadata, with the `location` of external events.
---@field userCount integer? The number of interested users, with `with_user_count`.
---@field image string? The cover image hash.
---@field recurrenceRule table? The raw rule for repeating events.
---@field creator discordia.User? The user who created it.
---@field imageURL string? A link to the cover image.
local ScheduledEvent = {}

---Changes the event; set `status` to start, end or cancel it. `payload` takes the fields of Discord's Modify Guild Scheduled Event request.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.ScheduledEvent?
---@return string? err
function ScheduledEvent:edit(payload, reason) end

---Deletes the event.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function ScheduledEvent:delete(reason) end

---Requests the users interested in the event.
---@param query? table Discord's fields `limit`, `with_member`, `before` and `after`.
---@return discordia.Iterable<discordia.User>?
---@return string? err
function ScheduledEvent:getUsers(query) end

---A soundboard sound of a guild, or a default sound.
---@class discordia.SoundboardSound: discordia.Container
---@field guildId string? The ID of the guild. `nil` for default sounds.
---@field name string The sound's name.
---@field volume number The volume, from 0 to 1.
---@field emojiId string? The ID of its custom emoji.
---@field emojiName string? Its unicode emoji.
---@field available boolean Whether it can be used, false when boosts ran out.
---@field id string The ID of the sound.
---@field user discordia.User? The user who uploaded it.
---@field url string A link to the sound file.
local SoundboardSound = {}

---Changes the sound. `payload` takes `name`, `volume`, `emoji_id` and `emoji_name`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.SoundboardSound?
---@return string? err
function SoundboardSound:edit(payload, reason) end

---Deletes the sound.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function SoundboardSound:delete(reason) end

---A live stage in a stage channel.
---@class discordia.StageInstance: discordia.Container
---@field guildId string The ID of the guild.
---@field channelId string The ID of the stage channel.
---@field topic string The topic.
---@field privacyLevel integer A value of `enums.stageInstancesPrivacyLevel`.
---@field guildScheduledEventId string? The ID of the scheduled event that started it.
local StageInstance = {}

---Changes the stage. `payload` takes `topic` and `privacy_level`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.StageInstance?
---@return string? err
function StageInstance:edit(payload, reason) end

---Ends the stage.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function StageInstance:delete(reason) end

---A sticker of a guild or of one of Discord's packs.
---@class discordia.Sticker: discordia.Container
---@field guildId string? The ID of the guild. `nil` for standard stickers.
---@field packId string? The ID of the pack of a standard sticker.
---@field name string The sticker's name.
---@field description string? The description.
---@field tags string The autocomplete tags, separated by commas.
---@field type integer A value of `enums.stickerType`.
---@field formatType integer A value of `enums.stickerFormatType`.
---@field available boolean? Whether it can be used, false when boosts ran out.
---@field sortValue integer? The position in its pack.
---@field user discordia.User? The user who uploaded it.
---@field url string A link to the image.
local Sticker = {}

---Changes the sticker. `payload` takes `name`, `description` and `tags`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Sticker?
---@return string? err
function Sticker:edit(payload, reason) end

---Deletes the sticker.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Sticker:delete(reason) end

---A user's subscription to SKUs of the bot's application.
---@class discordia.Subscription: discordia.Container
---@field userId string The ID of the user.
---@field skuIds string[] The IDs of the subscribed SKUs.
---@field entitlementIds string[] The IDs of the granted entitlements.
---@field renewalSkuIds string[]? The IDs of the SKUs at the next renewal.
---@field currentPeriodStart string When the current period started, as an ISO 8601 timestamp.
---@field currentPeriodEnd string When the current period ends.
---@field status integer 0 active, 1 ending, 2 inactive.
---@field canceledAt string? When it was canceled.
---@field country string? The country code of the payment.
local Subscription = {}

---A member of a thread. Its ID is the ID of the user.
---@class discordia.ThreadMember: discordia.Container
---@field guildId string? The ID of the guild.
---@field joinTimestamp string When the user joined the thread, as an ISO 8601 timestamp.
---@field flags integer Notification settings as a bit field.
---@field id string The ID of the user.
---@field threadId string The ID of the thread.
---@field member discordia.Member? The user as a guild member, when Discord sends it.
local ThreadMember = {}

---A Discord user.
---@class discordia.User: discordia.Container
---@field username string The unique username.
---@field globalName string? The display name, if the user set one.
---@field discriminator string `0` for users with a unique username, else the old four-digit tag.
---@field avatar string? The avatar hash. Use `avatarURL` for a link.
---@field banner string? The banner hash.
---@field accentColor integer? The banner color as an RGB integer.
---@field bot boolean? Whether the user is a bot.
---@field system boolean? Whether the user is Discord's official system user.
---@field name string The display name, or the username when there is none.
---@field avatarURL string A link to the avatar, or to the default avatar.
---@field mention string A mention of the user, like `<@id>`.
local User = {}

---Sends a direct message to the user.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return discordia.Message?
---@return string? err
function User:send(payload, files) end

---An emoji reaction or soundboard sound someone sent in a voice channel. It has no ID of its own.
---@class discordia.VoiceChannelEffect: discordia.Container
---@field guildId string The ID of the guild.
---@field channelId string The ID of the voice channel.
---@field userId string The ID of the user who sent it.
---@field emoji table? The raw emoji.
---@field animationType integer? 0 premium, 1 basic.
---@field animationId integer? The ID of the animation.
---@field soundId string|integer? The ID of the soundboard sound.
---@field soundVolume number? The volume of the sound, from 0 to 1.
local VoiceChannelEffect = {}

---A user's connection to a voice channel. Its ID is the ID of the user.
---@class discordia.VoiceState: discordia.Container
---@field guildId string? The ID of the guild.
---@field channelId string? The ID of the voice channel. `nil` once the user left.
---@field userId string The ID of the user.
---@field sessionId string The voice session ID.
---@field deaf boolean Whether the guild deafened the user.
---@field mute boolean Whether the guild muted the user.
---@field selfDeaf boolean Whether the user deafened themselves.
---@field selfMute boolean Whether the user muted themselves.
---@field selfStream boolean? Whether the user is streaming with Go Live.
---@field selfVideo boolean Whether the user's camera is on.
---@field suppress boolean Whether the user cannot speak in a stage channel.
---@field requestToSpeakTimestamp string? When the user asked to speak in a stage channel.
---@field id string The ID of the user.
---@field member discordia.Member? The user as a guild member.
local VoiceState = {}

---Returns the guild.
---@return discordia.Guild?
---@return string? err
function VoiceState:getGuild() end

---Returns the voice channel. `nil` once the user left.
---@return discordia.Channel?
---@return string? err
function VoiceState:getChannel() end

---A webhook of a channel.
---@class discordia.Webhook: discordia.Container
---@field type integer A value of `enums.webhookType`.
---@field guildId string? The ID of the guild.
---@field channelId string? The ID of the channel.
---@field name string? The default name.
---@field avatar string? The default avatar hash.
---@field token string? The token. Only known to the bot for webhooks it can manage.
---@field applicationId string? The ID of the application that created it.
---@field url string? The URL to execute it.
---@field user discordia.User? The user who created it.
---@field avatarURL string? A link to the avatar.
local Webhook = {}

---Sends a message with the webhook. `payload` can also take `username` and `avatar_url`. Needs the webhook's token.
---@param payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
---@param files? table A list of `{name, content}` pairs to upload.
---@return discordia.Message?
---@return string? err
function Webhook:execute(payload, files) end

---Changes the webhook. `payload` takes `name`, `avatar` and `channel_id`.
---@param payload table
---@param reason? string Reason shown in the audit log.
---@return discordia.Webhook?
---@return string? err
function Webhook:edit(payload, reason) end

---Deletes the webhook.
---@param reason? string Reason shown in the audit log.
---@return boolean
---@return string? err
function Webhook:delete(reason) end

---A bit field of any size. Bits are counted from 1.
---@class discordia.BitArray
---@overload fun(value?: integer|string|table, base?: integer): discordia.BitArray
local BitArray = {}

---Returns the bits as a number in a base, default 2.
---@param base? integer
---@param length? integer Pad with zeros to this length.
---@return string
function BitArray:toString(base, length) end

---Returns the bits in base 2.
---@param length? integer
---@return string
function BitArray:toBin(length) end

---Returns the bits in base 8.
---@param length? integer
---@return string
function BitArray:toOct(length) end

---Returns the bits in base 10, the format Discord uses for permissions.
---@param length? integer
---@return string
function BitArray:toDec(length) end

---Returns the bits in base 16.
---@param length? integer
---@return string
function BitArray:toHex(length) end

---Returns the bits as a Lua number. Large values lose precision.
---@return number
function BitArray:toNumber() end

---Returns a table with the same keys as `filter`, where each value is whether that bit is set.
---@param filter table
---@return table
function BitArray:toTable(filter) end

---Returns a copy.
---@return discordia.BitArray
function BitArray:copy() end

---Returns whether a bit is set.
---@param n integer
---@return boolean
function BitArray:has(n) end

---Sets a bit.
---@param n integer
function BitArray:enable(n) end

---Clears a bit.
---@param n integer
function BitArray:disable(n) end

---Flips a bit.
---@param n integer
function BitArray:toggle(n) end

---Returns the bits set in either.
---@param other discordia.BitArray|integer|string
---@return discordia.BitArray
function BitArray:union(other) end

---Returns the bits set in both.
---@param other discordia.BitArray|integer|string
---@return discordia.BitArray
function BitArray:intersection(other) end

---Returns the bits set here but not in `other`.
---@param other discordia.BitArray|integer|string
---@return discordia.BitArray
function BitArray:difference(other) end

---Returns the bits set in exactly one of them.
---@param other discordia.BitArray|integer|string
---@return discordia.BitArray
function BitArray:symmetricDifference(other) end

---Emits an event when a part of the date changes, checked every second: `sec`, `min`, `hour`, `day`, `month`, `year`, `wday`, `yday` and `isdst`. Each event gets the `os.date('*t')` table.
---@class discordia.Clock: discordia.Emitter
---@overload fun(): discordia.Clock
local Clock = {}

---Starts the clock.
---@param utc? boolean Use UTC instead of local time.
function Clock:start(utc) end

---Stops the clock.
function Clock:stop() end

---An RGB color, like a role or embed color. Supports `+`, `-`, `*`, `/` and comparisons.
---@class discordia.Color
---@field r integer The red part, 0 to 255.
---@field g integer The green part, 0 to 255.
---@field b integer The blue part, 0 to 255.
---@overload fun(value?: integer|string, base?: integer): discordia.Color
local Color = {}

---Creates a color from a decimal number.
---@param dec integer|string
---@return discordia.Color
function Color.fromDec(dec) end

---Creates a color from a hex string, like `FF8800`.
---@param hex string
---@return discordia.Color
function Color.fromHex(hex) end

---Creates a color from red, green and blue, each 0 to 255.
---@param r integer
---@param g integer
---@param b integer
---@return discordia.Color
function Color.fromRGB(r, g, b) end

---Creates a color from hue (0 to 360), saturation and value (0 to 1).
---@param h number
---@param s number
---@param v number
---@return discordia.Color
function Color.fromHSV(h, s, v) end

---Creates a color from hue (0 to 360), saturation and lightness (0 to 1).
---@param h number
---@param s number
---@param l number
---@return discordia.Color
function Color.fromHSL(h, s, l) end

---Returns the color between this one and `other`: 0 is this color, 1 is `other`.
---@param other discordia.Color
---@param t number
---@return discordia.Color
function Color:lerp(other, t) end

---Returns the color as text, like `#FF8800 (255, 136, 0)`.
---@return string
function Color:toString() end

---Returns the color as a number, as Discord uses it.
---@return integer
function Color:toDec() end

---Returns the color as a hex string, like `FF8800`.
---@return string
function Color:toHex() end

---Returns red, green and blue.
---@return integer
---@return integer
---@return integer
function Color:toRGB() end

---Returns hue, saturation and value.
---@return number
---@return number
---@return number
function Color:toHSV() end

---Returns hue, saturation and lightness.
---@return number
---@return number
---@return number
function Color:toHSL() end

---Returns a copy of the color.
---@return discordia.Color
function Color:copy() end

---A point in time with microsecond precision. Without arguments, it is now. Supports adding and subtracting a Time, subtracting a Date, and comparisons.
---@class discordia.Date
---@overload fun(s?: integer, us?: integer): discordia.Date
local Date = {}

---Creates a date from an ISO 8601 timestamp, like the ones Discord sends.
---@param str string
---@return discordia.Date
function Date.fromISO(str) end

---Creates a date from the time inside a Discord ID.
---@param id string
---@return discordia.Date
function Date.fromSnowflake(id) end

---Creates a date from an `os.date('*t')` table in local time.
---@param tbl table
---@return discordia.Date
function Date.fromTable(tbl) end

---Creates a date from an `os.date('!*t')` table in UTC.
---@param tbl table
---@return discordia.Date
function Date.fromTableUTC(tbl) end

---Creates a date from seconds since 1970.
---@param s integer
---@return discordia.Date
function Date.fromSeconds(s) end

---Creates a date from milliseconds since 1970.
---@param ms integer
---@return discordia.Date
function Date.fromMilliseconds(ms) end

---Creates a date from microseconds since 1970.
---@param us integer
---@return discordia.Date
function Date.fromMicroseconds(us) end

---Returns the date as an ISO 8601 timestamp in UTC, like `2026-01-01T12:00:00Z`. Discord accepts it for embed timestamps and other dates.
---@return string
function Date:toISO() end

---Returns the smallest Discord ID of this time, useful for `before` and `after` queries.
---@return string
function Date:toSnowflake() end

---Returns the date as an `os.date('*t')` table in local time, with `usec`.
---@return table
function Date:toTable() end

---Returns the date as an `os.date('!*t')` table in UTC, with `usec`.
---@return table
function Date:toTableUTC() end

---Formats the date with `os.date`.
---@param format? string
---@return string
function Date:toString(format) end

---Returns the seconds since 1970.
---@return number
function Date:toSeconds() end

---Returns the milliseconds since 1970.
---@return number
function Date:toMilliseconds() end

---Returns the microseconds since 1970.
---@return number
function Date:toMicroseconds() end

---Returns the whole seconds and the extra microseconds.
---@return integer
---@return integer
function Date:toParts() end

---Returns a Discord timestamp that shows in each user's time zone, like `<t:1700000000:R>`.
---@param style? string A key of `enums.timestampStyle`, like `relativeTime`.
---@return string
function Date:toMention(style) end

---Calls listeners when an event is emitted. Each listener runs in its own coroutine, so it may wait for requests.
---@class discordia.Emitter
---@overload fun(): discordia.Emitter
local Emitter = {}

---Adds a listener. Returns the callback, to remove it later.
---@param eventName string
---@param callback function
---@return function
function Emitter:on(eventName, callback) end

---Adds a listener that is removed after its first call.
---@param eventName string
---@param callback function
---@return function
function Emitter:once(eventName, callback) end

---Calls every listener of the event with the arguments.
---@param eventName string
---@param ... any
function Emitter:emit(eventName, ...) end

---Returns the callbacks of an event.
---@param eventName string
---@return function[]
function Emitter:getListeners(eventName) end

---Removes a listener. Returns whether it was found.
---@param eventName string
---@param callback function
---@return boolean
function Emitter:removeListener(eventName, callback) end

---Removes every listener of an event, or of every event.
---@param eventName? string
function Emitter:removeAllListeners(eventName) end

---Waits in the current coroutine until the event is emitted and `predicate` returns true for its arguments. Returns `true` and the arguments, or `false` after `timeout` milliseconds.
---@param eventName string
---@param timeout? number
---@param predicate? function
---@return boolean success
---@return any ...
function Emitter:waitFor(eventName, timeout, predicate) end

---A read-only list of objects. `pairs` gives each object by its ID, `ipairs` and `#` work like on an array.
---@class discordia.Iterable<T>
local Iterable = {}

---Returns the object with this ID, or at this index for a number.
---@generic T
---@param self discordia.Iterable<T>
---@param key string|integer
---@return T?
function Iterable:get(key) end

---Sorts the list in place, like `table.sort`.
---@generic T
---@param self discordia.Iterable<T>
---@param sorter function
function Iterable:sort(sorter) end

---Returns an iterator over the objects, for `for obj in iterable:iter() do`.
---@generic T
---@param self discordia.Iterable<T>
---@return function
function Iterable:iter() end

---Returns a new Iterable with the objects for which `fn` returns true.
---@generic T
---@param self discordia.Iterable<T>
---@param fn function
---@return discordia.Iterable<T>
function Iterable:filter(fn) end

---Returns how many objects `fn` returns true for.
---@generic T
---@param self discordia.Iterable<T>
---@param fn function
---@return integer
function Iterable:count(fn) end

---Returns the first object for which `fn` returns true.
---@generic T
---@param self discordia.Iterable<T>
---@param fn function
---@return T?
function Iterable:find(fn) end

---Calls `fn` with every object.
---@generic T
---@param self discordia.Iterable<T>
---@param fn function
function Iterable:forEach(fn) end

---Returns the objects as a new array.
---@generic T
---@param self discordia.Iterable<T>
---@return T[]
function Iterable:toArray() end

---Returns the objects as a new table by ID.
---@generic T
---@param self discordia.Iterable<T>
---@return table
function Iterable:toTable() end

---Returns a random object.
---@generic T
---@param self discordia.Iterable<T>
---@return T?
function Iterable:random() end

---Returns a copy of the list.
---@generic T
---@param self discordia.Iterable<T>
---@return discordia.Iterable<T>
function Iterable:copy() end

---Returns a row for every object with the values of these properties, like `members:select('id', 'name')`.
---@generic T
---@param self discordia.Iterable<T>
---@param ... string
---@return table[]
function Iterable:select(...) end

---Writes log lines with date and level to the console and, if set, a file. The client has one; `client:log` writes to it.
---@class discordia.Logger
---@overload fun(level: string|integer): discordia.Logger
local Logger = {}

---Sets the highest level to write.
---@param level string|integer
function Logger:setLevel(level) end

---Sets the `os.date` format of the date. Call it without a format for the default.
---@param format? string
function Logger:setDateFormat(format) end

---Sets where console lines are written: anything with a `write` method. Call it without a stream to turn the console output off.
---@param stream? table|userdata
function Logger:setStream(stream) end

---Also appends every line to a file. Call it without a path to stop.
---@param path? string
function Logger:setFile(path) end

---Colors the level labels in the console.
function Logger:enableColors() end

---Writes the level labels without colors.
function Logger:disableColors() end

---Writes a line if `level` is at or below the logger's level. Extra arguments are formatted into `message` with `string.format`.
---@param level string|integer
---@param message string
---@param ... any
function Logger:log(level, message, ...) end

---Lets one coroutine at a time run a piece of code.
---@class discordia.Mutex
---@overload fun(): discordia.Mutex
local Mutex = {}

---Waits until the mutex is free and takes it.
function Mutex:lock() end

---Frees the mutex and wakes the next waiting coroutine. Only the coroutine that holds it can call this.
function Mutex:unlock() end

---A set of Discord permissions. Permissions are given by name, like `'sendMessages'`, or by value of `enums.permission`.
---@class discordia.Permissions: discordia.BitArray
---@overload fun(value?: integer|string|table): discordia.Permissions
local Permissions = {}

---Returns a set with every permission.
---@return discordia.Permissions
function Permissions.all() end

---Returns whether every given permission is set.
---@param ... string|integer
---@return boolean
function Permissions:has(...) end

---Sets the given permissions.
---@param ... string|integer
function Permissions:enable(...) end

---Clears the given permissions.
---@param ... string|integer
function Permissions:disable(...) end

---Returns the names of the set permissions, sorted.
---@return string[]
function Permissions:toArray() end

---Measures elapsed time with a high-resolution clock. It starts running when it is created.
---@class discordia.Stopwatch
---@overload fun(stopped?: boolean): discordia.Stopwatch
local Stopwatch = {}

---Returns the elapsed time as text.
---@return string
function Stopwatch:toString() end

---Returns the elapsed time.
---@return discordia.Time
function Stopwatch:getTime() end

---Continues a stopped stopwatch.
function Stopwatch:start() end

---Stops the stopwatch.
function Stopwatch:stop() end

---Sets the elapsed time to zero.
function Stopwatch:reset() end

---A duration, stored in microseconds. Supports `+`, `-`, `*`, `/`, `%` and comparisons.
---@class discordia.Time
---@overload fun(value?: number): discordia.Time
local Time = {}

---Returns the duration as text, like `1 hour, 5 minutes`.
---@return string
function Time:toString() end

---Creates a duration from weeks.
---@param t number
---@return discordia.Time
function Time.fromWeeks(t) end

---Creates a duration from days.
---@param t number
---@return discordia.Time
function Time.fromDays(t) end

---Creates a duration from hours.
---@param t number
---@return discordia.Time
function Time.fromHours(t) end

---Creates a duration from minutes.
---@param t number
---@return discordia.Time
function Time.fromMinutes(t) end

---Creates a duration from seconds.
---@param t number
---@return discordia.Time
function Time.fromSeconds(t) end

---Creates a duration from milliseconds.
---@param t number
---@return discordia.Time
function Time.fromMilliseconds(t) end

---Creates a duration from microseconds.
---@param t number
---@return discordia.Time
function Time.fromMicroseconds(t) end

---Creates a duration from a table with `weeks`, `days`, `hours`, `minutes`, `seconds`, `milliseconds` and `microseconds`.
---@param t table
---@return discordia.Time
function Time.fromTable(t) end

---Returns the duration in weeks.
---@return number
function Time:toWeeks() end

---Returns the duration in days.
---@return number
function Time:toDays() end

---Returns the duration in hours.
---@return number
function Time:toHours() end

---Returns the duration in minutes.
---@return number
function Time:toMinutes() end

---Returns the duration in seconds.
---@return number
function Time:toSeconds() end

---Returns the duration in milliseconds.
---@return number
function Time:toMilliseconds() end

---Returns the duration in microseconds.
---@return number
function Time:toMicroseconds() end

---Returns the duration split into `weeks`, `days`, `hours`, `minutes`, `seconds`, `milliseconds` and `microseconds`.
---@return table
function Time:toTable() end

---A connection to a voice channel, from `channel:join()`. It plays audio, encrypted end-to-end with DAVE, and reconnects on its own after network drops.
---@class discordia.VoiceConnection
---@field guildId string The ID of the guild.
---@field channelId string? The ID of the voice channel.
---@field ready boolean Whether audio can be played.
---@field playing boolean Whether audio is playing.
---@field paused boolean Whether playing is paused.
local VoiceConnection = {}

---Writes a log line through the client, prefixed with the guild ID.
---@param level string|integer
---@param message string
---@param ... any
function VoiceConnection:log(level, message, ...) end

---Plays 48 kHz stereo 16-bit PCM and waits until it ends: a string, a function that returns two samples per call, or a stream with a `read(bytes)` method. Returns the milliseconds played and why it stopped.
---@param source string|function|table
---@param duration? number Stop after these milliseconds.
---@return number?
---@return string reason
function VoiceConnection:playPCM(source, duration) end

---Plays a file or URL through ffmpeg and waits until it ends. Returns the milliseconds played and why it stopped.
---@param path string
---@param duration? number Stop after these milliseconds.
---@return number?
---@return string reason
function VoiceConnection:playFFmpeg(path, duration) end

---Pauses playing.
function VoiceConnection:pause() end

---Continues playing.
function VoiceConnection:resume() end

---Stops playing. The waiting `play` call returns.
function VoiceConnection:stop() end

---Sets the Opus bitrate in bits per second, default 64000.
---@param bitrate integer
function VoiceConnection:setBitrate(bitrate) end

---Sets the Opus encoder complexity, 0 to 10, default 5.
---@param complexity integer
function VoiceConnection:setComplexity(complexity) end

---Leaves the voice channel.
---@param reason? string Shown in the `voiceDisconnect` event.
function VoiceConnection:close(reason) end

---Every endpoint of the Discord REST API. Each method returns the decoded response, or `nil` and an error message.
---@class discordia.API
local API = {}

---`GET /applications/@me`
---@return table?
---@return string? err
function API:getMyApplication() end

---`PATCH /applications/@me`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateMyApplication(body, reason) end

---`GET /applications/{application_id}`
---@param application_id string
---@return table?
---@return string? err
function API:getApplication(application_id) end

---`PATCH /applications/{application_id}`
---@param application_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateApplication(application_id, body, reason) end

---`GET /applications/{application_id}/activity-instances/{instance_id}`
---@param application_id string
---@param instance_id string
---@return table?
---@return string? err
function API:applicationsGetActivityInstance(application_id, instance_id) end

---`POST /applications/{application_id}/attachment`
---@param application_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:uploadApplicationAttachment(application_id, body, reason) end

---`GET /applications/{application_id}/commands`
---@param application_id string
---@param query? table
---@return table?
---@return string? err
function API:listApplicationCommands(application_id, query) end

---`POST /applications/{application_id}/commands`
---@param application_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createApplicationCommand(application_id, body, reason) end

---`PUT /applications/{application_id}/commands`
---@param application_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:bulkSetApplicationCommands(application_id, body, reason) end

---`GET /applications/{application_id}/commands/{command_id}`
---@param application_id string
---@param command_id string
---@return table?
---@return string? err
function API:getApplicationCommand(application_id, command_id) end

---`PATCH /applications/{application_id}/commands/{command_id}`
---@param application_id string
---@param command_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateApplicationCommand(application_id, command_id, body, reason) end

---`DELETE /applications/{application_id}/commands/{command_id}`
---@param application_id string
---@param command_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteApplicationCommand(application_id, command_id, reason) end

---`GET /applications/{application_id}/emojis`
---@param application_id string
---@return table?
---@return string? err
function API:listApplicationEmojis(application_id) end

---`POST /applications/{application_id}/emojis`
---@param application_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createApplicationEmoji(application_id, body, reason) end

---`GET /applications/{application_id}/emojis/{emoji_id}`
---@param application_id string
---@param emoji_id string
---@return table?
---@return string? err
function API:getApplicationEmoji(application_id, emoji_id) end

---`PATCH /applications/{application_id}/emojis/{emoji_id}`
---@param application_id string
---@param emoji_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateApplicationEmoji(application_id, emoji_id, body, reason) end

---`DELETE /applications/{application_id}/emojis/{emoji_id}`
---@param application_id string
---@param emoji_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteApplicationEmoji(application_id, emoji_id, reason) end

---`GET /applications/{application_id}/entitlements`
---@param application_id string
---@param query? table
---@return table?
---@return string? err
function API:getEntitlements(application_id, query) end

---`POST /applications/{application_id}/entitlements`
---@param application_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createEntitlement(application_id, body, reason) end

---`GET /applications/{application_id}/entitlements/{entitlement_id}`
---@param application_id string
---@param entitlement_id string
---@return table?
---@return string? err
function API:getEntitlement(application_id, entitlement_id) end

---`DELETE /applications/{application_id}/entitlements/{entitlement_id}`
---@param application_id string
---@param entitlement_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteEntitlement(application_id, entitlement_id, reason) end

---`POST /applications/{application_id}/entitlements/{entitlement_id}/consume`
---@param application_id string
---@param entitlement_id string
---@param reason? string
---@return table?
---@return string? err
function API:consumeEntitlement(application_id, entitlement_id, reason) end

---`GET /applications/{application_id}/guilds/{guild_id}/commands`
---@param application_id string
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:listGuildApplicationCommands(application_id, guild_id, query) end

---`POST /applications/{application_id}/guilds/{guild_id}/commands`
---@param application_id string
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createGuildApplicationCommand(application_id, guild_id, body, reason) end

---`PUT /applications/{application_id}/guilds/{guild_id}/commands`
---@param application_id string
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:bulkSetGuildApplicationCommands(application_id, guild_id, body, reason) end

---`GET /applications/{application_id}/guilds/{guild_id}/commands/permissions`
---@param application_id string
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildApplicationCommandPermissions(application_id, guild_id) end

---`GET /applications/{application_id}/guilds/{guild_id}/commands/{command_id}`
---@param application_id string
---@param guild_id string
---@param command_id string
---@return table?
---@return string? err
function API:getGuildApplicationCommand(application_id, guild_id, command_id) end

---`PATCH /applications/{application_id}/guilds/{guild_id}/commands/{command_id}`
---@param application_id string
---@param guild_id string
---@param command_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildApplicationCommand(application_id, guild_id, command_id, body, reason) end

---`DELETE /applications/{application_id}/guilds/{guild_id}/commands/{command_id}`
---@param application_id string
---@param guild_id string
---@param command_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildApplicationCommand(application_id, guild_id, command_id, reason) end

---`GET /applications/{application_id}/guilds/{guild_id}/commands/{command_id}/permissions`
---@param application_id string
---@param guild_id string
---@param command_id string
---@return table?
---@return string? err
function API:getGuildApplicationCommandPermissions(application_id, guild_id, command_id) end

---`PUT /applications/{application_id}/guilds/{guild_id}/commands/{command_id}/permissions`
---@param application_id string
---@param guild_id string
---@param command_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:setGuildApplicationCommandPermissions(application_id, guild_id, command_id, body, reason) end

---`GET /applications/{application_id}/role-connections/metadata`
---@param application_id string
---@return table?
---@return string? err
function API:getApplicationRoleConnectionsMetadata(application_id) end

---`PUT /applications/{application_id}/role-connections/metadata`
---@param application_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateApplicationRoleConnectionsMetadata(application_id, body, reason) end

---`GET /channels/{channel_id}`
---@param channel_id string
---@return table?
---@return string? err
function API:getChannel(channel_id) end

---`PATCH /channels/{channel_id}`
---@param channel_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateChannel(channel_id, body, reason) end

---`DELETE /channels/{channel_id}`
---@param channel_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteChannel(channel_id, reason) end

---`POST /channels/{channel_id}/followers`
---@param channel_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:followChannel(channel_id, body, reason) end

---`GET /channels/{channel_id}/invites`
---@param channel_id string
---@return table?
---@return string? err
function API:listChannelInvites(channel_id) end

---`POST /channels/{channel_id}/invites`
---@param channel_id string
---@param body? table
---@param files? table
---@param reason? string
---@return table?
---@return string? err
function API:createChannelInvite(channel_id, body, files, reason) end

---`GET /channels/{channel_id}/messages`
---@param channel_id string
---@param query? table
---@return table?
---@return string? err
function API:listMessages(channel_id, query) end

---`POST /channels/{channel_id}/messages`
---@param channel_id string
---@param body? table
---@param files? table
---@param reason? string
---@return table?
---@return string? err
function API:createMessage(channel_id, body, files, reason) end

---`POST /channels/{channel_id}/messages/bulk-delete`
---@param channel_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:bulkDeleteMessages(channel_id, body, reason) end

---`GET /channels/{channel_id}/messages/pins`
---@param channel_id string
---@param query? table
---@return table?
---@return string? err
function API:listPins(channel_id, query) end

---`PUT /channels/{channel_id}/messages/pins/{message_id}`
---@param channel_id string
---@param message_id string
---@param reason? string
---@return table?
---@return string? err
function API:createPin(channel_id, message_id, reason) end

---`DELETE /channels/{channel_id}/messages/pins/{message_id}`
---@param channel_id string
---@param message_id string
---@param reason? string
---@return table?
---@return string? err
function API:deletePin(channel_id, message_id, reason) end

---`GET /channels/{channel_id}/messages/{message_id}`
---@param channel_id string
---@param message_id string
---@return table?
---@return string? err
function API:getMessage(channel_id, message_id) end

---`PATCH /channels/{channel_id}/messages/{message_id}`
---@param channel_id string
---@param message_id string
---@param body? table
---@param files? table
---@param reason? string
---@return table?
---@return string? err
function API:updateMessage(channel_id, message_id, body, files, reason) end

---`DELETE /channels/{channel_id}/messages/{message_id}`
---@param channel_id string
---@param message_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteMessage(channel_id, message_id, reason) end

---`POST /channels/{channel_id}/messages/{message_id}/crosspost`
---@param channel_id string
---@param message_id string
---@param reason? string
---@return table?
---@return string? err
function API:crosspostMessage(channel_id, message_id, reason) end

---`DELETE /channels/{channel_id}/messages/{message_id}/reactions`
---@param channel_id string
---@param message_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteAllMessageReactions(channel_id, message_id, reason) end

---`GET /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}`
---@param channel_id string
---@param message_id string
---@param emoji_name string
---@param query? table
---@return table?
---@return string? err
function API:listMessageReactionsByEmoji(channel_id, message_id, emoji_name, query) end

---`DELETE /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}`
---@param channel_id string
---@param message_id string
---@param emoji_name string
---@param reason? string
---@return table?
---@return string? err
function API:deleteAllMessageReactionsByEmoji(channel_id, message_id, emoji_name, reason) end

---`PUT /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}/@me`
---@param channel_id string
---@param message_id string
---@param emoji_name string
---@param reason? string
---@return table?
---@return string? err
function API:addMyMessageReaction(channel_id, message_id, emoji_name, reason) end

---`DELETE /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}/@me`
---@param channel_id string
---@param message_id string
---@param emoji_name string
---@param reason? string
---@return table?
---@return string? err
function API:deleteMyMessageReaction(channel_id, message_id, emoji_name, reason) end

---`DELETE /channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}/{user_id}`
---@param channel_id string
---@param message_id string
---@param emoji_name string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteUserMessageReaction(channel_id, message_id, emoji_name, user_id, reason) end

---`POST /channels/{channel_id}/messages/{message_id}/threads`
---@param channel_id string
---@param message_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createThreadFromMessage(channel_id, message_id, body, reason) end

---`GET /channels/{channel_id}/permissions/member/{user_id}`
---@param channel_id string
---@param user_id string
---@param query? table
---@return table?
---@return string? err
function API:getChannelMemberPermissions(channel_id, user_id, query) end

---`GET /channels/{channel_id}/permissions/role/{role_id}`
---@param channel_id string
---@param role_id string
---@param query? table
---@return table?
---@return string? err
function API:getChannelRolePermissions(channel_id, role_id, query) end

---`PUT /channels/{channel_id}/permissions/{overwrite_id}`
---@param channel_id string
---@param overwrite_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:setChannelPermissionOverwrite(channel_id, overwrite_id, body, reason) end

---`DELETE /channels/{channel_id}/permissions/{overwrite_id}`
---@param channel_id string
---@param overwrite_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteChannelPermissionOverwrite(channel_id, overwrite_id, reason) end

---`GET /channels/{channel_id}/pins`
---@param channel_id string
---@return table?
---@return string? err
function API:deprecatedListPins(channel_id) end

---`PUT /channels/{channel_id}/pins/{message_id}`
---@param channel_id string
---@param message_id string
---@param reason? string
---@return table?
---@return string? err
function API:deprecatedCreatePin(channel_id, message_id, reason) end

---`DELETE /channels/{channel_id}/pins/{message_id}`
---@param channel_id string
---@param message_id string
---@param reason? string
---@return table?
---@return string? err
function API:deprecatedDeletePin(channel_id, message_id, reason) end

---`GET /channels/{channel_id}/polls/{message_id}/answers/{answer_id}`
---@param channel_id string
---@param message_id string
---@param answer_id string
---@param query? table
---@return table?
---@return string? err
function API:getAnswerVoters(channel_id, message_id, answer_id, query) end

---`POST /channels/{channel_id}/polls/{message_id}/expire`
---@param channel_id string
---@param message_id string
---@param reason? string
---@return table?
---@return string? err
function API:pollExpire(channel_id, message_id, reason) end

---`PUT /channels/{channel_id}/recipients/{user_id}`
---@param channel_id string
---@param user_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:addGroupDmUser(channel_id, user_id, body, reason) end

---`DELETE /channels/{channel_id}/recipients/{user_id}`
---@param channel_id string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGroupDmUser(channel_id, user_id, reason) end

---`POST /channels/{channel_id}/send-soundboard-sound`
---@param channel_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:sendSoundboardSound(channel_id, body, reason) end

---`GET /channels/{channel_id}/thread-members`
---@param channel_id string
---@param query? table
---@return table?
---@return string? err
function API:listThreadMembers(channel_id, query) end

---`PUT /channels/{channel_id}/thread-members/@me`
---@param channel_id string
---@param reason? string
---@return table?
---@return string? err
function API:joinThread(channel_id, reason) end

---`DELETE /channels/{channel_id}/thread-members/@me`
---@param channel_id string
---@param reason? string
---@return table?
---@return string? err
function API:leaveThread(channel_id, reason) end

---`GET /channels/{channel_id}/thread-members/{user_id}`
---@param channel_id string
---@param user_id string
---@param query? table
---@return table?
---@return string? err
function API:getThreadMember(channel_id, user_id, query) end

---`PUT /channels/{channel_id}/thread-members/{user_id}`
---@param channel_id string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:addThreadMember(channel_id, user_id, reason) end

---`DELETE /channels/{channel_id}/thread-members/{user_id}`
---@param channel_id string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteThreadMember(channel_id, user_id, reason) end

---`POST /channels/{channel_id}/threads`
---@param channel_id string
---@param body? table
---@param files? table
---@param reason? string
---@return table?
---@return string? err
function API:createThread(channel_id, body, files, reason) end

---`GET /channels/{channel_id}/threads/archived/private`
---@param channel_id string
---@param query? table
---@return table?
---@return string? err
function API:listPrivateArchivedThreads(channel_id, query) end

---`GET /channels/{channel_id}/threads/archived/public`
---@param channel_id string
---@param query? table
---@return table?
---@return string? err
function API:listPublicArchivedThreads(channel_id, query) end

---`GET /channels/{channel_id}/threads/search`
---@param channel_id string
---@param query? table
---@return table?
---@return string? err
function API:threadSearch(channel_id, query) end

---`POST /channels/{channel_id}/typing`
---@param channel_id string
---@param reason? string
---@return table?
---@return string? err
function API:triggerTypingIndicator(channel_id, reason) end

---`GET /channels/{channel_id}/users/@me/threads/archived/private`
---@param channel_id string
---@param query? table
---@return table?
---@return string? err
function API:listMyPrivateArchivedThreads(channel_id, query) end

---`PUT /channels/{channel_id}/voice-status`
---@param channel_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateVoiceChannelStatus(channel_id, body, reason) end

---`GET /channels/{channel_id}/webhooks`
---@param channel_id string
---@return table?
---@return string? err
function API:listChannelWebhooks(channel_id) end

---`POST /channels/{channel_id}/webhooks`
---@param channel_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createWebhook(channel_id, body, reason) end

---`GET /gateway`
---@return table?
---@return string? err
function API:getGateway() end

---`GET /gateway/bot`
---@return table?
---@return string? err
function API:getBotGateway() end

---`GET /guilds/templates/{code}`
---@param code string
---@return table?
---@return string? err
function API:getGuildTemplate(code) end

---`GET /guilds/{guild_id}`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:getGuild(guild_id, query) end

---`PATCH /guilds/{guild_id}`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuild(guild_id, body, reason) end

---`GET /guilds/{guild_id}/audit-logs`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:listGuildAuditLogEntries(guild_id, query) end

---`GET /guilds/{guild_id}/auto-moderation/rules`
---@param guild_id string
---@return table?
---@return string? err
function API:listAutoModerationRules(guild_id) end

---`POST /guilds/{guild_id}/auto-moderation/rules`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createAutoModerationRule(guild_id, body, reason) end

---`GET /guilds/{guild_id}/auto-moderation/rules/{rule_id}`
---@param guild_id string
---@param rule_id string
---@return table?
---@return string? err
function API:getAutoModerationRule(guild_id, rule_id) end

---`PATCH /guilds/{guild_id}/auto-moderation/rules/{rule_id}`
---@param guild_id string
---@param rule_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateAutoModerationRule(guild_id, rule_id, body, reason) end

---`DELETE /guilds/{guild_id}/auto-moderation/rules/{rule_id}`
---@param guild_id string
---@param rule_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteAutoModerationRule(guild_id, rule_id, reason) end

---`GET /guilds/{guild_id}/bans`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:listGuildBans(guild_id, query) end

---`GET /guilds/{guild_id}/bans/{user_id}`
---@param guild_id string
---@param user_id string
---@return table?
---@return string? err
function API:getGuildBan(guild_id, user_id) end

---`PUT /guilds/{guild_id}/bans/{user_id}`
---@param guild_id string
---@param user_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:banUserFromGuild(guild_id, user_id, body, reason) end

---`DELETE /guilds/{guild_id}/bans/{user_id}`
---@param guild_id string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:unbanUserFromGuild(guild_id, user_id, reason) end

---`POST /guilds/{guild_id}/bulk-ban`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:bulkBanUsersFromGuild(guild_id, body, reason) end

---`GET /guilds/{guild_id}/channels`
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildChannels(guild_id) end

---`POST /guilds/{guild_id}/channels`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createGuildChannel(guild_id, body, reason) end

---`PATCH /guilds/{guild_id}/channels`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:bulkUpdateGuildChannels(guild_id, body, reason) end

---`GET /guilds/{guild_id}/emojis`
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildEmojis(guild_id) end

---`POST /guilds/{guild_id}/emojis`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createGuildEmoji(guild_id, body, reason) end

---`GET /guilds/{guild_id}/emojis/{emoji_id}`
---@param guild_id string
---@param emoji_id string
---@return table?
---@return string? err
function API:getGuildEmoji(guild_id, emoji_id) end

---`PATCH /guilds/{guild_id}/emojis/{emoji_id}`
---@param guild_id string
---@param emoji_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildEmoji(guild_id, emoji_id, body, reason) end

---`DELETE /guilds/{guild_id}/emojis/{emoji_id}`
---@param guild_id string
---@param emoji_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildEmoji(guild_id, emoji_id, reason) end

---`PUT /guilds/{guild_id}/incident-actions`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildIncidentActions(guild_id, body, reason) end

---`GET /guilds/{guild_id}/integrations`
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildIntegrations(guild_id) end

---`DELETE /guilds/{guild_id}/integrations/{integration_id}`
---@param guild_id string
---@param integration_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildIntegration(guild_id, integration_id, reason) end

---`GET /guilds/{guild_id}/invites`
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildInvites(guild_id) end

---`GET /guilds/{guild_id}/members`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:listGuildMembers(guild_id, query) end

---`PATCH /guilds/{guild_id}/members/@me`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateMyGuildMember(guild_id, body, reason) end

---`GET /guilds/{guild_id}/members/search`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:searchGuildMembers(guild_id, query) end

---`GET /guilds/{guild_id}/members/{user_id}`
---@param guild_id string
---@param user_id string
---@return table?
---@return string? err
function API:getGuildMember(guild_id, user_id) end

---`PUT /guilds/{guild_id}/members/{user_id}`
---@param guild_id string
---@param user_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:addGuildMember(guild_id, user_id, body, reason) end

---`PATCH /guilds/{guild_id}/members/{user_id}`
---@param guild_id string
---@param user_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildMember(guild_id, user_id, body, reason) end

---`DELETE /guilds/{guild_id}/members/{user_id}`
---@param guild_id string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildMember(guild_id, user_id, reason) end

---`PUT /guilds/{guild_id}/members/{user_id}/roles/{role_id}`
---@param guild_id string
---@param user_id string
---@param role_id string
---@param reason? string
---@return table?
---@return string? err
function API:addGuildMemberRole(guild_id, user_id, role_id, reason) end

---`DELETE /guilds/{guild_id}/members/{user_id}/roles/{role_id}`
---@param guild_id string
---@param user_id string
---@param role_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildMemberRole(guild_id, user_id, role_id, reason) end

---`GET /guilds/{guild_id}/messages/search`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:guildSearch(guild_id, query) end

---`GET /guilds/{guild_id}/new-member-welcome`
---@param guild_id string
---@return table?
---@return string? err
function API:getGuildNewMemberWelcome(guild_id) end

---`GET /guilds/{guild_id}/onboarding`
---@param guild_id string
---@return table?
---@return string? err
function API:getGuildsOnboarding(guild_id) end

---`PUT /guilds/{guild_id}/onboarding`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:putGuildsOnboarding(guild_id, body, reason) end

---`GET /guilds/{guild_id}/permissions/member/{user_id}`
---@param guild_id string
---@param user_id string
---@return table?
---@return string? err
function API:getGuildMemberPermissions(guild_id, user_id) end

---`GET /guilds/{guild_id}/permissions/role/{role_id}`
---@param guild_id string
---@param role_id string
---@return table?
---@return string? err
function API:getGuildRolePermissions(guild_id, role_id) end

---`GET /guilds/{guild_id}/preview`
---@param guild_id string
---@return table?
---@return string? err
function API:getGuildPreview(guild_id) end

---`GET /guilds/{guild_id}/prune`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:previewPruneGuild(guild_id, query) end

---`POST /guilds/{guild_id}/prune`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:pruneGuild(guild_id, body, reason) end

---`GET /guilds/{guild_id}/regions`
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildVoiceRegions(guild_id) end

---`GET /guilds/{guild_id}/requests`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:getGuildJoinRequests(guild_id, query) end

---`PATCH /guilds/{guild_id}/requests/{request_id}`
---@param guild_id string
---@param request_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:actionGuildJoinRequest(guild_id, request_id, body, reason) end

---`GET /guilds/{guild_id}/roles`
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildRoles(guild_id) end

---`POST /guilds/{guild_id}/roles`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createGuildRole(guild_id, body, reason) end

---`PATCH /guilds/{guild_id}/roles`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:bulkUpdateGuildRoles(guild_id, body, reason) end

---`GET /guilds/{guild_id}/roles/member-counts`
---@param guild_id string
---@return table?
---@return string? err
function API:guildRoleMemberCounts(guild_id) end

---`GET /guilds/{guild_id}/roles/{role_id}`
---@param guild_id string
---@param role_id string
---@return table?
---@return string? err
function API:getGuildRole(guild_id, role_id) end

---`PATCH /guilds/{guild_id}/roles/{role_id}`
---@param guild_id string
---@param role_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildRole(guild_id, role_id, body, reason) end

---`DELETE /guilds/{guild_id}/roles/{role_id}`
---@param guild_id string
---@param role_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildRole(guild_id, role_id, reason) end

---`GET /guilds/{guild_id}/scheduled-events`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:listGuildScheduledEvents(guild_id, query) end

---`POST /guilds/{guild_id}/scheduled-events`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createGuildScheduledEvent(guild_id, body, reason) end

---`GET /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}`
---@param guild_id string
---@param guild_scheduled_event_id string
---@param query? table
---@return table?
---@return string? err
function API:getGuildScheduledEvent(guild_id, guild_scheduled_event_id, query) end

---`PATCH /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}`
---@param guild_id string
---@param guild_scheduled_event_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildScheduledEvent(guild_id, guild_scheduled_event_id, body, reason) end

---`DELETE /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}`
---@param guild_id string
---@param guild_scheduled_event_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildScheduledEvent(guild_id, guild_scheduled_event_id, reason) end

---`POST /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/exceptions`
---@param guild_id string
---@param guild_scheduled_event_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createGuildScheduledEventException(guild_id, guild_scheduled_event_id, body, reason) end

---`PATCH /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/exceptions/{exception_id}`
---@param guild_id string
---@param guild_scheduled_event_id string
---@param exception_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildScheduledEventException(guild_id, guild_scheduled_event_id, exception_id, body, reason) end

---`DELETE /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/exceptions/{exception_id}`
---@param guild_id string
---@param guild_scheduled_event_id string
---@param exception_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildScheduledEventException(guild_id, guild_scheduled_event_id, exception_id, reason) end

---`GET /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/users`
---@param guild_id string
---@param guild_scheduled_event_id string
---@param query? table
---@return table?
---@return string? err
function API:listGuildScheduledEventUsers(guild_id, guild_scheduled_event_id, query) end

---`GET /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/users/counts`
---@param guild_id string
---@param guild_scheduled_event_id string
---@param query? table
---@return table?
---@return string? err
function API:countGuildScheduledEventUsers(guild_id, guild_scheduled_event_id, query) end

---`GET /guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/{guild_scheduled_event_exception_id}/users`
---@param guild_id string
---@param guild_scheduled_event_id string
---@param guild_scheduled_event_exception_id string
---@param query? table
---@return table?
---@return string? err
function API:listGuildScheduledEventExceptionUsers(guild_id, guild_scheduled_event_id, guild_scheduled_event_exception_id, query) end

---`GET /guilds/{guild_id}/soundboard-sounds`
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildSoundboardSounds(guild_id) end

---`POST /guilds/{guild_id}/soundboard-sounds`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createGuildSoundboardSound(guild_id, body, reason) end

---`GET /guilds/{guild_id}/soundboard-sounds/{sound_id}`
---@param guild_id string
---@param sound_id string
---@return table?
---@return string? err
function API:getGuildSoundboardSound(guild_id, sound_id) end

---`PATCH /guilds/{guild_id}/soundboard-sounds/{sound_id}`
---@param guild_id string
---@param sound_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildSoundboardSound(guild_id, sound_id, body, reason) end

---`DELETE /guilds/{guild_id}/soundboard-sounds/{sound_id}`
---@param guild_id string
---@param sound_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildSoundboardSound(guild_id, sound_id, reason) end

---`GET /guilds/{guild_id}/stickers`
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildStickers(guild_id) end

---`POST /guilds/{guild_id}/stickers`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createGuildSticker(guild_id, body, reason) end

---`GET /guilds/{guild_id}/stickers/{sticker_id}`
---@param guild_id string
---@param sticker_id string
---@return table?
---@return string? err
function API:getGuildSticker(guild_id, sticker_id) end

---`PATCH /guilds/{guild_id}/stickers/{sticker_id}`
---@param guild_id string
---@param sticker_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildSticker(guild_id, sticker_id, body, reason) end

---`DELETE /guilds/{guild_id}/stickers/{sticker_id}`
---@param guild_id string
---@param sticker_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildSticker(guild_id, sticker_id, reason) end

---`GET /guilds/{guild_id}/templates`
---@param guild_id string
---@return table?
---@return string? err
function API:listGuildTemplates(guild_id) end

---`POST /guilds/{guild_id}/templates`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createGuildTemplate(guild_id, body, reason) end

---`PUT /guilds/{guild_id}/templates/{code}`
---@param guild_id string
---@param code string
---@param reason? string
---@return table?
---@return string? err
function API:syncGuildTemplate(guild_id, code, reason) end

---`PATCH /guilds/{guild_id}/templates/{code}`
---@param guild_id string
---@param code string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildTemplate(guild_id, code, body, reason) end

---`DELETE /guilds/{guild_id}/templates/{code}`
---@param guild_id string
---@param code string
---@param reason? string
---@return table?
---@return string? err
function API:deleteGuildTemplate(guild_id, code, reason) end

---`GET /guilds/{guild_id}/threads/active`
---@param guild_id string
---@return table?
---@return string? err
function API:getActiveGuildThreads(guild_id) end

---`GET /guilds/{guild_id}/vanity-url`
---@param guild_id string
---@return table?
---@return string? err
function API:getGuildVanityUrl(guild_id) end

---`GET /guilds/{guild_id}/voice-states/@me`
---@param guild_id string
---@return table?
---@return string? err
function API:getSelfVoiceState(guild_id) end

---`PATCH /guilds/{guild_id}/voice-states/@me`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateSelfVoiceState(guild_id, body, reason) end

---`GET /guilds/{guild_id}/voice-states/{user_id}`
---@param guild_id string
---@param user_id string
---@return table?
---@return string? err
function API:getVoiceState(guild_id, user_id) end

---`PATCH /guilds/{guild_id}/voice-states/{user_id}`
---@param guild_id string
---@param user_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateVoiceState(guild_id, user_id, body, reason) end

---`GET /guilds/{guild_id}/webhooks`
---@param guild_id string
---@return table?
---@return string? err
function API:getGuildWebhooks(guild_id) end

---`GET /guilds/{guild_id}/welcome-screen`
---@param guild_id string
---@return table?
---@return string? err
function API:getGuildWelcomeScreen(guild_id) end

---`PATCH /guilds/{guild_id}/welcome-screen`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildWelcomeScreen(guild_id, body, reason) end

---`GET /guilds/{guild_id}/widget`
---@param guild_id string
---@return table?
---@return string? err
function API:getGuildWidgetSettings(guild_id) end

---`PATCH /guilds/{guild_id}/widget`
---@param guild_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateGuildWidgetSettings(guild_id, body, reason) end

---`GET /guilds/{guild_id}/widget.json`
---@param guild_id string
---@return table?
---@return string? err
function API:getGuildWidget(guild_id) end

---`GET /guilds/{guild_id}/widget.png`
---@param guild_id string
---@param query? table
---@return table?
---@return string? err
function API:getGuildWidgetPng(guild_id, query) end

---`POST /interactions/{interaction_id}/{interaction_token}/callback`
---@param interaction_id string
---@param interaction_token string
---@param body? table
---@param files? table
---@param query? table
---@param reason? string
---@return table?
---@return string? err
function API:createInteractionResponse(interaction_id, interaction_token, body, files, query, reason) end

---`GET /invites/{code}`
---@param code string
---@param query? table
---@return table?
---@return string? err
function API:inviteResolve(code, query) end

---`DELETE /invites/{code}`
---@param code string
---@param reason? string
---@return table?
---@return string? err
function API:inviteRevoke(code, reason) end

---`GET /invites/{code}/target-users`
---@param code string
---@return table?
---@return string? err
function API:getInviteTargetUsers(code) end

---`PUT /invites/{code}/target-users`
---@param code string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateInviteTargetUsers(code, body, reason) end

---`POST /invites/{code}/target-users/bulk-add`
---@param code string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:bulkAddInviteTargetUsers(code, body, reason) end

---`POST /invites/{code}/target-users/bulk-delete`
---@param code string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:bulkRemoveInviteTargetUsers(code, body, reason) end

---`GET /invites/{code}/target-users/job-status`
---@param code string
---@return table?
---@return string? err
function API:getInviteTargetUsersJobStatus(code) end

---`PUT /invites/{code}/target-users/{user_id}`
---@param code string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:addInviteTargetUser(code, user_id, reason) end

---`DELETE /invites/{code}/target-users/{user_id}`
---@param code string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:removeInviteTargetUser(code, user_id, reason) end

---`POST /lobbies`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createLobby(body, reason) end

---`PUT /lobbies`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createOrJoinLobby(body, reason) end

---`GET /lobbies/{lobby_id}`
---@param lobby_id string
---@return table?
---@return string? err
function API:getLobby(lobby_id) end

---`PATCH /lobbies/{lobby_id}`
---@param lobby_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:editLobby(lobby_id, body, reason) end

---`DELETE /lobbies/{lobby_id}`
---@param lobby_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteLobby(lobby_id, reason) end

---`PATCH /lobbies/{lobby_id}/channel-linking`
---@param lobby_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:editLobbyChannelLink(lobby_id, body, reason) end

---`DELETE /lobbies/{lobby_id}/members/@me`
---@param lobby_id string
---@param reason? string
---@return table?
---@return string? err
function API:leaveLobby(lobby_id, reason) end

---`POST /lobbies/{lobby_id}/members/@me/invites`
---@param lobby_id string
---@param reason? string
---@return table?
---@return string? err
function API:createLinkedLobbyGuildInviteForSelf(lobby_id, reason) end

---`POST /lobbies/{lobby_id}/members/bulk`
---@param lobby_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:bulkUpdateLobbyMembers(lobby_id, body, reason) end

---`PUT /lobbies/{lobby_id}/members/{user_id}`
---@param lobby_id string
---@param user_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:addLobbyMember(lobby_id, user_id, body, reason) end

---`DELETE /lobbies/{lobby_id}/members/{user_id}`
---@param lobby_id string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteLobbyMember(lobby_id, user_id, reason) end

---`POST /lobbies/{lobby_id}/members/{user_id}/invites`
---@param lobby_id string
---@param user_id string
---@param reason? string
---@return table?
---@return string? err
function API:createLinkedLobbyGuildInviteForUser(lobby_id, user_id, reason) end

---`GET /lobbies/{lobby_id}/messages`
---@param lobby_id string
---@param query? table
---@return table?
---@return string? err
function API:getLobbyMessages(lobby_id, query) end

---`POST /lobbies/{lobby_id}/messages`
---@param lobby_id string
---@param body? table
---@param files? table
---@param reason? string
---@return table?
---@return string? err
function API:createLobbyMessage(lobby_id, body, files, reason) end

---`PUT /lobbies/{lobby_id}/messages/{message_id}/moderation-metadata`
---@param lobby_id string
---@param message_id string
---@param body? table
---@param files? table
---@param reason? string
---@return table?
---@return string? err
function API:updateLobbyMessageExternalModerationMetadata(lobby_id, message_id, body, files, reason) end

---`GET /oauth2/@me`
---@return table?
---@return string? err
function API:getMyOauth2Authorization() end

---`GET /oauth2/applications/@me`
---@return table?
---@return string? err
function API:getMyOauth2Application() end

---`GET /oauth2/keys`
---@return table?
---@return string? err
function API:getPublicKeys() end

---`GET /oauth2/userinfo`
---@return table?
---@return string? err
function API:getOpenidConnectUserinfo() end

---`PUT /partner-sdk/dms/{user_id_1}/{user_id_2}/messages/{message_id}/moderation-metadata`
---@param user_id_1 string
---@param user_id_2 string
---@param message_id string
---@param body? table
---@param files? table
---@param reason? string
---@return table?
---@return string? err
function API:updateUserMessageExternalModerationMetadata(user_id_1, user_id_2, message_id, body, files, reason) end

---`POST /partner-sdk/provisional-accounts/unmerge`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:partnerSdkUnmergeProvisionalAccount(body, reason) end

---`POST /partner-sdk/provisional-accounts/unmerge/bot`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:botPartnerSdkUnmergeProvisionalAccount(body, reason) end

---`POST /partner-sdk/token`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:partnerSdkToken(body, reason) end

---`POST /partner-sdk/token/bot`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:botPartnerSdkToken(body, reason) end

---`GET /skus/{sku_id}/subscriptions`
---@param sku_id string
---@param query? table
---@return table?
---@return string? err
function API:getSkuSubscriptions(sku_id, query) end

---`GET /skus/{sku_id}/subscriptions/{subscription_id}`
---@param sku_id string
---@param subscription_id string
---@param query? table
---@return table?
---@return string? err
function API:getSkuSubscription(sku_id, subscription_id, query) end

---`GET /soundboard-default-sounds`
---@return table?
---@return string? err
function API:getSoundboardDefaultSounds() end

---`POST /stage-instances`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createStageInstance(body, reason) end

---`GET /stage-instances/{channel_id}`
---@param channel_id string
---@return table?
---@return string? err
function API:getStageInstance(channel_id) end

---`PATCH /stage-instances/{channel_id}`
---@param channel_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateStageInstance(channel_id, body, reason) end

---`DELETE /stage-instances/{channel_id}`
---@param channel_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteStageInstance(channel_id, reason) end

---`GET /sticker-packs`
---@return table?
---@return string? err
function API:listStickerPacks() end

---`GET /sticker-packs/{pack_id}`
---@param pack_id string
---@return table?
---@return string? err
function API:getStickerPack(pack_id) end

---`GET /stickers/{sticker_id}`
---@param sticker_id string
---@return table?
---@return string? err
function API:getSticker(sticker_id) end

---`GET /users/@me`
---@return table?
---@return string? err
function API:getMyUser() end

---`PATCH /users/@me`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateMyUser(body, reason) end

---`GET /users/@me/applications/{application_id}/entitlements`
---@param application_id string
---@param query? table
---@return table?
---@return string? err
function API:getCurrentUserApplicationEntitlements(application_id, query) end

---`GET /users/@me/applications/{application_id}/role-connection`
---@param application_id string
---@return table?
---@return string? err
function API:getApplicationUserRoleConnection(application_id) end

---`PUT /users/@me/applications/{application_id}/role-connection`
---@param application_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateApplicationUserRoleConnection(application_id, body, reason) end

---`DELETE /users/@me/applications/{application_id}/role-connection`
---@param application_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteApplicationUserRoleConnection(application_id, reason) end

---`POST /users/@me/channels`
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:createDm(body, reason) end

---`GET /users/@me/connections`
---@return table?
---@return string? err
function API:listMyConnections() end

---`GET /users/@me/guilds`
---@param query? table
---@return table?
---@return string? err
function API:listMyGuilds(query) end

---`DELETE /users/@me/guilds/{guild_id}`
---@param guild_id string
---@param reason? string
---@return table?
---@return string? err
function API:leaveGuild(guild_id, reason) end

---`GET /users/@me/guilds/{guild_id}/member`
---@param guild_id string
---@return table?
---@return string? err
function API:getMyGuildMember(guild_id) end

---`GET /users/{user_id}`
---@param user_id string
---@return table?
---@return string? err
function API:getUser(user_id) end

---`GET /voice/regions`
---@return table?
---@return string? err
function API:listVoiceRegions() end

---`GET /webhooks/{webhook_id}`
---@param webhook_id string
---@return table?
---@return string? err
function API:getWebhook(webhook_id) end

---`PATCH /webhooks/{webhook_id}`
---@param webhook_id string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateWebhook(webhook_id, body, reason) end

---`DELETE /webhooks/{webhook_id}`
---@param webhook_id string
---@param reason? string
---@return table?
---@return string? err
function API:deleteWebhook(webhook_id, reason) end

---`GET /webhooks/{webhook_id}/{webhook_token}`
---@param webhook_id string
---@param webhook_token string
---@return table?
---@return string? err
function API:getWebhookByToken(webhook_id, webhook_token) end

---`POST /webhooks/{webhook_id}/{webhook_token}`
---@param webhook_id string
---@param webhook_token string
---@param body? table
---@param files? table
---@param query? table
---@param reason? string
---@return table?
---@return string? err
function API:executeWebhook(webhook_id, webhook_token, body, files, query, reason) end

---`PATCH /webhooks/{webhook_id}/{webhook_token}`
---@param webhook_id string
---@param webhook_token string
---@param body? table
---@param reason? string
---@return table?
---@return string? err
function API:updateWebhookByToken(webhook_id, webhook_token, body, reason) end

---`DELETE /webhooks/{webhook_id}/{webhook_token}`
---@param webhook_id string
---@param webhook_token string
---@param reason? string
---@return table?
---@return string? err
function API:deleteWebhookByToken(webhook_id, webhook_token, reason) end

---`POST /webhooks/{webhook_id}/{webhook_token}/github`
---@param webhook_id string
---@param webhook_token string
---@param body? table
---@param query? table
---@param reason? string
---@return table?
---@return string? err
function API:executeGithubCompatibleWebhook(webhook_id, webhook_token, body, query, reason) end

---`GET /webhooks/{webhook_id}/{webhook_token}/messages/@original`
---@param webhook_id string
---@param webhook_token string
---@param query? table
---@return table?
---@return string? err
function API:getOriginalWebhookMessage(webhook_id, webhook_token, query) end

---`PATCH /webhooks/{webhook_id}/{webhook_token}/messages/@original`
---@param webhook_id string
---@param webhook_token string
---@param body? table
---@param files? table
---@param query? table
---@param reason? string
---@return table?
---@return string? err
function API:updateOriginalWebhookMessage(webhook_id, webhook_token, body, files, query, reason) end

---`DELETE /webhooks/{webhook_id}/{webhook_token}/messages/@original`
---@param webhook_id string
---@param webhook_token string
---@param query? table
---@param reason? string
---@return table?
---@return string? err
function API:deleteOriginalWebhookMessage(webhook_id, webhook_token, query, reason) end

---`GET /webhooks/{webhook_id}/{webhook_token}/messages/{message_id}`
---@param webhook_id string
---@param webhook_token string
---@param message_id string
---@param query? table
---@return table?
---@return string? err
function API:getWebhookMessage(webhook_id, webhook_token, message_id, query) end

---`PATCH /webhooks/{webhook_id}/{webhook_token}/messages/{message_id}`
---@param webhook_id string
---@param webhook_token string
---@param message_id string
---@param body? table
---@param files? table
---@param query? table
---@param reason? string
---@return table?
---@return string? err
function API:updateWebhookMessage(webhook_id, webhook_token, message_id, body, files, query, reason) end

---`DELETE /webhooks/{webhook_id}/{webhook_token}/messages/{message_id}`
---@param webhook_id string
---@param webhook_token string
---@param message_id string
---@param query? table
---@param reason? string
---@return table?
---@return string? err
function API:deleteWebhookMessage(webhook_id, webhook_token, message_id, query, reason) end

---`POST /webhooks/{webhook_id}/{webhook_token}/slack`
---@param webhook_id string
---@param webhook_token string
---@param body? table
---@param files? table
---@param query? table
---@param reason? string
---@return table?
---@return string? err
function API:executeSlackCompatibleWebhook(webhook_id, webhook_token, body, files, query, reason) end

---@class discordia.enums
---@field actionType discordia.enums.actionType
---@field activityActionType discordia.enums.activityActionType
---@field activityType discordia.enums.activityType
---@field afkTimeout discordia.enums.afkTimeout
---@field allowedMentionType discordia.enums.allowedMentionType
---@field applicationCommandHandler discordia.enums.applicationCommandHandler
---@field applicationCommandOptionType discordia.enums.applicationCommandOptionType
---@field applicationCommandPermissionType discordia.enums.applicationCommandPermissionType
---@field applicationCommandType discordia.enums.applicationCommandType
---@field applicationEventWebhooksStatus discordia.enums.applicationEventWebhooksStatus
---@field applicationExplicitContentFilterType discordia.enums.applicationExplicitContentFilterType
---@field applicationIdentityProviderAuthType discordia.enums.applicationIdentityProviderAuthType
---@field applicationIntegrationType discordia.enums.applicationIntegrationType
---@field applicationType discordia.enums.applicationType
---@field auditLogActionType discordia.enums.auditLogActionType
---@field authorType discordia.enums.authorType
---@field automodActionType discordia.enums.automodActionType
---@field automodEventType discordia.enums.automodEventType
---@field automodKeywordPresetType discordia.enums.automodKeywordPresetType
---@field automodTriggerType discordia.enums.automodTriggerType
---@field buttonStyleType discordia.enums.buttonStyleType
---@field channelPermissionOverwrite discordia.enums.channelPermissionOverwrite
---@field channelType discordia.enums.channelType
---@field connectedAccountProvider discordia.enums.connectedAccountProvider
---@field connectedAccountVisibility discordia.enums.connectedAccountVisibility
---@field embeddedActivityLocationKind discordia.enums.embeddedActivityLocationKind
---@field entitlementOwnerType discordia.enums.entitlementOwnerType
---@field entitlementTenantFulfillmentStatusResponse discordia.enums.entitlementTenantFulfillmentStatusResponse
---@field entitlementType discordia.enums.entitlementType
---@field forumLayout discordia.enums.forumLayout
---@field gatewayIntent discordia.enums.gatewayIntent
---@field guildExplicitContentFilterType discordia.enums.guildExplicitContentFilterType
---@field guildFeature discordia.enums.guildFeature
---@field guildJoinRequestApplicationStatus discordia.enums.guildJoinRequestApplicationStatus
---@field guildMFALevel discordia.enums.guildMFALevel
---@field guildMemberVerificationFormFieldType discordia.enums.guildMemberVerificationFormFieldType
---@field guildNSFWContentLevel discordia.enums.guildNSFWContentLevel
---@field guildOnboardingMode discordia.enums.guildOnboardingMode
---@field guildScheduledEventEntityType discordia.enums.guildScheduledEventEntityType
---@field guildScheduledEventPrivacyLevel discordia.enums.guildScheduledEventPrivacyLevel
---@field guildScheduledEventStatus discordia.enums.guildScheduledEventStatus
---@field guildScheduledEventUserResponse discordia.enums.guildScheduledEventUserResponse
---@field hasOption discordia.enums.hasOption
---@field integrationExpireBehaviorType discordia.enums.integrationExpireBehaviorType
---@field integrationExpireGracePeriodType discordia.enums.integrationExpireGracePeriodType
---@field integrationType discordia.enums.integrationType
---@field interactionCallbackType discordia.enums.interactionCallbackType
---@field interactionContextType discordia.enums.interactionContextType
---@field interactionType discordia.enums.interactionType
---@field inviteTargetType discordia.enums.inviteTargetType
---@field inviteType discordia.enums.inviteType
---@field locale discordia.enums.locale
---@field logLevel discordia.enums.logLevel
---@field messageComponentSeparatorSpacingSize discordia.enums.messageComponentSeparatorSpacingSize
---@field messageComponentType discordia.enums.messageComponentType
---@field messageFlag discordia.enums.messageFlag
---@field messageReferenceType discordia.enums.messageReferenceType
---@field messageShareCustomUserThemeBaseTheme discordia.enums.messageShareCustomUserThemeBaseTheme
---@field messageType discordia.enums.messageType
---@field metadataItemType discordia.enums.metadataItemType
---@field nameplatePalette discordia.enums.nameplatePalette
---@field newMemberActionType discordia.enums.newMemberActionType
---@field oauth2Scope discordia.enums.oauth2Scope
---@field onboardingPromptType discordia.enums.onboardingPromptType
---@field permission discordia.enums.permission
---@field pollLayoutType discordia.enums.pollLayoutType
---@field premiumGuildTier discordia.enums.premiumGuildTier
---@field premiumType discordia.enums.premiumType
---@field purchaseType discordia.enums.purchaseType
---@field reactionType discordia.enums.reactionType
---@field recurrenceRuleFrequency discordia.enums.recurrenceRuleFrequency
---@field recurrenceRuleMonth discordia.enums.recurrenceRuleMonth
---@field recurrenceRuleWeekday discordia.enums.recurrenceRuleWeekday
---@field searchableEmbedType discordia.enums.searchableEmbedType
---@field skuIneligibilityReason discordia.enums.skuIneligibilityReason
---@field snowflakeSelectDefaultValueType discordia.enums.snowflakeSelectDefaultValueType
---@field sortingMode discordia.enums.sortingMode
---@field sortingOrder discordia.enums.sortingOrder
---@field stageInstancesPrivacyLevel discordia.enums.stageInstancesPrivacyLevel
---@field status discordia.enums.status
---@field stickerFormatType discordia.enums.stickerFormatType
---@field stickerType discordia.enums.stickerType
---@field subscriptionResponseStatusType discordia.enums.subscriptionResponseStatusType
---@field targetUsersJobStatusType discordia.enums.targetUsersJobStatusType
---@field teamMemberRole discordia.enums.teamMemberRole
---@field teamMembershipState discordia.enums.teamMembershipState
---@field textInputStyleType discordia.enums.textInputStyleType
---@field threadAutoArchiveDuration discordia.enums.threadAutoArchiveDuration
---@field threadSearchTagSetting discordia.enums.threadSearchTagSetting
---@field threadSortOrder discordia.enums.threadSortOrder
---@field threadSortingMode discordia.enums.threadSortingMode
---@field timestampStyle discordia.enums.timestampStyle
---@field userNotificationSetting discordia.enums.userNotificationSetting
---@field verificationLevel discordia.enums.verificationLevel
---@field videoQualityMode discordia.enums.videoQualityMode
---@field webhookType discordia.enums.webhookType
---@field widgetImageStyle discordia.enums.widgetImageStyle
---@field widgetUserDiscriminator discordia.enums.widgetUserDiscriminator
local enums = {}

---@class discordia.enums.actionType
---@field applicationAuthorized string
---@field applicationCommandPermissionsUpdate string
---@field applicationDeauthorized string
---@field autoModerationActionExecution string
---@field autoModerationRuleCreate string
---@field autoModerationRuleDelete string
---@field autoModerationRuleUpdate string
---@field channelCreate string
---@field channelDelete string
---@field channelPinsUpdate string
---@field channelUpdate string
---@field entitlementCreate string
---@field entitlementDelete string
---@field entitlementUpdate string
---@field gameDirectMessageCreate string
---@field gameDirectMessageDelete string
---@field gameDirectMessageUpdate string
---@field guildAuditLogEntryCreate string
---@field guildBanAdd string
---@field guildBanRemove string
---@field guildCreate string
---@field guildDelete string
---@field guildEmojisUpdate string
---@field guildIntegrationsUpdate string
---@field guildMemberAdd string
---@field guildMemberRemove string
---@field guildMemberUpdate string
---@field guildMembersChunk string
---@field guildRoleCreate string
---@field guildRoleDelete string
---@field guildRoleUpdate string
---@field guildScheduledEventCreate string
---@field guildScheduledEventDelete string
---@field guildScheduledEventUpdate string
---@field guildScheduledEventUserAdd string
---@field guildScheduledEventUserRemove string
---@field guildSoundboardSoundCreate string
---@field guildSoundboardSoundDelete string
---@field guildSoundboardSoundUpdate string
---@field guildSoundboardSoundsUpdate string
---@field guildStickersUpdate string
---@field guildUpdate string
---@field integrationCreate string
---@field integrationDelete string
---@field integrationUpdate string
---@field interactionCreate string
---@field inviteCreate string
---@field inviteDelete string
---@field lobbyMessageCreate string
---@field lobbyMessageDelete string
---@field lobbyMessageUpdate string
---@field messageCreate string
---@field messageDelete string
---@field messageDeleteBulk string
---@field messageReactionAdd string
---@field messageReactionRemove string
---@field messageReactionRemoveAll string
---@field messageReactionRemoveEmoji string
---@field messageUpdate string
---@field presenceUpdate string
---@field questUserEnrollment string
---@field rateLimited string
---@field ready string
---@field resumed string
---@field stageInstanceCreate string
---@field stageInstanceDelete string
---@field stageInstanceUpdate string
---@field threadCreate string
---@field threadDelete string
---@field threadListSync string
---@field threadMemberUpdate string
---@field threadMembersUpdate string
---@field threadUpdate string
---@field typingStart string
---@field userUpdate string
---@field voiceChannelStatusUpdate string
---@field voiceServerUpdate string
---@field voiceStateUpdate string
---@field webhooksUpdate string

---@class discordia.enums.activityActionType
---@field join integer
---@field joinRequest integer
---@field listen integer
---@field spectate integer
---@field streamRequest integer

---@class discordia.enums.activityType
---@field competing integer
---@field custom integer
---@field listening integer
---@field playing integer
---@field streaming integer
---@field watching integer

---@class discordia.enums.afkTimeout
---@field fifteenMinutes integer
---@field fiveMinutes integer
---@field oneHour integer
---@field oneMinute integer
---@field thirtyMinutes integer

---@class discordia.enums.allowedMentionType
---@field everyone string
---@field roles string
---@field users string

---@class discordia.enums.applicationCommandHandler
---@field appHandler integer
---@field discordLaunchActivity integer

---@class discordia.enums.applicationCommandOptionType
---@field attachment integer
---@field boolean integer
---@field channel integer
---@field integer integer
---@field mentionable integer
---@field number integer
---@field role integer
---@field string integer
---@field subCommand integer
---@field subCommandGroup integer
---@field user integer

---@class discordia.enums.applicationCommandPermissionType
---@field channel integer
---@field role integer
---@field user integer

---@class discordia.enums.applicationCommandType
---@field chat integer
---@field message integer
---@field primaryEntryPoint integer
---@field user integer

---@class discordia.enums.applicationEventWebhooksStatus
---@field disabled integer
---@field disabledByDiscord integer
---@field enabled integer

---@class discordia.enums.applicationExplicitContentFilterType
---@field always integer
---@field inherit integer

---@class discordia.enums.applicationIdentityProviderAuthType
---@field appleIdToken string
---@field discordBotIssuedAccessToken string
---@field epicOnlineServicesAccessToken string
---@field epicOnlineServicesIdToken string
---@field oidc string
---@field playstationNetworkIdToken string
---@field steamSessionTicket string
---@field unityServicesIdToken string

---@class discordia.enums.applicationIntegrationType
---@field guildInstall integer
---@field userInstall integer

---@class discordia.enums.applicationType
---@field guildRoleSubscriptions integer

---@class discordia.enums.auditLogActionType
---@field applicationCommandPermissionUpdate integer
---@field autoModerationBlockMessage integer
---@field autoModerationFlagToChannel integer
---@field autoModerationQuarantineUser integer
---@field autoModerationRuleCreate integer
---@field autoModerationRuleDelete integer
---@field autoModerationRuleUpdate integer
---@field autoModerationUserCommDisabled integer
---@field botAdd integer
---@field channelCreate integer
---@field channelDelete integer
---@field channelOverwriteCreate integer
---@field channelOverwriteDelete integer
---@field channelOverwriteUpdate integer
---@field channelPositionUpdate integer
---@field channelUpdate integer
---@field creatorMonetizationRequestCreated integer
---@field creatorMonetizationTermsAccepted integer
---@field emojiCreate integer
---@field emojiDelete integer
---@field emojiUpdate integer
---@field guildHomeFeatureItem integer
---@field guildHomeRemoveItem integer
---@field guildProfileUpdate integer
---@field guildScheduledEventCreate integer
---@field guildScheduledEventDelete integer
---@field guildScheduledEventExceptionCreate integer
---@field guildScheduledEventExceptionDelete integer
---@field guildScheduledEventExceptionUpdate integer
---@field guildScheduledEventUpdate integer
---@field guildUpdate integer
---@field harmfulLinksBlockedMessage integer
---@field homeSettingsCreate integer
---@field homeSettingsUpdate integer
---@field integrationCreate integer
---@field integrationDelete integer
---@field integrationUpdate integer
---@field inviteCreate integer
---@field inviteDelete integer
---@field inviteUpdate integer
---@field memberBanAdd integer
---@field memberBanRemove integer
---@field memberDisconnect integer
---@field memberKick integer
---@field memberMove integer
---@field memberPrune integer
---@field memberRoleUpdate integer
---@field memberUpdate integer
---@field messageBulkDelete integer
---@field messageDelete integer
---@field messagePin integer
---@field messageUnpin integer
---@field onboardingCreate integer
---@field onboardingPromptCreate integer
---@field onboardingPromptDelete integer
---@field onboardingPromptUpdate integer
---@field onboardingUpdate integer
---@field roleCreate integer
---@field roleDelete integer
---@field rolePositionUpdate integer
---@field roleUpdate integer
---@field soundboardSoundCreate integer
---@field soundboardSoundDelete integer
---@field soundboardSoundUpdate integer
---@field stageInstanceCreate integer
---@field stageInstanceDelete integer
---@field stageInstanceUpdate integer
---@field stickerCreate integer
---@field stickerDelete integer
---@field stickerUpdate integer
---@field threadCreate integer
---@field threadDelete integer
---@field threadUpdate integer
---@field voiceChannelStatusCreate integer
---@field voiceChannelStatusDelete integer
---@field webhookCreate integer
---@field webhookDelete integer
---@field webhookUpdate integer

---@class discordia.enums.authorType
---@field bot string
---@field noBot string
---@field noUser string
---@field noWebhook string
---@field user string
---@field webhook string

---@class discordia.enums.automodActionType
---@field blockMessage integer
---@field flagToChannel integer
---@field quarantineUser integer
---@field userCommunicationDisabled integer

---@class discordia.enums.automodEventType
---@field guildMemberJoinOrUpdate integer
---@field messageSend integer

---@class discordia.enums.automodKeywordPresetType
---@field profanity integer
---@field sexualContent integer
---@field slurs integer

---@class discordia.enums.automodTriggerType
---@field defaultKeywordList integer
---@field keyword integer
---@field mentionSpam integer
---@field mlSpam integer
---@field userProfile integer

---@class discordia.enums.buttonStyleType
---@field danger integer
---@field link integer
---@field premium integer
---@field primary integer
---@field secondary integer
---@field success integer

---@class discordia.enums.channelPermissionOverwrite
---@field member integer
---@field role integer

---@class discordia.enums.channelType
---@field announcementThread integer
---@field dm integer
---@field groupDm integer
---@field guildAnnouncement integer
---@field guildCategory integer
---@field guildDirectory integer
---@field guildForum integer
---@field guildStageVoice integer
---@field guildText integer
---@field guildVoice integer
---@field privateThread integer
---@field publicThread integer

---@class discordia.enums.connectedAccountProvider
---@field battlenet string
---@field bluesky string
---@field bungie string
---@field domain string
---@field ebay string
---@field epicGames string
---@field facebook string
---@field github string
---@field instagram string
---@field leagueOfLegends string
---@field letterboxd string
---@field mastodon string
---@field paypal string
---@field playstation string
---@field reddit string
---@field riotGames string
---@field roblox string
---@field skype string
---@field spotify string
---@field steam string
---@field tiktok string
---@field twitch string
---@field twitter string
---@field xbox string
---@field youtube string

---@class discordia.enums.connectedAccountVisibility
---@field everyone integer
---@field none integer

---@class discordia.enums.embeddedActivityLocationKind
---@field guildChannel string
---@field party string
---@field privateChannel string

---@class discordia.enums.entitlementOwnerType
---@field guild integer
---@field user integer

---@class discordia.enums.entitlementTenantFulfillmentStatusResponse
---@field fulfilled integer
---@field fulfillmentFailed integer
---@field fulfillmentNeeded integer
---@field fulfillmentNotNeeded integer
---@field unfulfilled integer
---@field unfulfillmentFailed integer
---@field unfulfillmentNeeded integer
---@field unknown integer

---@class discordia.enums.entitlementType
---@field applicationSubscription integer
---@field questReward integer

---@class discordia.enums.forumLayout
---@field default integer
---@field grid integer
---@field list integer

---@class discordia.enums.gatewayIntent
---@field autoModerationConfiguration integer
---@field autoModerationExecution integer
---@field directMessagePolls integer
---@field directMessageReactions integer
---@field directMessageTyping integer
---@field directMessages integer
---@field guildExpressions integer
---@field guildIntegrations integer
---@field guildInvites integer
---@field guildMembers integer
---@field guildMessagePolls integer
---@field guildMessageReactions integer
---@field guildMessageTyping integer
---@field guildMessages integer
---@field guildModeration integer
---@field guildPresences integer
---@field guildScheduledEvents integer
---@field guildVoiceStates integer
---@field guildWebhooks integer
---@field guilds integer
---@field messageContent integer

---@class discordia.enums.guildExplicitContentFilterType
---@field allMembers integer
---@field disabled integer
---@field membersWithoutRoles integer

---@class discordia.enums.guildFeature
---@field animatedBanner string
---@field animatedIcon string
---@field applicationCommandPermissionsV2 string
---@field autoModeration string
---@field banner string
---@field community string
---@field creatorMonetizableProvisional string
---@field creatorStorePage string
---@field developerSupportServer string
---@field discoverable string
---@field featurable string
---@field inviteSplash string
---@field invitesDisabled string
---@field memberVerificationGateEnabled string
---@field moreStickers string
---@field news string
---@field officialGameGuild string
---@field partnered string
---@field previewEnabled string
---@field pruneRequiresAdmin string
---@field raidAlertsDisabled string
---@field roleIcons string
---@field roleSubscriptionsAvailableForPurchase string
---@field roleSubscriptionsEnabled string
---@field ticketedEventsEnabled string
---@field vanityUrl string
---@field verified string
---@field vipRegions string
---@field welcomeScreenEnabled string

---@class discordia.enums.guildJoinRequestApplicationStatus
---@field approved string
---@field rejected string
---@field started string
---@field submitted string

---@class discordia.enums.guildMFALevel
---@field elevated integer
---@field none integer

---@class discordia.enums.guildMemberVerificationFormFieldType
---@field multipleChoice string
---@field paragraph string
---@field terms string
---@field textInput string

---@class discordia.enums.guildNSFWContentLevel
---@field ageRestricted integer
---@field default integer
---@field explicit integer
---@field safe integer

---@class discordia.enums.guildOnboardingMode
---@field onboardingAdvanced integer
---@field onboardingDefault integer

---@class discordia.enums.guildScheduledEventEntityType
---@field external integer
---@field none integer
---@field stageInstance integer
---@field voice integer

---@class discordia.enums.guildScheduledEventPrivacyLevel
---@field guildOnly integer

---@class discordia.enums.guildScheduledEventStatus
---@field active integer
---@field canceled integer
---@field completed integer
---@field scheduled integer

---@class discordia.enums.guildScheduledEventUserResponse
---@field interested integer
---@field uninterested integer

---@class discordia.enums.hasOption
---@field embed string
---@field file string
---@field image string
---@field link string
---@field noEmbed string
---@field noFile string
---@field noImage string
---@field noLink string
---@field noPoll string
---@field noSnapshot string
---@field noSound string
---@field noSticker string
---@field noVideo string
---@field poll string
---@field snapshot string
---@field sound string
---@field sticker string
---@field video string

---@class discordia.enums.integrationExpireBehaviorType
---@field kick integer
---@field removeRole integer

---@class discordia.enums.integrationExpireGracePeriodType
---@field fourteenDays integer
---@field oneDay integer
---@field sevenDays integer
---@field thirtyDays integer
---@field threeDays integer

---@class discordia.enums.integrationType
---@field discord string
---@field guildSubscription string
---@field twitch string
---@field youtube string

---@class discordia.enums.interactionCallbackType
---@field applicationCommandAutocompleteResult integer
---@field channelMessageWithSource integer
---@field deferredChannelMessageWithSource integer
---@field deferredUpdateMessage integer
---@field launchActivity integer
---@field modal integer
---@field pong integer
---@field socialLayerSkuPurchaseEligibility integer
---@field updateMessage integer

---@class discordia.enums.interactionContextType
---@field botDm integer
---@field guild integer
---@field privateChannel integer

---@class discordia.enums.interactionType
---@field applicationCommand integer
---@field applicationCommandAutocomplete integer
---@field messageComponent integer
---@field modalSubmit integer
---@field ping integer
---@field socialLayerSkuPurchaseEligibility integer

---@class discordia.enums.inviteTargetType
---@field embeddedApplication integer
---@field roleSubscriptionsPurchase integer
---@field stream integer

---@class discordia.enums.inviteType
---@field friend integer
---@field groupDm integer
---@field guild integer

---@class discordia.enums.locale
---@field ar string
---@field bg string
---@field cs string
---@field da string
---@field de string
---@field el string
---@field enGb string
---@field enUs string
---@field es419 string
---@field esEs string
---@field fi string
---@field fr string
---@field he string
---@field hi string
---@field hr string
---@field hu string
---@field id string
---@field it string
---@field ja string
---@field ko string
---@field lt string
---@field nl string
---@field no string
---@field pl string
---@field ptBr string
---@field ro string
---@field ru string
---@field svSe string
---@field th string
---@field tr string
---@field uk string
---@field vi string
---@field zhCn string
---@field zhTw string

---@class discordia.enums.logLevel
---@field critical integer
---@field debug integer
---@field error integer
---@field info integer
---@field none integer
---@field warning integer

---@class discordia.enums.messageComponentSeparatorSpacingSize
---@field large integer
---@field small integer

---@class discordia.enums.messageComponentType
---@field actionRow integer
---@field button integer
---@field channelSelect integer
---@field checkbox integer
---@field checkboxGroup integer
---@field container integer
---@field file integer
---@field fileUpload integer
---@field label integer
---@field mediaGallery integer
---@field mentionableSelect integer
---@field radioGroup integer
---@field roleSelect integer
---@field section integer
---@field separator integer
---@field stringSelect integer
---@field textDisplay integer
---@field textInput integer
---@field thumbnail integer
---@field userSelect integer

---@class discordia.enums.messageFlag
---@field crossposted integer
---@field ephemeral integer
---@field failedToMentionSomeRolesInThread integer
---@field hasSnapshot integer
---@field hasThread integer
---@field isComponentsV2 integer
---@field isCrosspost integer
---@field isVoiceMessage integer
---@field loading integer
---@field sourceMessageDeleted integer
---@field suppressEmbeds integer
---@field suppressNotifications integer
---@field urgent integer

---@class discordia.enums.messageReferenceType
---@field default integer

---@class discordia.enums.messageShareCustomUserThemeBaseTheme
---@field dark integer
---@field darker integer
---@field light integer
---@field midnight integer
---@field unset integer

---@class discordia.enums.messageType
---@field autoModerationAction integer
---@field call integer
---@field channelFollowAdd integer
---@field channelIconChange integer
---@field channelNameChange integer
---@field channelPinnedMessage integer
---@field chatInputCommand integer
---@field contextMenuCommand integer
---@field default integer
---@field guildApplicationPremiumSubscription integer
---@field guildBoost integer
---@field guildBoostTier1 integer
---@field guildBoostTier2 integer
---@field guildBoostTier3 integer
---@field guildDiscoveryDisqualified integer
---@field guildDiscoveryGracePeriodFinalWarning integer
---@field guildDiscoveryGracePeriodInitialWarning integer
---@field guildDiscoveryRequalified integer
---@field guildIncidentAlertModeDisabled integer
---@field guildIncidentAlertModeEnabled integer
---@field guildIncidentReportFalseAlarm integer
---@field guildIncidentReportRaid integer
---@field guildInviteReminder integer
---@field hdStreamingUpgraded integer
---@field interactionPremiumUpsell integer
---@field pollResult integer
---@field recipientAdd integer
---@field recipientRemove integer
---@field reply integer
---@field roleSubscriptionPurchase integer
---@field stageEnd integer
---@field stageSpeaker integer
---@field stageStart integer
---@field stageTopic integer
---@field threadCreated integer
---@field threadStarterMessage integer
---@field userJoin integer

---@class discordia.enums.metadataItemType
---@field booleanEqual integer
---@field booleanNotEqual integer
---@field datetimeGreaterThanEqual integer
---@field datetimeLessThanEqual integer
---@field integerEqual integer
---@field integerGreaterThanEqual integer
---@field integerLessThanEqual integer
---@field integerNotEqual integer

---@class discordia.enums.nameplatePalette
---@field berry string
---@field black string
---@field bubbleGum string
---@field clover string
---@field cobalt string
---@field crimson string
---@field forest string
---@field lemon string
---@field sky string
---@field teal string
---@field violet string
---@field white string

---@class discordia.enums.newMemberActionType
---@field talk integer
---@field view integer

---@class discordia.enums.oauth2Scope
---@field activitiesInvitesWrite string
---@field activitiesRead string
---@field activitiesWrite string
---@field applicationsBuildsRead string
---@field applicationsBuildsUpload string
---@field applicationsCommands string
---@field applicationsCommandsPermissionsUpdate string
---@field applicationsCommandsUpdate string
---@field applicationsEntitlements string
---@field applicationsStoreUpdate string
---@field bot string
---@field connections string
---@field dmChannelsRead string
---@field email string
---@field gdmJoin string
---@field guilds string
---@field guildsJoin string
---@field guildsMembersRead string
---@field identify string
---@field messagesRead string
---@field openid string
---@field relationshipsRead string
---@field roleConnectionsWrite string
---@field rpc string
---@field rpcActivitiesWrite string
---@field rpcNotificationsRead string
---@field rpcScreenshareRead string
---@field rpcScreenshareWrite string
---@field rpcVideoRead string
---@field rpcVideoWrite string
---@field rpcVoiceRead string
---@field rpcVoiceWrite string
---@field voice string
---@field webhookIncoming string

---@class discordia.enums.onboardingPromptType
---@field dropdown integer
---@field multipleChoice integer

---@class discordia.enums.permission
---@field addReactions integer
---@field administrator integer
---@field attachFiles integer
---@field banMembers integer
---@field bypassSlowmode integer
---@field changeNickname integer
---@field connect integer
---@field createEvents integer
---@field createGuildExpressions integer
---@field createInstantInvite integer
---@field createPrivateThreads integer
---@field createPublicThreads integer
---@field deafenMembers integer
---@field embedLinks integer
---@field kickMembers integer
---@field manageChannels integer
---@field manageEvents integer
---@field manageGuild integer
---@field manageGuildExpressions integer
---@field manageMessages integer
---@field manageNicknames integer
---@field manageRoles integer
---@field manageThreads integer
---@field manageWebhooks integer
---@field mentionEveryone integer
---@field moderateMembers integer
---@field moveMembers integer
---@field muteMembers integer
---@field pinMessages integer
---@field prioritySpeaker integer
---@field readMessageHistory integer
---@field requestToSpeak integer
---@field sendMessages integer
---@field sendMessagesInThreads integer
---@field sendPolls integer
---@field sendTtsMessages integer
---@field sendVoiceMessages integer
---@field setVoiceChannelStatus integer
---@field speak integer
---@field stream integer
---@field useApplicationCommands integer
---@field useEmbeddedActivities integer
---@field useExternalApps integer
---@field useExternalEmojis integer
---@field useExternalSounds integer
---@field useExternalStickers integer
---@field useSoundboard integer
---@field useVad integer
---@field viewAuditLog integer
---@field viewChannel integer
---@field viewCreatorMonetizationAnalytics integer
---@field viewGuildInsights integer

---@class discordia.enums.pollLayoutType
---@field default integer

---@class discordia.enums.premiumGuildTier
---@field none integer
---@field tier1 integer
---@field tier2 integer
---@field tier3 integer

---@class discordia.enums.premiumType
---@field none integer
---@field tier0 integer
---@field tier1 integer
---@field tier2 integer

---@class discordia.enums.purchaseType
---@field guildProduct integer

---@class discordia.enums.reactionType
---@field burst integer
---@field normal integer

---@class discordia.enums.recurrenceRuleFrequency
---@field daily integer
---@field monthly integer
---@field weekly integer
---@field yearly integer

---@class discordia.enums.recurrenceRuleMonth
---@field april integer
---@field august integer
---@field december integer
---@field february integer
---@field january integer
---@field july integer
---@field june integer
---@field march integer
---@field may integer
---@field november integer
---@field october integer
---@field september integer

---@class discordia.enums.recurrenceRuleWeekday
---@field friday integer
---@field monday integer
---@field saturday integer
---@field sunday integer
---@field thursday integer
---@field tuesday integer
---@field wednesday integer

---@class discordia.enums.searchableEmbedType
---@field article string
---@field gifv string
---@field image string
---@field sound string
---@field video string

---@class discordia.enums.skuIneligibilityReason
---@field other integer
---@field ownsSkuOrBundleComponent integer
---@field platformRestriction integer

---@class discordia.enums.snowflakeSelectDefaultValueType
---@field channel string
---@field role string
---@field user string

---@class discordia.enums.sortingMode
---@field relevance string
---@field timestamp string

---@class discordia.enums.sortingOrder
---@field asc string
---@field desc string

---@class discordia.enums.stageInstancesPrivacyLevel
---@field guildOnly integer
---@field public integer

---@class discordia.enums.status
---@field dnd string
---@field idle string
---@field invisible string
---@field online string

---@class discordia.enums.stickerFormatType
---@field apng integer
---@field gif integer
---@field lottie integer
---@field png integer

---@class discordia.enums.stickerType
---@field guild integer
---@field standard integer

---@class discordia.enums.subscriptionResponseStatusType
---@field active integer
---@field ending integer
---@field inactive integer

---@class discordia.enums.targetUsersJobStatusType
---@field completed integer
---@field failed integer
---@field processing integer
---@field unspecified integer

---@class discordia.enums.teamMemberRole
---@field admin string
---@field developer string
---@field readOnly string

---@class discordia.enums.teamMembershipState
---@field accepted integer
---@field invited integer

---@class discordia.enums.textInputStyleType
---@field paragraph integer
---@field short integer

---@class discordia.enums.threadAutoArchiveDuration
---@field oneDay integer
---@field oneHour integer
---@field sevenDay integer
---@field threeDay integer

---@class discordia.enums.threadSearchTagSetting
---@field matchAll string
---@field matchSome string

---@class discordia.enums.threadSortOrder
---@field creationDate integer
---@field latestActivity integer

---@class discordia.enums.threadSortingMode
---@field archiveTime string
---@field creationTime string
---@field lastMessageTime string
---@field relevance string

---@class discordia.enums.timestampStyle
---@field longDate string
---@field longDateTime string
---@field longTime string
---@field relativeTime string
---@field shortDate string
---@field shortDateTime string
---@field shortTime string

---@class discordia.enums.userNotificationSetting
---@field allMessages integer
---@field onlyMentions integer

---@class discordia.enums.verificationLevel
---@field high integer
---@field low integer
---@field medium integer
---@field none integer
---@field veryHigh integer

---@class discordia.enums.videoQualityMode
---@field auto integer
---@field full integer

---@class discordia.enums.webhookType
---@field applicationIncoming integer
---@field channelFollower integer
---@field guildIncoming integer

---@class discordia.enums.widgetImageStyle
---@field banner1 string
---@field banner2 string
---@field banner3 string
---@field banner4 string
---@field shield string

---@class discordia.enums.widgetUserDiscriminator
---@field zeroes string

return discordia
