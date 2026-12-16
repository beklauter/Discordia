local Channel = require('../containers/Channel')
local Guild = require('../containers/Guild')
local Interaction = require('../containers/Interaction')
local Member = require('../containers/Member')
local Message = require('../containers/Message')
local Reaction = require('../containers/Reaction')
local Role = require('../containers/Role')
local helpers = require('../helpers')

local GUILD_TIMEOUT = 15000

local function cache(store, group, obj)
	local objects = store[group]
	if not objects then
		objects = {}
		store[group] = objects
	end
	objects[obj.id] = obj
	return obj
end

local function uncache(store, group, id)
	local objects = store[group]
	if not objects then return end
	local obj = objects[id]
	objects[id] = nil
	return obj
end

local function merge(old, data)
	if old then
		for k, v in pairs(old._data) do
			if data[k] == nil then
				data[k] = v
			end
		end
	end
	return data
end

local function newChannel(client, data)
	local group = data.guild_id or '@me'
	client._channelGroups[data.id] = group
	return cache(client._channels, group, Channel(data, client))
end

local function deleteChannel(client, data)
	local group = client._channelGroups[data.id]
	client._channelGroups[data.id] = nil
	return group and uncache(client._channels, group, data.id) or Channel(data, client)
end

local function newRole(client, data)
	return cache(client._roles, data.guild_id, Role(data, client))
end

local function newMember(client, data)
	return cache(client._members, data.guild_id, Member(data, client))
end

local function newGuild(client, data)
	local id = data.id
	for _, key in ipairs({'channels', 'threads'}) do
		for _, v in ipairs(data[key] or {}) do
			v.guild_id = id
			newChannel(client, v)
		end
		data[key] = nil
	end
	for _, v in ipairs(data.roles or {}) do
		v.guild_id = id
		newRole(client, v)
	end
	for _, v in ipairs(data.members or {}) do
		v.guild_id = id
		newMember(client, v)
	end
	data.roles, data.members, data.presences, data.voice_states = nil, nil, nil, nil
	local guild = Guild(merge(client._guilds[id], data), client)
	client._guilds[id] = guild
	return guild
end

local function deleteGuild(client, data)
	local id = data.id
	local guild = client._guilds[id] or Guild(data, client)
	for channelId in pairs(client._channels[id] or {}) do
		client._channelGroups[channelId] = nil
	end
	client._guilds[id], client._channels[id], client._roles[id], client._members[id] = nil, nil, nil, nil
	return guild
end

local function countMember(client, guildId, delta)
	local guild = client._guilds[guildId]
	local count = guild and guild.memberCount
	if count then
		newGuild(client, {id = guildId, member_count = count + delta})
	end
end

local function cacheMessage(client, message)
	local size = client._messageCacheSize
	if size < 1 then return message end
	local messages = client._messages
	if not messages[message.id] then
		local i = client._messageIndex % size + 1
		local old = client._messageIds[i]
		if old then
			messages[old] = nil
		end
		client._messageIds[i], client._messageIndex = message.id, i
	end
	messages[message.id] = message
	return message
end

local function deleteMessage(client, data)
	local message = client._messages[data.id]
	client._messages[data.id] = nil
	return client:emit('messageDelete', message or Message(data, client))
end

local function checkReady(client, shard)
	if next(shard._pending) then return end
	shard._loaded = true
	if client._ready then return end
	for _, other in pairs(client._shards) do
		if not other._loaded then return end
	end
	client._ready = true
	return client:emit('ready')
end

local events = {}

function events.READY(d, client, shard)
	client._user = client:_newUser(d.user)
	client._applicationId = d.application and d.application.id or client._applicationId
	local pending = {}
	for _, guild in ipairs(d.guilds) do
		pending[guild.id] = true
	end
	shard._pending = pending
	helpers.setTimeout(GUILD_TIMEOUT, function()
		if shard._pending ~= pending or not next(pending) then return end
		for id in pairs(pending) do
			pending[id] = nil
		end
		return checkReady(client, shard)
	end):unref()
	return checkReady(client, shard)
end

function events.USER_UPDATE(d, client)
	client._user = client:_newUser(d)
	return client:emit('userUpdate', client._user)
end

function events.GUILD_CREATE(d, client, shard)
	local guild = newGuild(client, d)
	local pending = shard._pending
	if pending and pending[d.id] then
		pending[d.id] = nil
		client:emit('guildAvailable', guild)
		return checkReady(client, shard)
	end
	return client:emit('guildCreate', guild)
