--[=[
@c Client x Emitter
@op options table
@d The bot. It connects to Discord, keeps the cache up to date and emits the [events](Events.md). Options: `tokenPrefix` (default `'Bot '`), `logLevel` (default `enums.logLevel.info`), `gatewayIntents` (default: every intent that is not privileged), `shardCount` (default: what Discord recommends) and `messageCacheSize` (default `1000`).
]=]

local json = require('json')
local class = require('../class')
local enums = require('../enums')
local typing = require('../typing')
local package = require('../../package')

local constants = require('../constants')
local helpers = require('../helpers')

local API = require('./API')
local Shard = require('./Shard')
local events = require('./events')
local Channel = require('../containers/Channel')
local Emoji = require('../containers/Emoji')
local Entitlement = require('../containers/Entitlement')
local Guild = require('../containers/Guild')
local Invite = require('../containers/Invite')
local Member = require('../containers/Member')
local Message = require('../containers/Message')
local Sticker = require('../containers/Sticker')
local User = require('../containers/User')
local Webhook = require('../containers/Webhook')
local VoiceConnection = require('../voice/VoiceConnection')
local voiceLibs = require('../voice/libs')
local Iterable = require('../utils/Iterable')
local Logger = require('../utils/Logger')
local Emitter = require('../utils/Emitter')

local checkOptions = typing.checkOptions
local checkStringStrict = typing.checkStringStrict
local checkInteger = typing.checkInteger
local now, sleepUntil = helpers.now, helpers.sleepUntil
local bor = bit.bor

local EPHEMERAL = enums.messageFlag.ephemeral
local COMPONENTS_V2 = enums.messageFlag.isComponentsV2
local ACTION_ROW = enums.messageComponentType.actionRow

local IDENTIFY_DELAY = constants.IDENTIFY_DELAY
local MEMBER_REQUEST_TIMEOUT = 10000
local REQUEST_GUILD_MEMBERS = 8
local REQUEST_SOUNDBOARD_SOUNDS = 31
local PRIVILEGED = {guildMembers = true, guildPresences = true, messageContent = true}

local defaultIntents = 0
for k, v in pairs(enums.gatewayIntent) do
	if not PRIVILEGED[k] then
		defaultIntents = defaultIntents + v
	end
end

local Client, get = class('Client', Emitter)

local defaultOptions = {
	tokenPrefix = {'Bot ', checkStringStrict},
	logLevel = {enums.logLevel.info, enums.logLevel},
	gatewayIntents = {defaultIntents, checkInteger},
	shardCount = {nil, checkInteger},
	messageCacheSize = {1000, checkInteger},
}

function Client:__init(options)
	Emitter.__init(self)
	options = checkOptions(options, defaultOptions)
	self._tokenPrefix = options.tokenPrefix
	self._logger = Logger(options.logLevel)
	self._api = API(self)
	self._intents = options.gatewayIntents
	self._shardCount = options.shardCount
	self._shards = {}
	self._identifyTimes = {}
	self._users = setmetatable({}, {__mode = 'v'})
	self._guilds = {}
	self._channels = {}
	self._channelGroups = {}
	self._roles = {}
	self._members = {}
	self._dms = {}
	self._messages = {}
	self._messageIds = {}
	self._messageIndex = 0
	self._messageCacheSize = options.messageCacheSize
	self._voice = {}
	self._voiceStates = {}
	self._presences = {}
	self._scheduledEvents = {}
	self._stageInstances = {}
	self._soundboardSounds = {}
	self._memberRequests = {}
	self._nonce = 0
end

