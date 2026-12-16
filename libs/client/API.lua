local json = require('json')
local http = require('coro-http')
local class = require('../class')
local constants = require('../constants')
local helpers = require('../helpers')
local Mutex = require('../utils/Mutex')

local f = string.format
local insert, concat = table.insert, table.concat
local max, ceil, random = math.max, math.ceil, math.random
local now, sleepUntil = helpers.now, helpers.sleepUntil

local API_BASE_URL = constants.API_BASE_URL
local JSON_CONTENT_TYPE = constants.JSON_CONTENT_TYPE
local USER_AGENT = constants.USER_AGENT
local MULTIPART_CONTENT_TYPE = 'multipart/form-data; boundary='
local MAX_RETRIES = 5

local MAJOR = {channels = true, guilds = true, webhooks = true, interactions = true}
local JSON_BODY = {POST = true, PUT = true, PATCH = true}

local function encodeChar(char)
	return string.format('%%%02X', string.byte(char))
end

local function encodeString(obj)
	return (string.gsub(tostring(obj), '[^%w%.%-_~]', encodeChar))
end

local function encodeQuery(query)
	local buf = {}
	for k, v in pairs(query) do
		k = encodeString(k) .. '='
		if type(v) == 'table' then
			for _, w in ipairs(v) do
				table.insert(buf, k .. encodeString(w))
			end
		else
			table.insert(buf, k .. encodeString(v))
		end
	end
	return table.concat(buf, '&')
end

local function newBoundary(parts)
	local boundary = f('discordia-%08x%08x', random(0, 0x7FFFFFFF), random(0, 0x7FFFFFFF))
	for _, part in ipairs(parts) do
		if part.content:find(boundary, 1, true) then
			return newBoundary(parts)
		end
	end
	return boundary
end

local function encodeMultipart(parts)
	local boundary = newBoundary(parts)
	local buf = {}
	for _, part in ipairs(parts) do
		insert(buf, '--' .. boundary)
		if part.filename then
			insert(buf, f('Content-Disposition: form-data; name=%q; filename=%q', part.name, part.filename))
			insert(buf, 'Content-Type: application/octet-stream\r\n')
		else
			insert(buf, f('Content-Disposition: form-data; name=%q', part.name))
			insert(buf, part.type and f('Content-Type: %s\r\n', part.type) or '')
		end
		insert(buf, part.content)
	end
	insert(buf, '--' .. boundary .. '--')
	return concat(buf, '\r\n'), MULTIPART_CONTENT_TYPE .. boundary
end

local function encodeBody(options)
	local body, files = options.body, options.files
	if options.form then
		local parts = {}
		for k, v in pairs(body or {}) do
			if type(v) == 'table' then
				insert(parts, {name = k, filename = v[1], content = v[2]})
			else
				insert(parts, {name = k, content = tostring(v)})
			end
		end
		return encodeMultipart(parts)
	elseif files and #files > 0 then
		local parts = {{name = 'payload_json', type = JSON_CONTENT_TYPE, content = body and json.encode(body) or '{}'}}
		for i, file in ipairs(files) do
			insert(parts, {name = f('files[%i]', i - 1), filename = file[1], content = file[2]})
		end
		return encodeMultipart(parts)
	elseif body ~= nil then
		if next(body) == nil and not options.array then
			return '{}', JSON_CONTENT_TYPE
		end
		return json.encode(body), JSON_CONTENT_TYPE
	elseif JSON_BODY[options.method] then
		return '{}', JSON_CONTENT_TYPE
	end
end

local function parseErrors(ret, errors, key)
	for k, v in pairs(errors) do
		if k == '_errors' then
			for _, err in ipairs(v) do
				insert(ret, f('%s in %s : %s', err.code, key or 'payload', err.message))
			end
		elseif type(v) == 'table' then
			parseErrors(ret, v, key and f(tonumber(k) and '%s[%s]' or '%s.%s', key, k) or k)
		end
	end
	return ret
end

local function errorMessage(data, msg)
	if type(data) ~= 'table' or not data.message then
		return msg
	end
	local ret = {f('HTTP Error %s : %s', data.code, data.message)}
	if type(data.errors) == 'table' then
		parseErrors(ret, data.errors)
	end
	return concat(ret, '\n\t')
end

local function limit(bucket, remaining, reset)
	bucket.remaining, bucket.reset = remaining, reset
	if remaining == 0 then
		helpers.setTimeout(max(0, ceil(reset - now())), function() return bucket end)
	end
end

local API = class('API')

function API:__init(client)
	self._client = client
	self._buckets = setmetatable({}, {__mode = 'v'})
	self._hashes = {}
	self._global = 0
end

function API:log(level, res, method, url)
	return self._client:log(level, '%s - %s : %s %s', res.code, res.reason, method, url)
end

function API:setToken(token)
	local prefix = self._client._tokenPrefix
	if token:find(prefix) == 1 then
		self._token = token
	else
		self._token = prefix .. token
	end
end

function API:_bucket(route, major)
	local key = (self._hashes[route] or route) .. ':' .. major
	local bucket = self._buckets[key]
	if not bucket then
		bucket = {mutex = Mutex(), remaining = 1, reset = 0}
		self._buckets[key] = bucket
	end
	return bucket
end

