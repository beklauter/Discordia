--[=[
@c VoiceChannelEffect x Container
@d An emoji reaction or soundboard sound someone sent in a voice channel. It has no ID of its own.
]=]

local Container = require('./Container')
local class = require('../class')

local VoiceChannelEffect, get = class('VoiceChannelEffect', Container)

Container._fields(get, {'guild_id', 'channel_id', 'user_id', 'emoji', 'animation_type', 'animation_id', 'sound_id', 'sound_volume'})

--[=[@p guildId string The ID of the guild.]=]
--[=[@p channelId string The ID of the voice channel.]=]
--[=[@p userId string The ID of the user who sent it.]=]
--[=[@p emoji table? The raw emoji.]=]
--[=[@p animationType integer? 0 premium, 1 basic.]=]
--[=[@p animationId integer? The ID of the animation.]=]
--[=[@p soundId string|integer? The ID of the soundboard sound.]=]
--[=[@p soundVolume number? The volume of the sound, from 0 to 1.]=]

return VoiceChannelEffect