--[=[
@m run
@p token string The bot token from the Developer Portal.
@d Logs in and connects every shard. Returns at once; the `ready` event tells when every guild is loaded.
]=]
function Client:run(token)

	token = checkStringStrict(token)
	self:log('info', 'Discordia %s', package.version)
	self:log('info', 'Connecting to Discord...')

	local api = self._api
	api:setToken(token)
	self._token = token:gsub('^' .. self._tokenPrefix, '')

	return coroutine.wrap(function()

		local gateway, err = api:getBotGateway()
		if not gateway then
			return self:log('critical', 'Could not get gateway: %s', err)
		end

		local count = self._shardCount or gateway.shards
		local limit = gateway.session_start_limit
		if limit.remaining < count then
			return self:log('critical', 'Session start limit reached, resets in %i seconds', limit.reset_after / 1000)
		end

		self._shardCount = count
		self._maxConcurrency = limit.max_concurrency
		self:log('info', 'Starting %i shard(s)', count)

		for id = 0, count - 1 do
			local shard = Shard(id, self)
			self._shards[id] = shard
			coroutine.wrap(shard.connect)(shard, gateway.url)
		end

	end)()

end

--[=[
@m stop
@d Disconnects every shard.
]=]
function Client:stop()
	for _, shard in pairs(self._shards) do
		shard:disconnect()
	end
end

function Client:_waitIdentify(id)
	local key = id % self._maxConcurrency
	local t = math.max(now(), self._identifyTimes[key] or 0)
	self._identifyTimes[key] = t + IDENTIFY_DELAY
	return sleepUntil(t)
end

--[=[
@e dispatch
@p name string The event name, like `MESSAGE_CREATE`.
@p data table
@p shardId integer
@d Emitted for every gateway event before it is handled, with Discord's raw data. Useful for events Discordia does not know yet.
]=]
function Client:_dispatch(t, d, shard)
	self:emit('dispatch', t, d, shard._id)
	local handler = events[t]
	if handler then
		return handler(d, self, shard)
	end
end

function Client:_newUser(data)
	local user = User(data, self)
	self._users[user.id] = user
	return user
end

function Client:_payload(payload)
	if type(payload) == 'string' then
		return {content = payload}
	end
	local flags = payload.flags or 0
	if payload.ephemeral then
		payload.ephemeral = nil
		flags = bor(flags, EPHEMERAL)
	end
	for _, component in ipairs(payload.components or {}) do
		if component.type ~= ACTION_ROW then
			flags = bor(flags, COMPONENTS_V2)
			break
		end
	end
	if flags ~= 0 then
		payload.flags = flags
	end
	return payload
end

function Client:_dmChannel(userId)
	local id = self._dms[userId]
	if id then return id end
	local data, err = self._api:createDm({recipient_id = userId})
	if not data then return nil, err end
	self._dms[userId] = data.id
	return data.id
end

function Client:_message(data, err)
	if data then
		return Message(data, self)
	end
	return nil, err
end

function Client:_done(data, err)
	if data then
		return true
	end
	return false, err
end

function Client:_object(constructor, guildId, data, err)
	if not data then
		return nil, err
	end
	if data.guild_id == nil then
		data.guild_id = guildId
	end
	return constructor(data, self)
end

function Client:_list(constructor, guildId, data, err)
	if not data then
		return nil, err
	end
	local objects = {}
	for _, v in ipairs(data) do
		table.insert(objects, self:_object(constructor, guildId, v))
	end
	return Iterable(objects, 'id')
end

function Client:_appId()
	if self._applicationId then
		return self._applicationId
	end
	local application, err = self._api:getMyApplication()
	if not application then
		return nil, err
	end
	self._applicationId = application.id
	return application.id
end

--[=[@p api API The REST client, with a method for every Discord endpoint. See the [API](API.md) page.]=]
function get:api()
	return self._api
end

