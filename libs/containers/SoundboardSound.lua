--[=[
@c SoundboardSound x Container
@d A soundboard sound of a guild, or a default sound.
]=]

local Container = require('./Container')
local class = require('../class')
local constants = require('../constants')

local SoundboardSound, get = class('SoundboardSound', Container)

Container._fields(get, {'guild_id', 'name', 'volume', 'emoji_id', 'emoji_name', 'available'})

--[=[@p guildId string? The ID of the guild. `nil` for default sounds.]=]
--[=[@p name string The sound's name.]=]
--[=[@p volume number The volume, from 0 to 1.]=]
--[=[@p emojiId string? The ID of its custom emoji.]=]
--[=[@p emojiName string? Its unicode emoji.]=]
--[=[@p available boolean Whether it can be used, false when boosts ran out.]=]

function SoundboardSound:__init(data, client)
	Container.__init(self, data, client)
	if data.user then
		self._user = client:_newUser(data.user)
	end
end

--[=[@p id string The ID of the sound.]=]
function get:id()
	return self._data.sound_id
end

--[=[@p user User? The user who uploaded it.]=]
function get:user()
	return self._user
end

--[=[@p url string A link to the sound file.]=]
function get:url()
	return string.format('%s/soundboard-sounds/%s', constants.CDN_URL, self.id)
end

--[=[
@m edit
@t http
@p payload table
@op reason string Reason shown in the audit log.
@r SoundboardSound
@d Changes the sound. `payload` takes `name`, `volume`, `emoji_id` and `emoji_name`.
]=]
function SoundboardSound:edit(payload, reason)
	local client = self._client
	return client:_object(SoundboardSound, self.guildId, client._api:updateGuildSoundboardSound(self.guildId, self.id, payload, reason))
end

--[=[
@m delete
@t http
@op reason string Reason shown in the audit log.
@r boolean
@d Deletes the sound.
]=]
function SoundboardSound:delete(reason)
	return self._client:_done(self._client._api:deleteGuildSoundboardSound(self.guildId, self.id, reason))
end

return SoundboardSound
