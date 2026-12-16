local discordia = require('discordia')
local timer = require('timer')
local enums = discordia.enums
local optionType = enums.applicationCommandOptionType

local client = discordia.Client()

local FRUITS = {'Apple', 'Apricot', 'Banana', 'Blueberry', 'Cherry', 'Grape', 'Lemon', 'Mango', 'Orange', 'Peach', 'Pear', 'Plum'}

client:on('ready', function()
	local commands, err = client:setCommands({
		{name = 'hello', description = 'Says hello'},
		{name = 'userinfo', description = 'Shows information about a member', contexts = {enums.interactionContextType.guild}, options = {
			{type = optionType.user, name = 'user', description = 'The member, or you'},
		}},
		{name = 'roll', description = 'Rolls a die', options = {
			{type = optionType.integer, name = 'sides', description = 'Number of sides', min_value = 2, max_value = 100},
		}},
		{name = 'fruit', description = 'Picks a fruit', options = {
			{type = optionType.string, name = 'name', description = 'Start typing', required = true, autocomplete = true},
		}},
		{name = 'slow', description = 'Answers after three seconds'},
		{name = 'export', description = 'Sends the fruit list as a file'},
	})
	if not commands then
		client:log('error', 'Could not register commands: %s', err)
	end
end)

client:on('interactionCreate', function(interaction)

	if interaction.type == enums.interactionType.applicationCommandAutocomplete then
		local typed = (interaction.options.name or ''):lower()
		local choices = {}
		for _, fruit in ipairs(FRUITS) do
			if fruit:lower():find(typed, 1, true) and #choices < 25 then
				table.insert(choices, {name = fruit, value = fruit})
			end
		end
		return interaction:autocomplete(choices)
	end

	local name = interaction.commandName

	if name == 'hello' then
		interaction:reply('Hello, ' .. interaction.user.mention .. '!')

	elseif name == 'userinfo' then
		local member, err = client:getMember(interaction.guildId, interaction.options.user or interaction.user.id)
		if not member then
			return interaction:reply({content = 'Could not find the member: ' .. err, ephemeral = true})
		end
		interaction:reply({embeds = {{
			title = member.name,
			thumbnail = {url = member.avatarURL},
			color = 0x5865F2,
			fields = {
				{name = 'Account created', value = member.user.createdAt:toMention('R'), inline = true},
				{name = 'Joined', value = discordia.Date.fromISO(member.joinedAt):toMention('R'), inline = true},
				{name = 'Roles', value = tostring(#member.roles), inline = true},
			},
			footer = {text = 'ID ' .. member.id},
			timestamp = discordia.Date():toISO(),
		}}})

	elseif name == 'roll' then
		local sides = interaction.options.sides or 6
		interaction:reply(string.format('🎲 %i (1 to %i)', math.random(sides), sides))

	elseif name == 'fruit' then
		interaction:reply({content = 'You picked ' .. interaction.options.name, ephemeral = true})

	elseif name == 'slow' then
		interaction:defer()
		timer.sleep(3000)
		interaction:editReply('Done after three seconds.')

	elseif name == 'export' then
		interaction:reply({content = 'Here is the list.'}, {{'fruits.txt', table.concat(FRUITS, '\n')}})

	end

end)

client:run(assert(os.getenv('DISCORD_TOKEN'), 'Set DISCORD_TOKEN to your bot token'))