function API:request(options)

	local method = options.method
	local params = options.params or {}

	local i = 0
	local path = options.route:gsub('{([%w_]+)}', function(name)
		i = i + 1
		if params[i] == nil then
			return error(f('missing path parameter: %s', name), 3)
		end
		return encodeString(params[i])
	end)

	local url = API_BASE_URL .. path
	if options.query and next(options.query) then
		url = url .. '?' .. encodeQuery(options.query)
	end

	local headers = {{'User-Agent', USER_AGENT}}

	if self._token then
		insert(headers, {'Authorization', self._token})
	end

	if options.reason then
		insert(headers, {'X-Audit-Log-Reason', encodeString(options.reason)})
	end

	local body, contentType = encodeBody(options)
	if body then
		insert(headers, {'Content-Type', contentType})
		insert(headers, {'Content-Length', #body})
	end

	local route = method .. ' ' .. options.route
	local major = MAJOR[options.route:match('^/(%a+)/{')] and tostring(params[1]) or ''
	local bucket = self:_bucket(route, major)

	bucket.mutex:lock()
	local data, err = self:_commit(method, url, headers, body, route, major, bucket)
	bucket.mutex:unlock()

	return data, err

end

function API:_commit(method, url, headers, body, route, major, bucket)

	for retries = 0, MAX_RETRIES do

		sleepUntil(max(self._global, bucket.remaining == 0 and bucket.reset or 0))

		local success, res, msg = pcall(http.request, method, url, headers, body)

		if not success then
			self._client:log('error', 'HTTP client error: %s', res)
			return nil, res
		end

		local head = {}
		for _, v in ipairs(res --[[@as table]]) do
			head[string.lower(v[1])] = v[2]
		end

		local hash = head['x-ratelimit-bucket']
		if hash then
			self._hashes[route] = hash
			local key = hash .. ':' .. major
			self._buckets[key] = self._buckets[key] or bucket
		end

		local remaining = tonumber(head['x-ratelimit-remaining'])
		local resetAfter = tonumber(head['x-ratelimit-reset-after'])
		if remaining and resetAfter then
			limit(bucket, remaining, now() + resetAfter * 1000)
		end

		local contentType = head['content-type']
		local data = contentType and contentType:find(JSON_CONTENT_TYPE, 1, true) and json.decode(msg, 1, json.null, nil, nil) or {data = msg}

		if res.code < 300 then
			self:log('debug', res, method, url)
			return data
		elseif res.code == 429 and retries < MAX_RETRIES then
			local delay = 1000 * (tonumber(data.retry_after) or tonumber(head['retry-after']) or 1)
			self._client:log('warning', '%s - %s : retrying after %i ms : %s %s', res.code, res.reason, delay, method, url)
			if data.global or head['x-ratelimit-global'] then
				self._global = now() + delay
			else
				limit(bucket, 0, now() + delay)
			end
		elseif res.code >= 500 and retries < MAX_RETRIES then
			local delay = 1000 * 2 ^ retries
			self._client:log('warning', '%s - %s : retrying after %i ms : %s %s', res.code, res.reason, delay, method, url)
			limit(bucket, 0, now() + delay)
		else
			self:log('error', res, method, url)
			return nil, errorMessage(data, msg)
		end

	end

end

---- begin generated code ----

function API:getMyApplication() return self:request {
	method = "GET",
	route = "/applications/@me",
} end

function API:updateMyApplication(body, reason) return self:request {
	method = "PATCH",
	route = "/applications/@me",
	body = body,
	reason = reason,
} end

function API:getApplication(application_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}",
	params = {application_id},
} end

function API:updateApplication(application_id, body, reason) return self:request {
	method = "PATCH",
	route = "/applications/{application_id}",
	params = {application_id},
	body = body,
	reason = reason,
} end

function API:applicationsGetActivityInstance(application_id, instance_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}/activity-instances/{instance_id}",
	params = {application_id, instance_id},
} end

function API:uploadApplicationAttachment(application_id, body, reason) return self:request {
	method = "POST",
	route = "/applications/{application_id}/attachment",
	params = {application_id},
	body = body,
	form = true,
	reason = reason,
} end

function API:listApplicationCommands(application_id, query) return self:request {
	method = "GET",
	route = "/applications/{application_id}/commands",
	params = {application_id},
	query = query,
} end

function API:createApplicationCommand(application_id, body, reason) return self:request {
	method = "POST",
	route = "/applications/{application_id}/commands",
	params = {application_id},
	body = body,
	reason = reason,
} end

function API:bulkSetApplicationCommands(application_id, body, reason) return self:request {
	method = "PUT",
	route = "/applications/{application_id}/commands",
	params = {application_id},
	body = body,
	array = true,
	reason = reason,
} end

function API:getApplicationCommand(application_id, command_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}/commands/{command_id}",
	params = {application_id, command_id},
} end

function API:updateApplicationCommand(application_id, command_id, body, reason) return self:request {
	method = "PATCH",
	route = "/applications/{application_id}/commands/{command_id}",
	params = {application_id, command_id},
	body = body,
	reason = reason,
} end

function API:deleteApplicationCommand(application_id, command_id, reason) return self:request {
	method = "DELETE",
	route = "/applications/{application_id}/commands/{command_id}",
	params = {application_id, command_id},
	reason = reason,
} end

function API:listApplicationEmojis(application_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}/emojis",
	params = {application_id},
} end

function API:createApplicationEmoji(application_id, body, reason) return self:request {
	method = "POST",
	route = "/applications/{application_id}/emojis",
	params = {application_id},
	body = body,
	reason = reason,
} end

function API:getApplicationEmoji(application_id, emoji_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}/emojis/{emoji_id}",
	params = {application_id, emoji_id},
} end

function API:updateApplicationEmoji(application_id, emoji_id, body, reason) return self:request {
	method = "PATCH",
	route = "/applications/{application_id}/emojis/{emoji_id}",
	params = {application_id, emoji_id},
	body = body,
	reason = reason,
} end

function API:deleteApplicationEmoji(application_id, emoji_id, reason) return self:request {
	method = "DELETE",
	route = "/applications/{application_id}/emojis/{emoji_id}",
	params = {application_id, emoji_id},
	reason = reason,
} end

function API:getEntitlements(application_id, query) return self:request {
	method = "GET",
	route = "/applications/{application_id}/entitlements",
	params = {application_id},
	query = query,
} end

function API:createEntitlement(application_id, body, reason) return self:request {
	method = "POST",
	route = "/applications/{application_id}/entitlements",
	params = {application_id},
	body = body,
	reason = reason,
} end

function API:getEntitlement(application_id, entitlement_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}/entitlements/{entitlement_id}",
	params = {application_id, entitlement_id},
} end

function API:deleteEntitlement(application_id, entitlement_id, reason) return self:request {
	method = "DELETE",
	route = "/applications/{application_id}/entitlements/{entitlement_id}",
	params = {application_id, entitlement_id},
	reason = reason,
} end

function API:consumeEntitlement(application_id, entitlement_id, reason) return self:request {
	method = "POST",
	route = "/applications/{application_id}/entitlements/{entitlement_id}/consume",
	params = {application_id, entitlement_id},
	reason = reason,
} end

