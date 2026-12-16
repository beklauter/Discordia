local discordia = require('discordia')
local componentType = discordia.enums.messageComponentType

local client = discordia.Client()

client:on('ready', function()
	local commands, err = client:setCommands({
		{name = 'profile', description = 'Shows your profile card'},
	})
	if not commands then
		client:log('error', 'Could not register commands: %s', err)
	end
end)

client:on('interactionCreate', function(interaction)
	if interaction.commandName ~= 'profile' then return end

	local user = interaction.user
	interaction:reply({components = {{
		type = componentType.container,
		accent_color = discordia.Color.fromRGB(88, 101, 242):toDec(),
		components = {
			{type = componentType.section,
				components = {
					{type = componentType.textDisplay, content = '## ' .. user.name},
					{type = componentType.textDisplay, content = 'Account created ' .. user.createdAt:toMention('R')},
				},
				accessory = {type = componentType.thumbnail, media = {url = user.avatarURL}},
			},
			{type = componentType.separator},
			{type = componentType.textDisplay, content = '-# Requested ' .. discordia.Date():toMention('f')},
			{type = componentType.actionRow, components = {
				{type = componentType.button, style = discordia.enums.buttonStyleType.link, label = 'Open avatar', url = user.avatarURL},
			}},
		},
	}}})
end)

client:run(assert(os.getenv('DISCORD_TOKEN'), 'Set DISCORD_TOKEN to your bot token'))
