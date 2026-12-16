local Container = require('./Container')
local Member = require('./Member')
local Message = require('./Message')
local class = require('../class')
local enums = require('../enums')

local Interaction, get = class('Interaction', Container)

local callback = enums.interactionCallbackType
local optionType = enums.applicationCommandOptionType
local EPHEMERAL = enums.messageFlag.ephemeral

Container.fields(get, {'application_id', 'type', 'data', 'guild_id', 'channel_id', 'token', 'version', 'app_permissions', 'locale', 'guild_locale', 'context', 'entitlements'})

local function parseOptions(options, values, path)
	local focused
	for _, option in ipairs(options or {}) do
		if option.type == optionType.subCommand or option.type == optionType.subCommandGroup then
			table.insert(path, option.name)
			focused = parseOptions(option.options, values, path) or focused
		else
			values[option.name] = option.value
			if option.focused then
				focused = option.name
			end
		end
	end
	return focused
end

local function parseFields(components, fields)
	for _, component in ipairs(components or {}) do
		if component.custom_id then
			if component.value ~= nil then
				fields[component.custom_id] = component.value
			elseif component.values then
				fields[component.custom_id] = component.values
			end
		end
		parseFields(component.components, fields)
		if component.component then
			parseFields({component.component}, fields)
		end
	end
	return fields
end

function Interaction:__init(data, client)
	Container.__init(self, data, client)
	if data.member then
		data.member.guild_id = data.guild_id
		self._member = Member(data.member, client)
		self._user = self._member.user
	elseif data.user then
		self._user = client:_newUser(data.user)
	end
	if data.message then
		self._message = Message(data.message, client)
	end
	local d = data.data or {}
	self._options, self._path = {}, {}
	self._focused = parseOptions(d.options, self._options, self._path)
	self._fields = parseFields(d.components, {})
end

function get:user()
	return self._user
end

function get:member()
	return self._member
end

function get:message()
	return self._message
end

function get:commandName()
	return self._data.data and self._data.data.name
end

function get:subcommand()
	if #self._path > 0 then
		return table.concat(self._path, ' ')
	end
end

function get:options()
	return self._options
end

function get:focused()
	return self._focused
end

function get:customId()
	return self._data.data and self._data.data.custom_id
end

function get:values()
	return self._data.data and self._data.data.values
end

function get:fields()
	return self._fields
end

function get:targetId()
	return self._data.data and self._data.data.target_id
end

function get:resolved()
	return self._data.data and self._data.data.resolved
end

function Interaction:_callback(type, data, files)
	local body = {type = type, data = data}
	return self._client:_done(self._client._api:createInteractionResponse(self.id, self.token, body, files))
end

function Interaction:reply(payload, files)
	return self:_callback(callback.channelMessageWithSource, self._client:_payload(payload), files)
end

function Interaction:defer(ephemeral)
	return self:_callback(callback.deferredChannelMessageWithSource, ephemeral and {flags = EPHEMERAL} or nil)
end

function Interaction:update(payload, files)
	return self:_callback(callback.updateMessage, self._client:_payload(payload), files)
end

function Interaction:deferUpdate()
	return self:_callback(callback.deferredUpdateMessage)
end

function Interaction:showModal(modal)
	return self:_callback(callback.modal, modal)
end

function Interaction:autocomplete(choices)
	return self:_callback(callback.applicationCommandAutocompleteResult, {choices = choices})
end

function Interaction:editReply(payload, files)
	local api = self._client._api
	return self._client:_message(api:updateOriginalWebhookMessage(self.applicationId, self.token, self._client:_payload(payload), files))
end

function Interaction:deleteReply()
	return self._client:_done(self._client._api:deleteOriginalWebhookMessage(self.applicationId, self.token))
end

function Interaction:followUp(payload, files)
	local api = self._client._api
	return self._client:_message(api:executeWebhook(self.applicationId, self.token, self._client:_payload(payload), files, {wait = true}))
end

return Interaction
