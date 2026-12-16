local discordia = require('discordia')
local intents = discordia.enums.gatewayIntent

local client = discordia.Client({
	gatewayIntents = intents.guilds + intents.guildMembers,
})

local function systemChannel(guildId)
	local guild = client:getGuild(guildId)
	return guild and guild.systemChannelId and client:getChannel(guild.systemChannelId)
end

client:on('memberJoin', function(member)
	local channel = systemChannel(member.guildId)
	if not channel then return end
	channel:send({
		content = 'Welcome ' .. member.mention .. '!',
		embeds = {{
			title = 'Welcome to ' .. client:getGuild(member.guildId).name,
			description = 'Account created ' .. member.user.createdAt:toMention('R'),
			thumbnail = {url = member.avatarURL},
			color = 0x57F287,
			timestamp = discordia.Date():toISO(),
		}},
		allowed_mentions = {users = {member.id}},
	})
end)

client:on('memberLeave', function(member)
	local channel = systemChannel(member.guildId)
	if channel then
		channel:send(member.user.username .. ' left the server.')
	end
end)

client:run(assert(os.getenv('DISCORD_TOKEN'), 'Set DISCORD_TOKEN to your bot token'))