function API:listGuildApplicationCommands(application_id, guild_id, query) return self:request {
	method = "GET",
	route = "/applications/{application_id}/guilds/{guild_id}/commands",
	params = {application_id, guild_id},
	query = query,
} end

function API:createGuildApplicationCommand(application_id, guild_id, body, reason) return self:request {
	method = "POST",
	route = "/applications/{application_id}/guilds/{guild_id}/commands",
	params = {application_id, guild_id},
	body = body,
	reason = reason,
} end

function API:bulkSetGuildApplicationCommands(application_id, guild_id, body, reason) return self:request {
	method = "PUT",
	route = "/applications/{application_id}/guilds/{guild_id}/commands",
	params = {application_id, guild_id},
	body = body,
	array = true,
	reason = reason,
} end

function API:listGuildApplicationCommandPermissions(application_id, guild_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}/guilds/{guild_id}/commands/permissions",
	params = {application_id, guild_id},
} end

function API:getGuildApplicationCommand(application_id, guild_id, command_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}/guilds/{guild_id}/commands/{command_id}",
	params = {application_id, guild_id, command_id},
} end

function API:updateGuildApplicationCommand(application_id, guild_id, command_id, body, reason) return self:request {
	method = "PATCH",
	route = "/applications/{application_id}/guilds/{guild_id}/commands/{command_id}",
	params = {application_id, guild_id, command_id},
	body = body,
	reason = reason,
} end

function API:deleteGuildApplicationCommand(application_id, guild_id, command_id, reason) return self:request {
	method = "DELETE",
	route = "/applications/{application_id}/guilds/{guild_id}/commands/{command_id}",
	params = {application_id, guild_id, command_id},
	reason = reason,
} end

function API:getGuildApplicationCommandPermissions(application_id, guild_id, command_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}/guilds/{guild_id}/commands/{command_id}/permissions",
	params = {application_id, guild_id, command_id},
} end

function API:setGuildApplicationCommandPermissions(application_id, guild_id, command_id, body, reason) return self:request {
	method = "PUT",
	route = "/applications/{application_id}/guilds/{guild_id}/commands/{command_id}/permissions",
	params = {application_id, guild_id, command_id},
	body = body,
	reason = reason,
} end

function API:getApplicationRoleConnectionsMetadata(application_id) return self:request {
	method = "GET",
	route = "/applications/{application_id}/role-connections/metadata",
	params = {application_id},
} end

function API:updateApplicationRoleConnectionsMetadata(application_id, body, reason) return self:request {
	method = "PUT",
	route = "/applications/{application_id}/role-connections/metadata",
	params = {application_id},
	body = body,
	array = true,
	reason = reason,
} end

function API:getChannel(channel_id) return self:request {
	method = "GET",
	route = "/channels/{channel_id}",
	params = {channel_id},
} end

function API:updateChannel(channel_id, body, reason) return self:request {
	method = "PATCH",
	route = "/channels/{channel_id}",
	params = {channel_id},
	body = body,
	reason = reason,
} end

function API:deleteChannel(channel_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}",
	params = {channel_id},
	reason = reason,
} end

function API:followChannel(channel_id, body, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/followers",
	params = {channel_id},
	body = body,
	reason = reason,
} end

function API:listChannelInvites(channel_id) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/invites",
	params = {channel_id},
} end

function API:createChannelInvite(channel_id, body, files, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/invites",
	params = {channel_id},
	body = body,
	files = files,
	reason = reason,
} end

function API:listMessages(channel_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/messages",
	params = {channel_id},
	query = query,
} end

function API:createMessage(channel_id, body, files, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/messages",
	params = {channel_id},
	body = body,
	files = files,
	reason = reason,
} end

function API:bulkDeleteMessages(channel_id, body, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/messages/bulk-delete",
	params = {channel_id},
	body = body,
	reason = reason,
} end

function API:listPins(channel_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/messages/pins",
	params = {channel_id},
	query = query,
} end

function API:createPin(channel_id, message_id, reason) return self:request {
	method = "PUT",
	route = "/channels/{channel_id}/messages/pins/{message_id}",
	params = {channel_id, message_id},
	reason = reason,
} end

function API:deletePin(channel_id, message_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/messages/pins/{message_id}",
	params = {channel_id, message_id},
	reason = reason,
} end

function API:getMessage(channel_id, message_id) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/messages/{message_id}",
	params = {channel_id, message_id},
} end

function API:updateMessage(channel_id, message_id, body, files, reason) return self:request {
	method = "PATCH",
	route = "/channels/{channel_id}/messages/{message_id}",
	params = {channel_id, message_id},
	body = body,
	files = files,
	reason = reason,
} end

function API:deleteMessage(channel_id, message_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/messages/{message_id}",
	params = {channel_id, message_id},
	reason = reason,
} end

function API:crosspostMessage(channel_id, message_id, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/messages/{message_id}/crosspost",
	params = {channel_id, message_id},
	reason = reason,
} end

function API:deleteAllMessageReactions(channel_id, message_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/messages/{message_id}/reactions",
	params = {channel_id, message_id},
	reason = reason,
} end

function API:listMessageReactionsByEmoji(channel_id, message_id, emoji_name, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}",
	params = {channel_id, message_id, emoji_name},
	query = query,
} end

function API:deleteAllMessageReactionsByEmoji(channel_id, message_id, emoji_name, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}",
	params = {channel_id, message_id, emoji_name},
	reason = reason,
} end

function API:addMyMessageReaction(channel_id, message_id, emoji_name, reason) return self:request {
	method = "PUT",
	route = "/channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}/@me",
	params = {channel_id, message_id, emoji_name},
	reason = reason,
} end

function API:deleteMyMessageReaction(channel_id, message_id, emoji_name, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}/@me",
	params = {channel_id, message_id, emoji_name},
	reason = reason,
} end

function API:deleteUserMessageReaction(channel_id, message_id, emoji_name, user_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/messages/{message_id}/reactions/{emoji_name}/{user_id}",
	params = {channel_id, message_id, emoji_name, user_id},
	reason = reason,
} end

function API:createThreadFromMessage(channel_id, message_id, body, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/messages/{message_id}/threads",
	params = {channel_id, message_id},
	body = body,
	reason = reason,
} end

