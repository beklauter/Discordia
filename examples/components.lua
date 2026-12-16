local discordia = require('discordia')
local enums = discordia.enums
local componentType = enums.messageComponentType
local buttonStyle = enums.buttonStyleType

local client = discordia.Client()

local COLORS = {red = 0xED4245, green = 0x57F287, blue = 0x5865F2}

local function counter(count)
	return {
		content = 'Count: ' .. count,
		components = {{type = componentType.actionRow, components = {
			{type = componentType.button, style = buttonStyle.danger, label = '-1', custom_id = 'counter:-1'},
			{type = componentType.button, style = buttonStyle.success, label = '+1', custom_id = 'counter:1'},
			{type = componentType.button, style = buttonStyle.secondary, label = 'Reset', custom_id = 'counter:reset'},
		}}},
	}
end

client:on('ready', function()
	local commands, err = client:setCommands({
		{name = 'counter', description = 'A counter with buttons'},
		{name = 'color', description = 'Pick a color from a menu'},
		{name = 'feedback', description = 'Opens a feedback form'},
	})
	if not commands then
		client:log('error', 'Could not register commands: %s', err)
	end
end)

client:on('interactionCreate', function(interaction)

	local name, id = interaction.commandName, interaction.customId

	if name == 'counter' then
		interaction:reply(counter(0))

	elseif id and id:find('^counter:') then
		local count = tonumber(interaction.message.content:match('%-?%d+')) or 0
		local step = id:match('^counter:(.+)')
		interaction:update(counter(step == 'reset' and 0 or count + tonumber(step)))

	elseif name == 'color' then
		interaction:reply({
			content = 'Pick a color:',
			components = {{type = componentType.actionRow, components = {{
				type = componentType.stringSelect,
				custom_id = 'color',
				placeholder = 'Choose one',
				options = {
					{label = 'Red', value = 'red', emoji = {name = '🟥'}},
					{label = 'Green', value = 'green', emoji = {name = '🟩'}},
					{label = 'Blue', value = 'blue', emoji = {name = '🟦'}},
				},
			}}}},
		})

	elseif id == 'color' then
		local color = interaction.values[1]
		interaction:update({
			content = '',
			embeds = {{title = 'You picked ' .. color, color = COLORS[color]}},
			components = {},
		})

	elseif name == 'feedback' then
		interaction:showModal({
			custom_id = 'feedback',
			title = 'Feedback',
			components = {
				{type = componentType.label, label = 'Subject', component = {
					type = componentType.textInput, custom_id = 'subject', style = enums.textInputStyleType.short, max_length = 100,
				}},
				{type = componentType.label, label = 'Your message', description = 'Tell us what you think', component = {
					type = componentType.textInput, custom_id = 'message', style = enums.textInputStyleType.paragraph, required = false,
				}},
				{type = componentType.label, label = 'Rating', component = {
					type = componentType.stringSelect, custom_id = 'rating', options = {
						{label = 'Great', value = '⭐⭐⭐'}, {label = 'Okay', value = '⭐⭐'}, {label = 'Bad', value = '⭐'},
					},
				}},
			},
		})

	elseif id == 'feedback' then
		local fields = interaction.fields
		interaction:reply({
			ephemeral = true,
			embeds = {{
				title = fields.subject,
				description = fields.message ~= '' and fields.message or '*No message*',
				fields = {{name = 'Rating', value = fields.rating[1]}},
			}},
		})

	end

end)

client:run(assert(os.getenv('DISCORD_TOKEN'), 'Set DISCORD_TOKEN to your bot token'))
