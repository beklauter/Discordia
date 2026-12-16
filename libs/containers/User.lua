local Container = require('./Container')
local class = require('../class')

local User, get = class('User', Container)

Container.fields(get, {'username', 'global_name', 'discriminator', 'avatar', 'banner', 'accent_color', 'bot', 'system'})

function get:name()
	return self.globalName or self.username
end

function get:mention()
	return '<@' .. self.id .. '>'
end

return User
