--[=[
@c Permissions x BitArray
@op value integer|string|table A permission bit field, like `role.permissions`.
@d A set of Discord permissions. Permissions are given by name, like `'sendMessages'`, or by value of `enums.permission`.
]=]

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

--[=[
@m all
@t static
@r Permissions
@d Returns a set with every permission.
]=]
function Permissions.all()
	local all = Permissions()
	for _, value in pairs(enums.permission) do
		all:enable(value)
	end
	return all
end

--[=[
@m has
@p ... string|integer
@r boolean
@d Returns whether every given permission is set.
]=]
function Permissions:has(...)
	for i = 1, select('#', ...) do
		if not BitArray.has(self, bit((select(i, ...)))) then
			return false
		end
	end
	return true
end

--[=[
@m enable
@p ... string|integer
@d Sets the given permissions.
]=]
function Permissions:enable(...)
	for i = 1, select('#', ...) do
		BitArray.enable(self, bit((select(i, ...))))
	end
end

--[=[
@m disable
@p ... string|integer
@d Clears the given permissions.
]=]
function Permissions:disable(...)
	for i = 1, select('#', ...) do
		BitArray.disable(self, bit((select(i, ...))))
	end
end

--[=[
@m toArray
@r string[]
@d Returns the names of the set permissions, sorted.
]=]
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
