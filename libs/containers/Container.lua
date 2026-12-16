local json = require('json')
local class = require('../class')
local Date = require('../utils/Date')
local constants = require('../constants')

local null = json.null

local Container, get = class('Container')

function Container:__init(data, client)
	self._data = data
	self._client = client
end

function Container.fields(getters, names)
	for _, name in ipairs(names) do
		getters[name:gsub('_(%l)', string.upper)] = function(self)
			local v = self._data[name]
			if v ~= null then
				return v
			end
		end
	end
end

function Container.image(path, hash)
	if hash and hash ~= null then
		return string.format('%s/%s/%s.%s', constants.CDN_URL, path, hash, hash:find('^a_') and 'gif' or 'png')
	end
end

function Container:toString()
	return self.id
end

function get:id()
	return self._data.id
end

function get:createdAt()
	return Date.fromSnowflake(self.id)
end

function get:client()
	return self._client
end

return Container
