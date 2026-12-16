local Container = require('./Container')
local class = require('../class')
local constants = require('../constants')

local User, get = class('User', Container)

Container.fields(get, {'username', 'global_name', 'discriminator', 'avatar', 'banner', 'accent_color', 'bot', 'system'})

function get:name()
	return self.globalName or self.username
end

function get:avatarURL()
	local url = Container.image('avatars/' .. self.id, self.avatar)
	if url then return url end
	local index
	if self.discriminator and self.discriminator ~= '0' then
		index = tonumber(self.discriminator) % 5
	else
		local r = 0
		for digit in self.id:gmatch('%d') do
			r = (r * 10 + digit) % 25165824
		end
		index = math.floor(r / 4194304)
	end
	return string.format('%s/embed/avatars/%i.png', constants.CDN_URL, index)
end

function User:send(payload, files)
	local client = self._client
	local id, err = client:_dmChannel(self.id)
	if not id then return nil, err end
	return client:_message(client._api:createMessage(id, client:_payload(payload), files))
end

function get:mention()
	return '<@' .. self.id .. '>'
end

return User
