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
local Guild = require('../containers/Guild')
local Member = require('../containers/Member')
local Message = require('../containers/Message')
local User = require('../containers/User')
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
end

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

local function fetch(client, constructor, data, err)
	if data then
		return constructor(data, client)
	end
	return nil, err
end

function get:user()
	return self._user
end

function Client:getGuild(id)
	local guild = self._guilds[id]
	if guild then return guild end
	return fetch(self, Guild, self._api:getGuild(id))
end

function Client:getGuilds()
	local arr = {}
	for _, guild in pairs(self._guilds) do
		table.insert(arr, guild)
	end
	return Iterable(arr, 'id')
end

function Client:getChannel(id)
	local group = self._channelGroups[id]
	if group then return self._channels[group][id] end
	return fetch(self, Channel, self._api:getChannel(id))
end

function Client:getUser(id)
	local user = self._users[id]
	if user then return user end
	return fetch(self, User, self._api:getUser(id))
end

function Client:getMessage(channelId, id)
	local message = self._messages[id]
	if message and message.channelId == channelId then return message end
	return self:_message(self._api:getMessage(channelId, id))
end

function Client:getMember(guildId, userId)
	local members = self._members[guildId]
	local member = members and members[userId]
	if member then return member end
	local data, err = self._api:getGuildMember(guildId, userId)
	if not data then return nil, err end
	data.guild_id = guildId
	return Member(data, self)
end

function Client:_presence()
	return {since = json.null, activities = {self._activity}, status = self._status or 'online', afk = false}
end

function Client:_updatePresence()
	for _, shard in pairs(self._shards) do
		shard:_updatePresence()
	end
end

function Client:setStatus(status)
	self._status = enums.status(status)
	return self:_updatePresence()
end

function Client:setActivity(activity)
	if type(activity) == 'string' then
		activity = {name = activity, type = enums.activityType.playing}
	end
	self._activity = activity
	return self:_updatePresence()
end

function Client:setCommands(commands, guildId)
	local api = self._api
	local id = self._applicationId
	if not id then
		local application, err = api:getMyApplication()
		if not application then return nil, err end
		id = application.id
		self._applicationId = id
	end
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

function Client:getVoiceConnection(guildId)
	return self._voice[guildId]
end

function Client:log(...)
	return self._logger:log(...)
end

return Client