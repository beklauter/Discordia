local discordia = require('discordia')
local enums = discordia.enums
local optionType = enums.applicationCommandOptionType

local client = discordia.Client()

local function permission(name)
	local permissions = discordia.Permissions()
	permissions:enable(name)
	return permissions:toDec()
end

local function userOption(description)
	return {type = optionType.user, name = 'user', description = description, required = true}
end

local REASON = {type = optionType.string, name = 'reason', description = 'Shown in the audit log', max_length = 400}
local GUILD = {enums.interactionContextType.guild}

client:on('ready', function()
	local commands, err = client:setCommands({
		{name = 'kick', description = 'Kicks a member', contexts = GUILD, default_member_permissions = permission('kickMembers'),
			options = {userOption('Who to kick'), REASON}},
		{name = 'ban', description = 'Bans a user', contexts = GUILD, default_member_permissions = permission('banMembers'),
			options = {userOption('Who to ban'), REASON,
				{type = optionType.integer, name = 'delete_days', description = 'Delete their messages of the last days', min_value = 0, max_value = 7}}},
		{name = 'timeout', description = 'Times out a member', contexts = GUILD, default_member_permissions = permission('moderateMembers'),
			options = {userOption('Who to time out'),
				{type = optionType.integer, name = 'minutes', description = 'How long', required = true, min_value = 1, max_value = 40320},
				REASON}},
		{name = 'purge', description = 'Deletes recent messages', contexts = GUILD, default_member_permissions = permission('manageMessages'),
			options = {{type = optionType.integer, name = 'amount', description = 'How many', required = true, min_value = 1, max_value = 100}}},
	})
	if not commands then
		client:log('error', 'Could not register commands: %s', err)
	end
end)

local function done(interaction, ok, err, text)
	if ok then
		interaction:reply({content = text, ephemeral = true})
	else
		interaction:reply({content = 'That did not work: ' .. err, ephemeral = true})
	end
end

client:on('interactionCreate', function(interaction)

	local name, options = interaction.commandName, interaction.options
	local guild = client:getGuild(interaction.guildId)
	if not guild then return end
	local reason = options.reason or ('By ' .. interaction.user.username)

	if name == 'kick' then
		local ok, err = guild:kickUser(options.user, reason)
		done(interaction, ok, err, 'Kicked <@' .. options.user .. '>.')

	elseif name == 'ban' then
		local ok, err = guild:banUser(options.user, reason, (options.delete_days or 0) * 86400)
		done(interaction, ok, err, 'Banned <@' .. options.user .. '>.')

	elseif name == 'timeout' then
		local member, err = guild:getMember(options.user)
		if not member then
			return done(interaction, nil, err)
		end
		local ok
		ok, err = member:timeout(options.minutes * 60, reason)
		done(interaction, ok, err, member.mention .. ' is timed out for ' .. options.minutes .. ' minutes.')

	elseif name == 'purge' then
		local channel = client:getChannel(interaction.channelId)
		if not channel then return end
		local messages, err = channel:getMessages({limit = options.amount})
		if not messages then
			return done(interaction, nil, err)
		end
		local limit = discordia.Date() - discordia.Time.fromDays(14)
		local recent = messages:filter(function(message) return message.createdAt > limit end):toArray()
		local ok
		if #recent == 0 then
			ok, err = nil, 'No messages younger than two weeks'
		elseif #recent == 1 then
			ok, err = recent[1]:delete(reason)
		else
			local ids = {}
			for i, message in ipairs(recent) do
				ids[i] = message.id
			end
			ok, err = channel:bulkDelete(ids, reason)
		end
		done(interaction, ok, err, string.format('Deleted %i message%s.', #recent, #recent == 1 and '' or 's'))

	end

end)

client:run(assert(os.getenv('DISCORD_TOKEN'), 'Set DISCORD_TOKEN to your bot token'))
