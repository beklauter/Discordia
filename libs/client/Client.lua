local class = require('../class')
local enums = require('../enums')
local typing = require('../typing')
local package = require('../../package')

local constants = require('../constants')
local helpers = require('../helpers')

local API = require('./API')
local Shard = require('./Shard')
local Logger = require('../utils/Logger')
local Emitter = require('../utils/Emitter')

local checkOptions = typing.checkOptions
local checkStringStrict = typing.checkStringStrict
local checkInteger = typing.checkInteger
local now, sleepUntil = helpers.now, helpers.sleepUntil

local IDENTIFY_DELAY = constants.IDENTIFY_DELAY
local PRIVILEGED = {guildMembers = true, guildPresences = true, messageContent = true}

local defaultIntents = 0
for k, v in pairs(enums.gatewayIntent) do
	if not PRIVILEGED[k] then
		defaultIntents = defaultIntents + v
	end
end

local Client = class('Client', Emitter)

local defaultOptions = {
	tokenPrefix = {'Bot ', checkStringStrict},
	logLevel = {enums.logLevel.info, enums.logLevel},
	gatewayIntents = {defaultIntents, checkInteger},
	shardCount = {nil, checkInteger},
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

function Client:log(...)
	return self._logger:log(...)
end

return Client