local BitArray = require('./BitArray')
local class = require('../class')
local enums = require('../enums')

local Permissions = class('Permissions', BitArray)

local function bit(permission)
	local _, n = math.frexp(enums.permission(permission))
	return n
end

function Permissions:__init(value)
	BitArray.__init(self, value, type(value) == 'string' and 10 or nil)
end

function Permissions.all()
	local all = Permissions()
	for _, value in pairs(enums.permission) do
		all:enable(value)
	end
	return all
end

function Permissions:has(...)
	for i = 1, select('#', ...) do
		if not BitArray.has(self, bit((select(i, ...)))) then
			return false
		end
	end
	return true
end

function Permissions:enable(...)
	for i = 1, select('#', ...) do
		BitArray.enable(self, bit((select(i, ...))))
	end
end

function Permissions:disable(...)
	for i = 1, select('#', ...) do
		BitArray.disable(self, bit((select(i, ...))))
	end
end

function Permissions:toArray()
	local names = {}
	for name, value in pairs(enums.permission) do
		if self:has(value) then
			table.insert(names, name)
		end
	end
	table.sort(names)
	return names
end

return Permissions
