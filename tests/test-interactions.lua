local Client = require('../libs/client/Client')
local Channel = require('../libs/containers/Channel')
local enums = require('../libs/enums')
local utils = require('./utils')

local assertEqual = utils.assertEqual
local assertTrue = utils.assertTrue
local assertNil = utils.assertNil

local client = Client({logLevel = 0})
local shard = {_id = 0}
client._shards[0] = shard

local calls = {}
local function stub(c, name, result)
	rawset(c._api, name, function(_, ...)
		table.insert(calls, {name, ...})
		if type(result) == 'function' then
			return result(...)
		end
		return result
	end)
end

local function lastCall()
	return calls[#calls]
end

local function message(channelId, body)
	return {id = '70', channel_id = channelId, content = body.content}
end

stub(client, 'createInteractionResponse', {})
stub(client, 'updateOriginalWebhookMessage', function(_, _, body) return message('2', body) end)
stub(client, 'executeWebhook', function(_, _, body) return message('2', body) end)
stub(client, 'deleteOriginalWebhookMessage', {})
stub(client, 'bulkSetApplicationCommands', function(_, commands) return commands end)
stub(client, 'bulkSetGuildApplicationCommands', function(_, _, commands) return commands end)
stub(client, 'createMessage', message)

local received
client:on('interactionCreate', function(interaction) received = interaction end)

local function interact(d)
	d.id, d.token, d.application_id = d.id or '100', 'TOKEN', '20'
	client:_dispatch('INTERACTION_CREATE', d, shard)
	return received
end

local type = enums.interactionType
local callback = enums.interactionCallbackType

coroutine.wrap(function()

	client:_dispatch('READY', {user = {id = '10', username = 'bot'}, guilds = {}, application = {id = '20'}}, shard)

	local commands = {{name = 'ping', description = 'Pong!'}}
	assertEqual(client:setCommands(commands), commands)
	assertEqual(lastCall()[1], 'bulkSetApplicationCommands')
	assertEqual(lastCall()[2], '20')
	client:setCommands(commands, '1')
	assertEqual(lastCall()[1], 'bulkSetGuildApplicationCommands')
	assertEqual(lastCall()[3], '1')

	local i = interact({
		type = type.applicationCommand, guild_id = '1', channel_id = '2',
		member = {user = {id = '3', username = 'alice'}, nick = 'Al', roles = {}},
		data = {name = 'config', options = {{type = 2, name = 'role', options = {{type = 1, name = 'add', options = {
			{type = 8, name = 'role', value = '4'},
			{type = 5, name = 'silent', value = true},
		}}}}}},
	})
	assertEqual(i.commandName, 'config')
	assertEqual(i.subcommand, 'role add')
	assertEqual(i.options.role, '4')
	assertEqual(i.options.silent, true)
	assertEqual(i.user.username, 'alice')
	assertEqual(i.member.name, 'Al')
	assertEqual(i.member.guildId, '1')

	assertTrue(i:reply('pong'))
	assertEqual(lastCall()[1], 'createInteractionResponse')
	assertEqual(lastCall()[2], '100')
	assertEqual(lastCall()[3], 'TOKEN')
	assertEqual(lastCall()[4].type, callback.channelMessageWithSource)
	assertEqual(lastCall()[4].data.content, 'pong')

	i:reply({content = 'secret', ephemeral = true})
	assertEqual(lastCall()[4].data.flags, enums.messageFlag.ephemeral)
	assertNil(lastCall()[4].data.ephemeral)

	i:defer(true)
	assertEqual(lastCall()[4].type, callback.deferredChannelMessageWithSource)
	assertEqual(lastCall()[4].data.flags, enums.messageFlag.ephemeral)

	local reply = i:editReply('done')
	assertEqual(lastCall()[1], 'updateOriginalWebhookMessage')
	assertEqual(lastCall()[2], '20')
	assertEqual(reply.content, 'done')

	local followUp = i:followUp('more')
	assertEqual(lastCall()[1], 'executeWebhook')
	assertEqual(lastCall()[6].wait, true)
	assertEqual(followUp.content, 'more')

	assertTrue(i:deleteReply())
	assertEqual(lastCall()[1], 'deleteOriginalWebhookMessage')

	i = interact({
		type = type.messageComponent, channel_id = '5',
		user = {id = '6', username = 'bob'},
		message = {id = '60', channel_id = '5', content = 'pick one', author = {id = '10', username = 'bot'}},
		data = {custom_id = 'colors', component_type = 3, values = {'red', 'blue'}},
	})
	assertNil(i.member)
	assertEqual(i.user.username, 'bob')
	assertEqual(i.customId, 'colors')
	assertEqual(i.values[2], 'blue')
	assertEqual(i.message.content, 'pick one')
	assertNil(i.subcommand)

	i:update({components = {{type = enums.messageComponentType.textDisplay, content = 'You picked red'}}})
	assertEqual(lastCall()[4].type, callback.updateMessage)
	assertEqual(lastCall()[4].data.flags, enums.messageFlag.isComponentsV2)
	i:deferUpdate()
	assertEqual(lastCall()[4].type, callback.deferredUpdateMessage)

	local modal = {custom_id = 'feedback', title = 'Feedback', components = {}}
	i:showModal(modal)
	assertEqual(lastCall()[4].type, callback.modal)
	assertEqual(lastCall()[4].data, modal)

	i = interact({
		type = type.modalSubmit, channel_id = '5', user = {id = '6', username = 'bob'},
		data = {custom_id = 'feedback', components = {
			{type = 1, components = {{type = 4, custom_id = 'title', value = 'Hi'}}},
			{type = 18, component = {type = 3, custom_id = 'mood', values = {'happy'}}},
		}},
	})
	assertEqual(i.fields.title, 'Hi')
	assertEqual(i.fields.mood[1], 'happy')

	i = interact({
		type = type.applicationCommandAutocomplete, channel_id = '5', user = {id = '6', username = 'bob'},
		data = {name = 'music', options = {{type = 1, name = 'play', options = {{type = 3, name = 'song', value = 'nev', focused = true}}}}},
	})
	assertEqual(i.focused, 'song')
	assertEqual(i.options.song, 'nev')
	i:autocomplete({{name = 'Never Gonna', value = 'ng'}})
	assertEqual(lastCall()[4].type, callback.applicationCommandAutocompleteResult)
	assertEqual(lastCall()[4].data.choices[1].value, 'ng')

	local channel = Channel({id = '2', guild_id = '1'}, client)
	channel:send({components = {{type = 1, components = {}}}})
	assertNil(lastCall()[3].flags)
	channel:send({content = 'x', ephemeral = true, flags = enums.messageFlag.suppressNotifications})
	assertEqual(lastCall()[3].flags, enums.messageFlag.suppressNotifications + enums.messageFlag.ephemeral)

	local other = Client({logLevel = 0})
	stub(other, 'getMyApplication', {id = '21'})
	stub(other, 'bulkSetApplicationCommands', {})
	other:setCommands({})
	assertEqual(lastCall()[2], '21')

end)()
