local discordia = require('discordia')
local intents = discordia.enums.gatewayIntent

local client = discordia.Client({
	gatewayIntents = intents.guilds + intents.guildMessages + intents.messageContent,
})

client:on('ready', function()
	client:log('info', 'Logged in as %s', client.user.username)
end)

client:on('messageCreate', function(message)
	if message.author.bot then return end
	if message.content == '!ping' then
		local stopwatch = discordia.Stopwatch()
		local reply = message:reply('Pong!')
		if reply then
			reply:edit(string.format('Pong! %i ms', stopwatch:getTime():toMilliseconds()))
		end
	elseif message.content == '!react' then
		message:addReaction('👋')
	end
end)

client:run(assert(os.getenv('DISCORD_TOKEN'), 'Set DISCORD_TOKEN to your bot token'))
