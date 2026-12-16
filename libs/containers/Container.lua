--[=[
@c Container
@d Base class of every Discord object. Objects never change after they are created: each update creates a new object, and the old one keeps its values.
]=]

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

function Container._fields(getters, names)
	for _, name in ipairs(names) do
		getters[name:gsub('_(%l)', string.upper)] = function(self)
			local v = self._data[name]
			if v ~= null then
				return v
			end
		end
	end
end

function Container._image(path, hash)
	if hash and hash ~= null then
		return string.format('%s/%s/%s.%s', constants.CDN_URL, path, hash, hash:find('^a_') and 'gif' or 'png')
	end
end

--[=[
@m toString
@r string
@d Returns the object's ID. Used by `tostring(object)`.
]=]
function Container:toString()
	return self.id
end

--[=[@p id string The object's ID.]=]
function get:id()
	return self._data.id
end

--[=[@p createdAt Date When the object was created, read from its snowflake ID.]=]
function get:createdAt()
	return Date.fromSnowflake(self.id)
end

--[=[@p client Client The client that created the object.]=]
function get:client()
	return self._client
end

return Container