end

function events.GUILD_UPDATE(d, client)
	return client:emit('guildUpdate', newGuild(client, d))
end

function events.GUILD_DELETE(d, client)
	if d.unavailable then
		return client:emit('guildUnavailable', client._guilds[d.id] or Guild(d, client))
	end
	return client:emit('guildDelete', deleteGuild(client, d))
end

function events.CHANNEL_CREATE(d, client)
	return client:emit('channelCreate', newChannel(client, d))
end

function events.CHANNEL_UPDATE(d, client)
	return client:emit('channelUpdate', newChannel(client, d))
end

function events.CHANNEL_DELETE(d, client)
	return client:emit('channelDelete', deleteChannel(client, d))
end

function events.THREAD_CREATE(d, client)
	return client:emit('threadCreate', newChannel(client, d))
end

function events.THREAD_UPDATE(d, client)
	return client:emit('threadUpdate', newChannel(client, d))
end

function events.THREAD_DELETE(d, client)
	return client:emit('threadDelete', deleteChannel(client, d))
end

function events.GUILD_ROLE_CREATE(d, client)
	d.role.guild_id = d.guild_id
	return client:emit('roleCreate', newRole(client, d.role))
end

function events.GUILD_ROLE_UPDATE(d, client)
	d.role.guild_id = d.guild_id
	return client:emit('roleUpdate', newRole(client, d.role))
end

function events.GUILD_ROLE_DELETE(d, client)
	local role = uncache(client._roles, d.guild_id, d.role_id) or Role({id = d.role_id, guild_id = d.guild_id}, client)
	return client:emit('roleDelete', role)
end

function events.GUILD_MEMBER_ADD(d, client)
	countMember(client, d.guild_id, 1)
	return client:emit('memberJoin', newMember(client, d))
end

function events.GUILD_MEMBER_UPDATE(d, client)
	local members = client._members[d.guild_id]
	return client:emit('memberUpdate', newMember(client, merge(members and members[d.user.id], d)))
end

function events.GUILD_MEMBER_REMOVE(d, client)
	countMember(client, d.guild_id, -1)
	local member = uncache(client._members, d.guild_id, d.user.id) or Member(d, client)
	return client:emit('memberLeave', member)
end

function events.GUILD_EMOJIS_UPDATE(d, client)
	if not client._guilds[d.guild_id] then return end
	return client:emit('emojisUpdate', newGuild(client, {id = d.guild_id, emojis = d.emojis}))
end

function events.GUILD_STICKERS_UPDATE(d, client)
	if not client._guilds[d.guild_id] then return end
	return client:emit('stickersUpdate', newGuild(client, {id = d.guild_id, stickers = d.stickers}))
end

function events.MESSAGE_CREATE(d, client)
	return client:emit('messageCreate', cacheMessage(client, Message(d, client)))
end

function events.MESSAGE_UPDATE(d, client)
	local old = client._messages[d.id]
	local message = Message(merge(old, d), client)
	if old then
		cacheMessage(client, message)
	end
	return client:emit('messageUpdate', message)
end

function events.MESSAGE_DELETE(d, client)
	return deleteMessage(client, d)
end

function events.MESSAGE_DELETE_BULK(d, client)
	for _, id in ipairs(d.ids) do
		deleteMessage(client, {id = id, channel_id = d.channel_id, guild_id = d.guild_id})
	end
end

function events.MESSAGE_REACTION_ADD(d, client)
	return client:emit('reactionAdd', Reaction(d, client))
end

function events.MESSAGE_REACTION_REMOVE(d, client)
	return client:emit('reactionRemove', Reaction(d, client))
end

function events.MESSAGE_REACTION_REMOVE_ALL(d, client)
	return client:emit('reactionRemoveAll', Reaction(d, client))
end

function events.MESSAGE_REACTION_REMOVE_EMOJI(d, client)
	return client:emit('reactionRemoveEmoji', Reaction(d, client))
end

function events.VOICE_STATE_UPDATE(d, client)
	local voice = client._voice[d.guild_id]
	if voice and client._user and d.user_id == client._user.id then
		return voice:_stateUpdate(d)
	end
end

function events.VOICE_SERVER_UPDATE(d, client)
	local voice = client._voice[d.guild_id]
	if voice then
		return voice:_serverUpdate(d)
	end
end

function events.INTERACTION_CREATE(d, client)
	return client:emit('interactionCreate', Interaction(d, client))
end

return events
