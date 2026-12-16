--[=[
@c Interaction x Container
@d A slash command, context menu command, component click, autocomplete request or modal submit, received in the `interactionCreate` event. Answer it within 3 seconds with `reply`, `defer`, `update`, `deferUpdate`, `showModal` or `autocomplete`; after that, `editReply` and `followUp` work for 15 minutes.
]=]

local Container = require('./Container')
local Member = require('./Member')
local Message = require('./Message')
local class = require('../class')
local enums = require('../enums')

local Interaction, get = class('Interaction', Container)

local callback = enums.interactionCallbackType
local optionType = enums.applicationCommandOptionType
local EPHEMERAL = enums.messageFlag.ephemeral

Container._fields(get, {'application_id', 'type', 'data', 'guild_id', 'channel_id', 'token', 'version', 'app_permissions', 'locale', 'guild_locale', 'context', 'entitlements'})

--[=[@p applicationId string The ID of the bot's application.]=]
--[=[@p type integer A value of `enums.interactionType`.]=]
--[=[@p data table? The raw interaction data.]=]
--[=[@p guildId string? The ID of the guild. `nil` in DMs.]=]
--[=[@p channelId string? The ID of the channel.]=]
--[=[@p token string The token used to answer.]=]
--[=[@p version integer Always 1.]=]
--[=[@p appPermissions string The bot's permissions in the channel, as a decimal string.]=]
--[=[@p locale string? The user's language, like `en-US`.]=]
--[=[@p guildLocale string? The guild's language.]=]
--[=[@p context integer? A value of `enums.interactionContextType`.]=]
--[=[@p entitlements table[] The raw entitlements of the user and guild.]=]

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
	self._modalFields = parseFields(d.components, {})
end

--[=[@p user User The user who triggered the interaction.]=]
function get:user()
	return self._user
end

--[=[@p member Member? The user as a guild member. `nil` in DMs.]=]
function get:member()
	return self._member
end

--[=[@p message Message? The message of a clicked component.]=]
function get:message()
	return self._message
end

--[=[@p commandName string? The name of the command.]=]
function get:commandName()
	return self._data.data and self._data.data.name
end

--[=[@p subcommand string? The subcommand path, like `group sub`.]=]
function get:subcommand()
	if #self._path > 0 then
		return table.concat(self._path, ' ')
	end
end

--[=[@p options table The option values of the command, by option name, from every subcommand level.]=]
function get:options()
	return self._options
end

--[=[@p focused string? The name of the option the user is typing in, for autocomplete.]=]
function get:focused()
	return self._focused
end

--[=[@p customId string? The custom ID of the clicked component or submitted modal.]=]
function get:customId()
	return self._data.data and self._data.data.custom_id
end

--[=[@p values string[]? The selected values of a select menu.]=]
function get:values()
	return self._data.data and self._data.data.values
end

--[=[@p fields table The values of a submitted modal, by custom ID. Select menus inside the modal give a list.]=]
function get:fields()
	return self._modalFields
end

--[=[@p targetId string? The ID of the user or message of a context menu command.]=]
function get:targetId()
	return self._data.data and self._data.data.target_id
end

--[=[@p resolved table? The raw users, members, roles, channels, messages and attachments of the options.]=]
function get:resolved()
	return self._data.data and self._data.data.resolved
end

function Interaction:_callback(type, data, files)
	local body = {type = type, data = data}
	return self._client:_done(self._client._api:createInteractionResponse(self.id, self.token, body, files))
end

--[=[
@m reply
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r boolean
@d Answers with a message.
]=]
function Interaction:reply(payload, files)
	return self:_callback(callback.channelMessageWithSource, self._client:_payload(payload), files)
end

--[=[
@m defer
@t http
@op ephemeral boolean Make the later message ephemeral.
@r boolean
@d Answers with "thinking…" to send the message later with `editReply`.
]=]
function Interaction:defer(ephemeral)
	return self:_callback(callback.deferredChannelMessageWithSource, ephemeral and {flags = EPHEMERAL} or nil)
end

--[=[
@m update
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r boolean
@d Answers a component click by changing the component's message.
]=]
function Interaction:update(payload, files)
	return self:_callback(callback.updateMessage, self._client:_payload(payload), files)
end

--[=[
@m deferUpdate
@t http
@r boolean
@d Answers a component click without changing the message yet.
]=]
function Interaction:deferUpdate()
	return self:_callback(callback.deferredUpdateMessage)
end

--[=[
@m showModal
@t http
@p modal table
@r boolean
@d Answers with a modal. `modal` takes `custom_id`, `title` and `components`.
]=]
function Interaction:showModal(modal)
	return self:_callback(callback.modal, modal)
end

--[=[
@m autocomplete
@t http
@p choices table[]
@r boolean
@d Answers an autocomplete request with up to 25 choices of `{name, value}`.
]=]
function Interaction:autocomplete(choices)
	return self:_callback(callback.applicationCommandAutocompleteResult, {choices = choices})
end

--[=[
@m editReply
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r Message
@d Changes the first answer message.
]=]
function Interaction:editReply(payload, files)
	local api = self._client._api
	return self._client:_message(api:updateOriginalWebhookMessage(self.applicationId, self.token, self._client:_payload(payload), files))
end

--[=[
@m deleteReply
@t http
@r boolean
@d Deletes the first answer message.
]=]
function Interaction:deleteReply()
	return self._client:_done(self._client._api:deleteOriginalWebhookMessage(self.applicationId, self.token))
end

--[=[
@m followUp
@t http
@p payload string|table Message content, or a table with Discord's message fields; `ephemeral = true` sets the ephemeral flag.
@op files table A list of `{name, content}` pairs to upload.
@r Message
@d Sends another message after the first answer.
]=]
function Interaction:followUp(payload, files)
	local api = self._client._api
	return self._client:_message(api:executeWebhook(self.applicationId, self.token, self._client:_payload(payload), files, {wait = true}))
end

return Interaction