function API:getChannelMemberPermissions(channel_id, user_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/permissions/member/{user_id}",
	params = {channel_id, user_id},
	query = query,
} end

function API:getChannelRolePermissions(channel_id, role_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/permissions/role/{role_id}",
	params = {channel_id, role_id},
	query = query,
} end

function API:setChannelPermissionOverwrite(channel_id, overwrite_id, body, reason) return self:request {
	method = "PUT",
	route = "/channels/{channel_id}/permissions/{overwrite_id}",
	params = {channel_id, overwrite_id},
	body = body,
	reason = reason,
} end

function API:deleteChannelPermissionOverwrite(channel_id, overwrite_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/permissions/{overwrite_id}",
	params = {channel_id, overwrite_id},
	reason = reason,
} end

function API:deprecatedListPins(channel_id) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/pins",
	params = {channel_id},
} end

function API:deprecatedCreatePin(channel_id, message_id, reason) return self:request {
	method = "PUT",
	route = "/channels/{channel_id}/pins/{message_id}",
	params = {channel_id, message_id},
	reason = reason,
} end

function API:deprecatedDeletePin(channel_id, message_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/pins/{message_id}",
	params = {channel_id, message_id},
	reason = reason,
} end

function API:getAnswerVoters(channel_id, message_id, answer_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/polls/{message_id}/answers/{answer_id}",
	params = {channel_id, message_id, answer_id},
	query = query,
} end

function API:pollExpire(channel_id, message_id, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/polls/{message_id}/expire",
	params = {channel_id, message_id},
	reason = reason,
} end

function API:addGroupDmUser(channel_id, user_id, body, reason) return self:request {
	method = "PUT",
	route = "/channels/{channel_id}/recipients/{user_id}",
	params = {channel_id, user_id},
	body = body,
	reason = reason,
} end

function API:deleteGroupDmUser(channel_id, user_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/recipients/{user_id}",
	params = {channel_id, user_id},
	reason = reason,
} end

function API:sendSoundboardSound(channel_id, body, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/send-soundboard-sound",
	params = {channel_id},
	body = body,
	reason = reason,
} end

function API:listThreadMembers(channel_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/thread-members",
	params = {channel_id},
	query = query,
} end

function API:joinThread(channel_id, reason) return self:request {
	method = "PUT",
	route = "/channels/{channel_id}/thread-members/@me",
	params = {channel_id},
	reason = reason,
} end

function API:leaveThread(channel_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/thread-members/@me",
	params = {channel_id},
	reason = reason,
} end

function API:getThreadMember(channel_id, user_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/thread-members/{user_id}",
	params = {channel_id, user_id},
	query = query,
} end

function API:addThreadMember(channel_id, user_id, reason) return self:request {
	method = "PUT",
	route = "/channels/{channel_id}/thread-members/{user_id}",
	params = {channel_id, user_id},
	reason = reason,
} end

function API:deleteThreadMember(channel_id, user_id, reason) return self:request {
	method = "DELETE",
	route = "/channels/{channel_id}/thread-members/{user_id}",
	params = {channel_id, user_id},
	reason = reason,
} end

function API:createThread(channel_id, body, files, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/threads",
	params = {channel_id},
	body = body,
	files = files,
	reason = reason,
} end

function API:listPrivateArchivedThreads(channel_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/threads/archived/private",
	params = {channel_id},
	query = query,
} end

function API:listPublicArchivedThreads(channel_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/threads/archived/public",
	params = {channel_id},
	query = query,
} end

function API:threadSearch(channel_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/threads/search",
	params = {channel_id},
	query = query,
} end

function API:triggerTypingIndicator(channel_id, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/typing",
	params = {channel_id},
	reason = reason,
} end

function API:listMyPrivateArchivedThreads(channel_id, query) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/users/@me/threads/archived/private",
	params = {channel_id},
	query = query,
} end

function API:updateVoiceChannelStatus(channel_id, body, reason) return self:request {
	method = "PUT",
	route = "/channels/{channel_id}/voice-status",
	params = {channel_id},
	body = body,
	reason = reason,
} end

function API:listChannelWebhooks(channel_id) return self:request {
	method = "GET",
	route = "/channels/{channel_id}/webhooks",
	params = {channel_id},
} end

function API:createWebhook(channel_id, body, reason) return self:request {
	method = "POST",
	route = "/channels/{channel_id}/webhooks",
	params = {channel_id},
	body = body,
	reason = reason,
} end

function API:getGateway() return self:request {
	method = "GET",
	route = "/gateway",
} end

function API:getBotGateway() return self:request {
	method = "GET",
	route = "/gateway/bot",
} end

function API:getGuildTemplate(code) return self:request {
	method = "GET",
	route = "/guilds/templates/{code}",
	params = {code},
} end

function API:getGuild(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}",
	params = {guild_id},
	query = query,
} end

