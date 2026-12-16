local Container = require('./Container')
local class = require('../class')
local constants = require('../constants')

local SoundboardSound, get = class('SoundboardSound', Container)

Container.fields(get, {'guild_id', 'name', 'volume', 'emoji_id', 'emoji_name', 'available'})

function SoundboardSound:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

function get:id()
	return self._data.sound_id
end

function get:user()
	return self._user
end

function get:url()
	return string.format('%s/soundboard-sounds/%s', constants.CDN_URL, self.id)
end

function SoundboardSound:edit(payload, reason)
	local client = self._client
	return client:_object(SoundboardSound, self.guildId, client._api:updateGuildSoundboardSound(self.guildId, self.id, payload, reason))
end

function SoundboardSound:delete(reason)
	return self._client:_done(self._client._api:deleteGuildSoundboardSound(self.guildId, self.id, reason))
end

return SoundboardSound
