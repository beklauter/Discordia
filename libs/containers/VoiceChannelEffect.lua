local Container = require('./Container')
local class = require('../class')

local VoiceChannelEffect, get = class('VoiceChannelEffect', Container)

Container.fields(get, {'guild_id', 'channel_id', 'user_id', 'emoji', 'animation_type', 'animation_id', 'sound_id', 'sound_volume'})

return VoiceChannelEffect