function API:updateGuild(guild_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:listGuildAuditLogEntries(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/audit-logs",
	params = {guild_id},
	query = query,
} end

function API:listAutoModerationRules(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/auto-moderation/rules",
	params = {guild_id},
} end

function API:createAutoModerationRule(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/auto-moderation/rules",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:getAutoModerationRule(guild_id, rule_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/auto-moderation/rules/{rule_id}",
	params = {guild_id, rule_id},
} end

function API:updateAutoModerationRule(guild_id, rule_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/auto-moderation/rules/{rule_id}",
	params = {guild_id, rule_id},
	body = body,
	reason = reason,
} end

function API:deleteAutoModerationRule(guild_id, rule_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/auto-moderation/rules/{rule_id}",
	params = {guild_id, rule_id},
	reason = reason,
} end

function API:listGuildBans(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/bans",
	params = {guild_id},
	query = query,
} end

function API:getGuildBan(guild_id, user_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/bans/{user_id}",
	params = {guild_id, user_id},
} end

function API:banUserFromGuild(guild_id, user_id, body, reason) return self:request {
	method = "PUT",
	route = "/guilds/{guild_id}/bans/{user_id}",
	params = {guild_id, user_id},
	body = body,
	reason = reason,
} end

function API:unbanUserFromGuild(guild_id, user_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/bans/{user_id}",
	params = {guild_id, user_id},
	reason = reason,
} end

function API:bulkBanUsersFromGuild(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/bulk-ban",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:listGuildChannels(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/channels",
	params = {guild_id},
} end

function API:createGuildChannel(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/channels",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:bulkUpdateGuildChannels(guild_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/channels",
	params = {guild_id},
	body = body,
	array = true,
	reason = reason,
} end

function API:listGuildEmojis(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/emojis",
	params = {guild_id},
} end

function API:createGuildEmoji(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/emojis",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:getGuildEmoji(guild_id, emoji_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/emojis/{emoji_id}",
	params = {guild_id, emoji_id},
} end

function API:updateGuildEmoji(guild_id, emoji_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/emojis/{emoji_id}",
	params = {guild_id, emoji_id},
	body = body,
	reason = reason,
} end

function API:deleteGuildEmoji(guild_id, emoji_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/emojis/{emoji_id}",
	params = {guild_id, emoji_id},
	reason = reason,
} end

function API:updateGuildIncidentActions(guild_id, body, reason) return self:request {
	method = "PUT",
	route = "/guilds/{guild_id}/incident-actions",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:listGuildIntegrations(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/integrations",
	params = {guild_id},
} end

function API:deleteGuildIntegration(guild_id, integration_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/integrations/{integration_id}",
	params = {guild_id, integration_id},
	reason = reason,
} end

function API:listGuildInvites(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/invites",
	params = {guild_id},
} end

function API:listGuildMembers(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/members",
	params = {guild_id},
	query = query,
} end

function API:updateMyGuildMember(guild_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/members/@me",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:searchGuildMembers(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/members/search",
	params = {guild_id},
	query = query,
} end

function API:getGuildMember(guild_id, user_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/members/{user_id}",
	params = {guild_id, user_id},
} end

function API:addGuildMember(guild_id, user_id, body, reason) return self:request {
	method = "PUT",
	route = "/guilds/{guild_id}/members/{user_id}",
	params = {guild_id, user_id},
	body = body,
	reason = reason,
} end

function API:updateGuildMember(guild_id, user_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/members/{user_id}",
	params = {guild_id, user_id},
	body = body,
	reason = reason,
} end

function API:deleteGuildMember(guild_id, user_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/members/{user_id}",
	params = {guild_id, user_id},
	reason = reason,
} end

function API:addGuildMemberRole(guild_id, user_id, role_id, reason) return self:request {
	method = "PUT",
	route = "/guilds/{guild_id}/members/{user_id}/roles/{role_id}",
	params = {guild_id, user_id, role_id},
	reason = reason,
} end

function API:deleteGuildMemberRole(guild_id, user_id, role_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/members/{user_id}/roles/{role_id}",
	params = {guild_id, user_id, role_id},
	reason = reason,
} end

function API:guildSearch(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/messages/search",
	params = {guild_id},
	query = query,
} end

function API:getGuildNewMemberWelcome(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/new-member-welcome",
	params = {guild_id},
} end

function API:getGuildsOnboarding(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/onboarding",
	params = {guild_id},
} end

function API:putGuildsOnboarding(guild_id, body, reason) return self:request {
	method = "PUT",
	route = "/guilds/{guild_id}/onboarding",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:getGuildMemberPermissions(guild_id, user_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/permissions/member/{user_id}",
	params = {guild_id, user_id},
} end

function API:getGuildRolePermissions(guild_id, role_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/permissions/role/{role_id}",
	params = {guild_id, role_id},
} end

function API:getGuildPreview(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/preview",
	params = {guild_id},
} end

function API:previewPruneGuild(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/prune",
	params = {guild_id},
	query = query,
} end

function API:pruneGuild(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/prune",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:listGuildVoiceRegions(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/regions",
	params = {guild_id},
} end

function API:getGuildJoinRequests(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/requests",
	params = {guild_id},
	query = query,
} end

function API:actionGuildJoinRequest(guild_id, request_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/requests/{request_id}",
	params = {guild_id, request_id},
	body = body,
	reason = reason,
} end

function API:listGuildRoles(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/roles",
	params = {guild_id},
} end

function API:createGuildRole(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/roles",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:bulkUpdateGuildRoles(guild_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/roles",
	params = {guild_id},
	body = body,
	array = true,
	reason = reason,
} end

function API:guildRoleMemberCounts(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/roles/member-counts",
	params = {guild_id},
} end

function API:getGuildRole(guild_id, role_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/roles/{role_id}",
	params = {guild_id, role_id},
} end

function API:updateGuildRole(guild_id, role_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/roles/{role_id}",
	params = {guild_id, role_id},
	body = body,
	reason = reason,
} end

function API:deleteGuildRole(guild_id, role_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/roles/{role_id}",
	params = {guild_id, role_id},
	reason = reason,
} end

function API:listGuildScheduledEvents(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/scheduled-events",
	params = {guild_id},
	query = query,
} end

function API:createGuildScheduledEvent(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/scheduled-events",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:getGuildScheduledEvent(guild_id, guild_scheduled_event_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}",
	params = {guild_id, guild_scheduled_event_id},
	query = query,
} end

function API:updateGuildScheduledEvent(guild_id, guild_scheduled_event_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}",
	params = {guild_id, guild_scheduled_event_id},
	body = body,
	reason = reason,
} end

function API:deleteGuildScheduledEvent(guild_id, guild_scheduled_event_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}",
	params = {guild_id, guild_scheduled_event_id},
	reason = reason,
} end

function API:createGuildScheduledEventException(guild_id, guild_scheduled_event_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/exceptions",
	params = {guild_id, guild_scheduled_event_id},
	body = body,
	reason = reason,
} end

function API:updateGuildScheduledEventException(guild_id, guild_scheduled_event_id, exception_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/exceptions/{exception_id}",
	params = {guild_id, guild_scheduled_event_id, exception_id},
	body = body,
	reason = reason,
} end

function API:deleteGuildScheduledEventException(guild_id, guild_scheduled_event_id, exception_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/exceptions/{exception_id}",
	params = {guild_id, guild_scheduled_event_id, exception_id},
	reason = reason,
} end

function API:listGuildScheduledEventUsers(guild_id, guild_scheduled_event_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/users",
	params = {guild_id, guild_scheduled_event_id},
	query = query,
} end

function API:countGuildScheduledEventUsers(guild_id, guild_scheduled_event_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/users/counts",
	params = {guild_id, guild_scheduled_event_id},
	query = query,
} end

function API:listGuildScheduledEventExceptionUsers(guild_id, guild_scheduled_event_id, guild_scheduled_event_exception_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/scheduled-events/{guild_scheduled_event_id}/{guild_scheduled_event_exception_id}/users",
	params = {guild_id, guild_scheduled_event_id, guild_scheduled_event_exception_id},
	query = query,
} end

function API:listGuildSoundboardSounds(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/soundboard-sounds",
	params = {guild_id},
} end

function API:createGuildSoundboardSound(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/soundboard-sounds",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:getGuildSoundboardSound(guild_id, sound_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/soundboard-sounds/{sound_id}",
	params = {guild_id, sound_id},
} end

function API:updateGuildSoundboardSound(guild_id, sound_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/soundboard-sounds/{sound_id}",
	params = {guild_id, sound_id},
	body = body,
	reason = reason,
} end

function API:deleteGuildSoundboardSound(guild_id, sound_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/soundboard-sounds/{sound_id}",
	params = {guild_id, sound_id},
	reason = reason,
} end

function API:listGuildStickers(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/stickers",
	params = {guild_id},
} end

function API:createGuildSticker(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/stickers",
	params = {guild_id},
	body = body,
	form = true,
	reason = reason,
} end

function API:getGuildSticker(guild_id, sticker_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/stickers/{sticker_id}",
	params = {guild_id, sticker_id},
} end

function API:updateGuildSticker(guild_id, sticker_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/stickers/{sticker_id}",
	params = {guild_id, sticker_id},
	body = body,
	reason = reason,
} end

function API:deleteGuildSticker(guild_id, sticker_id, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/stickers/{sticker_id}",
	params = {guild_id, sticker_id},
	reason = reason,
} end

function API:listGuildTemplates(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/templates",
	params = {guild_id},
} end

function API:createGuildTemplate(guild_id, body, reason) return self:request {
	method = "POST",
	route = "/guilds/{guild_id}/templates",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:syncGuildTemplate(guild_id, code, reason) return self:request {
	method = "PUT",
	route = "/guilds/{guild_id}/templates/{code}",
	params = {guild_id, code},
	reason = reason,
} end

function API:updateGuildTemplate(guild_id, code, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/templates/{code}",
	params = {guild_id, code},
	body = body,
	reason = reason,
} end

function API:deleteGuildTemplate(guild_id, code, reason) return self:request {
	method = "DELETE",
	route = "/guilds/{guild_id}/templates/{code}",
	params = {guild_id, code},
	reason = reason,
} end

function API:getActiveGuildThreads(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/threads/active",
	params = {guild_id},
} end

function API:getGuildVanityUrl(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/vanity-url",
	params = {guild_id},
} end

function API:getSelfVoiceState(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/voice-states/@me",
	params = {guild_id},
} end

function API:updateSelfVoiceState(guild_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/voice-states/@me",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:getVoiceState(guild_id, user_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/voice-states/{user_id}",
	params = {guild_id, user_id},
} end

function API:updateVoiceState(guild_id, user_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/voice-states/{user_id}",
	params = {guild_id, user_id},
	body = body,
	reason = reason,
} end

function API:getGuildWebhooks(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/webhooks",
	params = {guild_id},
} end

function API:getGuildWelcomeScreen(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/welcome-screen",
	params = {guild_id},
} end

function API:updateGuildWelcomeScreen(guild_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/welcome-screen",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:getGuildWidgetSettings(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/widget",
	params = {guild_id},
} end

function API:updateGuildWidgetSettings(guild_id, body, reason) return self:request {
	method = "PATCH",
	route = "/guilds/{guild_id}/widget",
	params = {guild_id},
	body = body,
	reason = reason,
} end

function API:getGuildWidget(guild_id) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/widget.json",
	params = {guild_id},
} end

function API:getGuildWidgetPng(guild_id, query) return self:request {
	method = "GET",
	route = "/guilds/{guild_id}/widget.png",
	params = {guild_id},
	query = query,
} end

function API:createInteractionResponse(interaction_id, interaction_token, body, files, query, reason) return self:request {
	method = "POST",
	route = "/interactions/{interaction_id}/{interaction_token}/callback",
	params = {interaction_id, interaction_token},
	body = body,
	files = files,
	query = query,
	reason = reason,
} end

function API:inviteResolve(code, query) return self:request {
	method = "GET",
	route = "/invites/{code}",
	params = {code},
	query = query,
} end

function API:inviteRevoke(code, reason) return self:request {
	method = "DELETE",
	route = "/invites/{code}",
	params = {code},
	reason = reason,
} end

function API:getInviteTargetUsers(code) return self:request {
	method = "GET",
	route = "/invites/{code}/target-users",
	params = {code},
} end

function API:updateInviteTargetUsers(code, body, reason) return self:request {
	method = "PUT",
	route = "/invites/{code}/target-users",
	params = {code},
	body = body,
	form = true,
	reason = reason,
} end

function API:bulkAddInviteTargetUsers(code, body, reason) return self:request {
	method = "POST",
	route = "/invites/{code}/target-users/bulk-add",
	params = {code},
	body = body,
	reason = reason,
} end

function API:bulkRemoveInviteTargetUsers(code, body, reason) return self:request {
	method = "POST",
	route = "/invites/{code}/target-users/bulk-delete",
	params = {code},
	body = body,
	reason = reason,
} end

function API:getInviteTargetUsersJobStatus(code) return self:request {
	method = "GET",
	route = "/invites/{code}/target-users/job-status",
	params = {code},
} end

function API:addInviteTargetUser(code, user_id, reason) return self:request {
	method = "PUT",
	route = "/invites/{code}/target-users/{user_id}",
	params = {code, user_id},
	reason = reason,
} end

function API:removeInviteTargetUser(code, user_id, reason) return self:request {
	method = "DELETE",
	route = "/invites/{code}/target-users/{user_id}",
	params = {code, user_id},
	reason = reason,
} end

function API:createLobby(body, reason) return self:request {
	method = "POST",
	route = "/lobbies",
	body = body,
	reason = reason,
} end

function API:createOrJoinLobby(body, reason) return self:request {
	method = "PUT",
	route = "/lobbies",
	body = body,
	reason = reason,
} end

function API:getLobby(lobby_id) return self:request {
	method = "GET",
	route = "/lobbies/{lobby_id}",
	params = {lobby_id},
} end

function API:editLobby(lobby_id, body, reason) return self:request {
	method = "PATCH",
	route = "/lobbies/{lobby_id}",
	params = {lobby_id},
	body = body,
	reason = reason,
} end

function API:deleteLobby(lobby_id, reason) return self:request {
	method = "DELETE",
	route = "/lobbies/{lobby_id}",
	params = {lobby_id},
	reason = reason,
} end

function API:editLobbyChannelLink(lobby_id, body, reason) return self:request {
	method = "PATCH",
	route = "/lobbies/{lobby_id}/channel-linking",
	params = {lobby_id},
	body = body,
	reason = reason,
} end

function API:leaveLobby(lobby_id, reason) return self:request {
	method = "DELETE",
	route = "/lobbies/{lobby_id}/members/@me",
	params = {lobby_id},
	reason = reason,
} end

function API:createLinkedLobbyGuildInviteForSelf(lobby_id, reason) return self:request {
	method = "POST",
	route = "/lobbies/{lobby_id}/members/@me/invites",
	params = {lobby_id},
	reason = reason,
} end

function API:bulkUpdateLobbyMembers(lobby_id, body, reason) return self:request {
	method = "POST",
	route = "/lobbies/{lobby_id}/members/bulk",
	params = {lobby_id},
	body = body,
	array = true,
	reason = reason,
} end

function API:addLobbyMember(lobby_id, user_id, body, reason) return self:request {
	method = "PUT",
	route = "/lobbies/{lobby_id}/members/{user_id}",
	params = {lobby_id, user_id},
	body = body,
	reason = reason,
} end

function API:deleteLobbyMember(lobby_id, user_id, reason) return self:request {
	method = "DELETE",
	route = "/lobbies/{lobby_id}/members/{user_id}",
	params = {lobby_id, user_id},
	reason = reason,
} end

function API:createLinkedLobbyGuildInviteForUser(lobby_id, user_id, reason) return self:request {
	method = "POST",
	route = "/lobbies/{lobby_id}/members/{user_id}/invites",
	params = {lobby_id, user_id},
	reason = reason,
} end

function API:getLobbyMessages(lobby_id, query) return self:request {
	method = "GET",
	route = "/lobbies/{lobby_id}/messages",
	params = {lobby_id},
	query = query,
} end

function API:createLobbyMessage(lobby_id, body, files, reason) return self:request {
	method = "POST",
	route = "/lobbies/{lobby_id}/messages",
	params = {lobby_id},
	body = body,
	files = files,
	reason = reason,
} end

function API:updateLobbyMessageExternalModerationMetadata(lobby_id, message_id, body, files, reason) return self:request {
	method = "PUT",
	route = "/lobbies/{lobby_id}/messages/{message_id}/moderation-metadata",
	params = {lobby_id, message_id},
	body = body,
	files = files,
	reason = reason,
} end

function API:getMyOauth2Authorization() return self:request {
	method = "GET",
	route = "/oauth2/@me",
} end

function API:getMyOauth2Application() return self:request {
	method = "GET",
	route = "/oauth2/applications/@me",
} end

function API:getPublicKeys() return self:request {
	method = "GET",
	route = "/oauth2/keys",
} end

function API:getOpenidConnectUserinfo() return self:request {
	method = "GET",
	route = "/oauth2/userinfo",
} end

function API:updateUserMessageExternalModerationMetadata(user_id_1, user_id_2, message_id, body, files, reason) return self:request {
	method = "PUT",
	route = "/partner-sdk/dms/{user_id_1}/{user_id_2}/messages/{message_id}/moderation-metadata",
	params = {user_id_1, user_id_2, message_id},
	body = body,
	files = files,
	reason = reason,
} end

function API:partnerSdkUnmergeProvisionalAccount(body, reason) return self:request {
	method = "POST",
	route = "/partner-sdk/provisional-accounts/unmerge",
	body = body,
	reason = reason,
} end

function API:botPartnerSdkUnmergeProvisionalAccount(body, reason) return self:request {
	method = "POST",
	route = "/partner-sdk/provisional-accounts/unmerge/bot",
	body = body,
	reason = reason,
} end

function API:partnerSdkToken(body, reason) return self:request {
	method = "POST",
	route = "/partner-sdk/token",
	body = body,
	reason = reason,
} end

function API:botPartnerSdkToken(body, reason) return self:request {
	method = "POST",
	route = "/partner-sdk/token/bot",
	body = body,
	reason = reason,
} end

function API:getSkuSubscriptions(sku_id, query) return self:request {
	method = "GET",
	route = "/skus/{sku_id}/subscriptions",
	params = {sku_id},
	query = query,
} end

function API:getSkuSubscription(sku_id, subscription_id, query) return self:request {
	method = "GET",
	route = "/skus/{sku_id}/subscriptions/{subscription_id}",
	params = {sku_id, subscription_id},
	query = query,
} end

function API:getSoundboardDefaultSounds() return self:request {
	method = "GET",
	route = "/soundboard-default-sounds",
} end

function API:createStageInstance(body, reason) return self:request {
	method = "POST",
	route = "/stage-instances",
	body = body,
	reason = reason,
} end

function API:getStageInstance(channel_id) return self:request {
	method = "GET",
	route = "/stage-instances/{channel_id}",
	params = {channel_id},
} end

function API:updateStageInstance(channel_id, body, reason) return self:request {
	method = "PATCH",
	route = "/stage-instances/{channel_id}",
	params = {channel_id},
	body = body,
	reason = reason,
} end

function API:deleteStageInstance(channel_id, reason) return self:request {
	method = "DELETE",
	route = "/stage-instances/{channel_id}",
	params = {channel_id},
	reason = reason,
} end

function API:listStickerPacks() return self:request {
	method = "GET",
	route = "/sticker-packs",
} end

function API:getStickerPack(pack_id) return self:request {
	method = "GET",
	route = "/sticker-packs/{pack_id}",
	params = {pack_id},
} end

function API:getSticker(sticker_id) return self:request {
	method = "GET",
	route = "/stickers/{sticker_id}",
	params = {sticker_id},
} end

function API:getMyUser() return self:request {
	method = "GET",
	route = "/users/@me",
} end

function API:updateMyUser(body, reason) return self:request {
	method = "PATCH",
	route = "/users/@me",
	body = body,
	reason = reason,
} end

function API:getCurrentUserApplicationEntitlements(application_id, query) return self:request {
	method = "GET",
	route = "/users/@me/applications/{application_id}/entitlements",
	params = {application_id},
	query = query,
} end

function API:getApplicationUserRoleConnection(application_id) return self:request {
	method = "GET",
	route = "/users/@me/applications/{application_id}/role-connection",
	params = {application_id},
} end

function API:updateApplicationUserRoleConnection(application_id, body, reason) return self:request {
	method = "PUT",
	route = "/users/@me/applications/{application_id}/role-connection",
	params = {application_id},
	body = body,
	reason = reason,
} end

function API:deleteApplicationUserRoleConnection(application_id, reason) return self:request {
	method = "DELETE",
	route = "/users/@me/applications/{application_id}/role-connection",
	params = {application_id},
	reason = reason,
} end

function API:createDm(body, reason) return self:request {
	method = "POST",
	route = "/users/@me/channels",
	body = body,
	reason = reason,
} end

function API:listMyConnections() return self:request {
	method = "GET",
	route = "/users/@me/connections",
} end

function API:listMyGuilds(query) return self:request {
	method = "GET",
	route = "/users/@me/guilds",
	query = query,
} end

function API:leaveGuild(guild_id, reason) return self:request {
	method = "DELETE",
	route = "/users/@me/guilds/{guild_id}",
	params = {guild_id},
	reason = reason,
} end

function API:getMyGuildMember(guild_id) return self:request {
	method = "GET",
	route = "/users/@me/guilds/{guild_id}/member",
	params = {guild_id},
} end

function API:getUser(user_id) return self:request {
	method = "GET",
	route = "/users/{user_id}",
	params = {user_id},
} end

function API:listVoiceRegions() return self:request {
	method = "GET",
	route = "/voice/regions",
} end

function API:getWebhook(webhook_id) return self:request {
	method = "GET",
	route = "/webhooks/{webhook_id}",
	params = {webhook_id},
} end

function API:updateWebhook(webhook_id, body, reason) return self:request {
	method = "PATCH",
	route = "/webhooks/{webhook_id}",
	params = {webhook_id},
	body = body,
	reason = reason,
} end

function API:deleteWebhook(webhook_id, reason) return self:request {
	method = "DELETE",
	route = "/webhooks/{webhook_id}",
	params = {webhook_id},
	reason = reason,
} end

function API:getWebhookByToken(webhook_id, webhook_token) return self:request {
	method = "GET",
	route = "/webhooks/{webhook_id}/{webhook_token}",
	params = {webhook_id, webhook_token},
} end

function API:executeWebhook(webhook_id, webhook_token, body, files, query, reason) return self:request {
	method = "POST",
	route = "/webhooks/{webhook_id}/{webhook_token}",
	params = {webhook_id, webhook_token},
	body = body,
	files = files,
	query = query,
	reason = reason,
} end

function API:updateWebhookByToken(webhook_id, webhook_token, body, reason) return self:request {
	method = "PATCH",
	route = "/webhooks/{webhook_id}/{webhook_token}",
	params = {webhook_id, webhook_token},
	body = body,
	reason = reason,
} end

function API:deleteWebhookByToken(webhook_id, webhook_token, reason) return self:request {
	method = "DELETE",
	route = "/webhooks/{webhook_id}/{webhook_token}",
	params = {webhook_id, webhook_token},
	reason = reason,
} end

function API:executeGithubCompatibleWebhook(webhook_id, webhook_token, body, query, reason) return self:request {
	method = "POST",
	route = "/webhooks/{webhook_id}/{webhook_token}/github",
	params = {webhook_id, webhook_token},
	body = body,
	query = query,
	reason = reason,
} end

function API:getOriginalWebhookMessage(webhook_id, webhook_token, query) return self:request {
	method = "GET",
	route = "/webhooks/{webhook_id}/{webhook_token}/messages/@original",
	params = {webhook_id, webhook_token},
	query = query,
} end

function API:updateOriginalWebhookMessage(webhook_id, webhook_token, body, files, query, reason) return self:request {
	method = "PATCH",
	route = "/webhooks/{webhook_id}/{webhook_token}/messages/@original",
	params = {webhook_id, webhook_token},
	body = body,
	files = files,
	query = query,
	reason = reason,
} end

function API:deleteOriginalWebhookMessage(webhook_id, webhook_token, query, reason) return self:request {
	method = "DELETE",
	route = "/webhooks/{webhook_id}/{webhook_token}/messages/@original",
	params = {webhook_id, webhook_token},
	query = query,
	reason = reason,
} end

function API:getWebhookMessage(webhook_id, webhook_token, message_id, query) return self:request {
	method = "GET",
	route = "/webhooks/{webhook_id}/{webhook_token}/messages/{message_id}",
	params = {webhook_id, webhook_token, message_id},
	query = query,
} end

function API:updateWebhookMessage(webhook_id, webhook_token, message_id, body, files, query, reason) return self:request {
	method = "PATCH",
	route = "/webhooks/{webhook_id}/{webhook_token}/messages/{message_id}",
	params = {webhook_id, webhook_token, message_id},
	body = body,
	files = files,
	query = query,
	reason = reason,
} end

function API:deleteWebhookMessage(webhook_id, webhook_token, message_id, query, reason) return self:request {
	method = "DELETE",
	route = "/webhooks/{webhook_id}/{webhook_token}/messages/{message_id}",
	params = {webhook_id, webhook_token, message_id},
	query = query,
	reason = reason,
} end

function API:executeSlackCompatibleWebhook(webhook_id, webhook_token, body, files, query, reason) return self:request {
	method = "POST",
	route = "/webhooks/{webhook_id}/{webhook_token}/slack",
	params = {webhook_id, webhook_token},
	body = body,
	files = files,
	query = query,
	reason = reason,
} end

---- end generated code ----

return API