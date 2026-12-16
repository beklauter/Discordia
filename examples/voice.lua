local discordia = require('discordia')
local GUILD = {discordia.enums.interactionContextType.guild}

local client = discordia.Client()

local SONG = 'song.mp3'

client:on('ready', function()
	local commands, err = client:setCommands({
		{name = 'play', description = 'Plays ' .. SONG .. ' in your voice channel', contexts = GUILD},
		{name = 'pause', description = 'Pauses or continues', contexts = GUILD},
		{name = 'stop', description = 'Stops and leaves', contexts = GUILD},
	})
	if not commands then
		client:log('error', 'Could not register commands: %s', err)
	end
end)

local paused = {}

client:on('interactionCreate', function(interaction)

	local name, guildId = interaction.commandName, interaction.guildId
	if not guildId then return end

	if name == 'play' then
		local state = interaction.member:getVoiceState()
		local channel = state and state.channelId and client:getChannel(state.channelId)
		if not channel then
			return interaction:reply({content = 'Join a voice channel first.', ephemeral = true})
		end
		interaction:reply('Joining ' .. channel.mention .. '...')
		local voice, err = channel:join()
		if not voice then
			return interaction:editReply('Could not join: ' .. err)
		end
		interaction:editReply('Playing ' .. SONG .. ' in ' .. channel.mention)
		paused[guildId] = nil
		local _, reason = voice:playFFmpeg(SONG)
		if reason == 'stream ended' then
			voice:close()
		end

	elseif name == 'pause' then
		local voice = client:getVoiceConnection(guildId)
		if not voice then
			return interaction:reply({content = 'Nothing is playing.', ephemeral = true})
		end
		if paused[guildId] then
			voice:resume()
		else
			voice:pause()
		end
		paused[guildId] = not paused[guildId] or nil
		interaction:reply(paused[guildId] and 'Paused.' or 'Playing again.')

	elseif name == 'stop' then
		local voice = client:getVoiceConnection(guildId)
		if voice then
			voice:close()
		end
		interaction:reply({content = 'Stopped.', ephemeral = true})

	end

end)

client:run(assert(os.getenv('DISCORD_TOKEN'), 'Set DISCORD_TOKEN to your bot token'))