--[=[@p user User? The bot's user. Set when the first shard is ready.]=]
function get:user()
	return self._user
end

--[=[
@m getGuild
@t http
@p id string
@r Guild
@d Returns a guild from the cache, or requests it when it is not cached.
]=]
function Client:getGuild(id)
	local guild = self._guilds[id]
	if guild then return guild end
	return self:_object(Guild, nil, self._api:getGuild(id))
end

--[=[
@m getGuilds
@t mem
@r Iterable<Guild>
@d Returns every cached guild.
]=]
function Client:getGuilds()
	local arr = {}
	for _, guild in pairs(self._guilds) do
		table.insert(arr, guild)
	end
	return Iterable(arr, 'id')
end

--[=[
@m getChannel
@t http
@p id string
@r Channel
@d Returns a channel or thread from the cache, or requests it when it is not cached.
]=]
function Client:getChannel(id)
	local group = self._channelGroups[id]
	if group then return self._channels[group][id] end
	return self:_object(Channel, nil, self._api:getChannel(id))
end

--[=[
@m getUser
@t http
@p id string
@r User
@d Returns a user from the cache, or requests it when it is not cached.
]=]
function Client:getUser(id)
	local user = self._users[id]
	if user then return user end
	return self:_object(User, nil, self._api:getUser(id))
end

--[=[
@m getMessage
@t http
@p channelId string
@p id string
@r Message
@d Returns a message from the message cache, or requests it when it is not cached.
]=]
function Client:getMessage(channelId, id)
	local message = self._messages[id]
	if message and message.channelId == channelId then return message end
	return self:_message(self._api:getMessage(channelId, id))
end

--[=[
@m getMember
@t http
@p guildId string
@p userId string
@r Member
@d Returns a guild member from the cache, or requests it when it is not cached.
]=]
function Client:getMember(guildId, userId)
	local members = self._members[guildId]
	local member = members and members[userId]
	if member then return member end
	return self:_object(Member, guildId, self._api:getGuildMember(guildId, userId))
end

function Client:_presence()
	return {since = json.null, activities = {self._activity}, status = self._status or 'online', afk = false}
end

function Client:_updatePresence()
	for _, shard in pairs(self._shards) do
		shard:_updatePresence()
	end
end

--[=[
@m setStatus
@t ws
@p status string `online`, `idle`, `dnd` or `invisible`.
@d Sets the bot's status on every shard. It is kept across reconnects.
]=]
function Client:setStatus(status)
	self._status = enums.status(status)
	return self:_updatePresence()
end

--[=[
@m setActivity
@t ws
@op activity string|table
@d Sets the bot's activity on every shard. A string becomes a "Playing" activity, a table takes Discord's activity fields (`name`, `type`, `state`, `url`). Call it without an argument to remove the activity.
]=]
function Client:setActivity(activity)
	if type(activity) == 'string' then
		activity = {name = activity, type = enums.activityType.playing}
	end
	self._activity = activity
	return self:_updatePresence()
end

--[=[
@m setCommands
@t http
@p commands table
@op guildId string Register the commands in this guild only.
@r table
@d Replaces the bot's slash and context menu commands, globally or in one guild. `commands` is a list of Discord application command objects. Returns the registered commands.
]=]
function Client:setCommands(commands, guildId)
	local api = self._api
	local id, err = self:_appId()
	if not id then return nil, err end
	if guildId then
		return api:bulkSetGuildApplicationCommands(id, guildId, commands)
	end
	return api:bulkSetApplicationCommands(id, commands)
end

function Client:_shardFor(guildId)
	return self._shardCount and self._shards[helpers.shardIndex(guildId, self._shardCount)]
end

function Client:_joinVoice(guildId, channelId)
	for _, name in ipairs({'sodium', 'opus', 'dave'}) do
		if not voiceLibs[name] then
			return nil, 'lib' .. name .. ' not found'
		end
	end
	local voice = self._voice[guildId]
	if not voice then
		voice = VoiceConnection(guildId, self)
		self._voice[guildId] = voice
	end
	return voice:_join(channelId)
end

--[=[
@m editProfile
@t http
@p payload table
@r User
@d Changes the bot's user: `username`, `avatar` or `banner` (images as data URIs).
]=]
function Client:editProfile(payload)
	return self:_object(User, nil, self._api:updateMyUser(payload))
end

--[=[
@m getInvite
@t http
@p code string
@op query table Discord's query parameters, like `with_counts = true`.
@r Invite
@d Requests an invite by its code.
]=]
function Client:getInvite(code, query)
	return self:_object(Invite, nil, self._api:inviteResolve(code, query))
end

--[=[
@m getWebhook
@t http
@p id string
@op token string
@r Webhook
@d Requests a webhook. With its token, the bot does not need the Manage Webhooks permission.
]=]
function Client:getWebhook(id, token)
	if token then
		return self:_object(Webhook, nil, self._api:getWebhookByToken(id, token))
	end
	return self:_object(Webhook, nil, self._api:getWebhook(id))
end

--[=[
@m getSticker
@t http
@p id string
@r Sticker
@d Requests a sticker, including the standard stickers of Discord's packs.
]=]
function Client:getSticker(id)
	return self:_object(Sticker, nil, self._api:getSticker(id))
end

--[=[
@m getEntitlements
@t http
@op query table Discord's filters, like `user_id` or `guild_id`.
@r Iterable<Entitlement>
@d Requests the entitlements of the bot's application.
]=]
function Client:getEntitlements(query)
	local id, err = self:_appId()
	if not id then
		return nil, err
	end
	return self:_list(Entitlement, nil, self._api:getEntitlements(id, query))
end

--[=[
@m getApplicationEmojis
@t http
@r Iterable<Emoji>
@d Requests the emojis owned by the bot's application.
]=]
function Client:getApplicationEmojis()
	local id, err = self:_appId()
	if not id then
		return nil, err
	end
	local data
	data, err = self._api:listApplicationEmojis(id)
	return self:_list(Emoji, nil, data and data.items, err)
end

--[=[
@m createApplicationEmoji
@t http
@p payload table
@r Emoji
@d Uploads an emoji to the bot's application. `payload` takes `name` and `image` (a data URI).
]=]
function Client:createApplicationEmoji(payload)
	local id, err = self:_appId()
	if not id then
		return nil, err
	end
	return self:_object(Emoji, nil, self._api:createApplicationEmoji(id, payload))
end

function Client:_requestMembers(guildId, options)
	options = options or {}
	local shard = self:_shardFor(guildId)
	if not shard then
		return nil, 'Client is not connected'
	end
	self._nonce = self._nonce + 1
	local nonce = tostring(self._nonce)
	self._memberRequests[nonce] = {thread = coroutine.running(), members = {}}
	local sent = shard:_command(REQUEST_GUILD_MEMBERS, {
		guild_id = guildId,
		query = not options.userIds and (options.query or '') or nil,
		limit = options.limit or 0,
		presences = options.presences,
		user_ids = options.userIds,
		nonce = nonce,
	})
	if not sent then
		self._memberRequests[nonce] = nil
		return nil, 'Shard is not ready'
	end
	self:_extendRequest(nonce)
	return coroutine.yield()
end

function Client:_extendRequest(nonce)
	local request = self._memberRequests[nonce]
	if request.timer then
		helpers.clearTimer(request.timer)
	end
	request.timer = helpers.setTimeout(MEMBER_REQUEST_TIMEOUT, function()
		return self:_finishRequest(nonce, nil, 'Member request timed out')
	end)
end

function Client:_finishRequest(nonce, ...)
	local request = self._memberRequests[nonce]
	if not request then return end
	self._memberRequests[nonce] = nil
	helpers.clearTimer(request.timer)
	return helpers.assertResume(request.thread, ...)
end

--[=[
@m requestSoundboardSounds
@t ws
@p guildIds string[]
@d Asks Discord for the soundboard sounds of these guilds. They arrive in `soundboardSounds` events.
]=]
function Client:requestSoundboardSounds(guildIds)
	local sent = {}
	for _, id in ipairs(guildIds) do
		local shard = self:_shardFor(id)
		if shard then
			sent[shard] = sent[shard] or {}
			table.insert(sent[shard], id)
		end
	end
	for shard, ids in pairs(sent) do
		shard:_command(REQUEST_SOUNDBOARD_SOUNDS, {guild_ids = ids})
	end
end

--[=[
@m getVoiceConnection
@t mem
@p guildId string
@r VoiceConnection?
@d Returns the voice connection in a guild, if there is one.
]=]
function Client:getVoiceConnection(guildId)
	return self._voice[guildId]
end

--[=[
@m log
@p level string|integer A name or value of `enums.logLevel`.
@p message string
@op ... any
@d Writes a message to the client's logger if `level` is at or below the `logLevel` option. Extra arguments are formatted into `message` with `string.format`.
]=]
function Client:log(...)
	return self._logger:log(...)
end

return Client