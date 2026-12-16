--[=[
@c Iterable<T>
@d A read-only list of objects. `pairs` gives each object by its ID, `ipairs` and `#` work like on an array.
]=]

local class = require('../class')
local typing = require('../typing')

local checkType, checkCallable = typing.checkType, typing.checkCallable

local Iterable = class('Iterable')

function Iterable:__init(arr, key)
	self._arr = arr and checkType('table', arr) or {}
	self._key = key and checkType('string', key) or nil
end

function Iterable:__len()
	return #self._arr
end

function Iterable:__pairs()
	local k = self._key
	if k then
		local i = 0
		local arr = self._arr
		return function()
			i = i + 1
			local v = arr[i]
			if v then
				return v[k], v
			end
		end
	else
		return self:__ipairs()
	end
end

function Iterable:__ipairs()
	local i = 0
	local arr = self._arr
	return function()
		i = i + 1
		local v = arr[i]
		if v then
			return i, v
		end
	end
end

--[=[
@m get
@p key string|integer
@r T?
@d Returns the object with this ID, or at this index for a number.
]=]
function Iterable:get(k)
	local t = type(k)
	if t == 'string' then
		if not self._key then
			return error('key must be a number')
		end
		for _, v in ipairs(self._arr) do
			if v[self._key] == k then
				return v
			end
		end
	elseif t == 'number' then
		return self._arr[k]
	else
		return error('key must be a string or number')
	end
end

--[=[
@m sort
@p sorter function
@d Sorts the list in place, like `table.sort`.
]=]
function Iterable:sort(sorter)
	return table.sort(self._arr, checkType('function', sorter))
end

--[=[
@m iter
@r function
@d Returns an iterator over the objects, for `for obj in iterable:iter() do`.
]=]
function Iterable:iter()
	local i = 0
	local arr = self._arr
	return function()
		i = i + 1
		return arr[i]
	end
end

--[=[
@m filter
@p fn function
@r Iterable<T>
@d Returns a new Iterable with the objects for which `fn` returns true.
]=]
function Iterable:filter(fn)
	checkCallable(fn)
	local new = {}
	for _, v in ipairs(self._arr) do
		if fn(v) then
			table.insert(new, v)
		end
	end
	return Iterable(new, self._key)
end

--[=[
@m count
@p fn function
@r integer
@d Returns how many objects `fn` returns true for.
]=]
function Iterable:count(fn)
	checkCallable(fn)
	local n = 0
	for _, v in ipairs(self._arr) do
		if fn(v) then
			n = n + 1
		end
	end
	return n
end

--[=[
@m find
@p fn function
@r T?
@d Returns the first object for which `fn` returns true.
]=]
function Iterable:find(fn)
	checkCallable(fn)
	for _, v in ipairs(self._arr) do
		if fn(v) then
			return v
		end
	end
end

--[=[
@m forEach
@p fn function
@d Calls `fn` with every object.
]=]
function Iterable:forEach(fn)
	checkCallable(fn)
	for _, v in ipairs(self._arr) do
		fn(v)
	end
end

--[=[
@m toArray
@r T[]
@d Returns the objects as a new array.
]=]
function Iterable:toArray()
	local ret = {}
	for _, v in ipairs(self._arr) do
		table.insert(ret, v)
	end
	return ret
end

--[=[
@m toTable
@r table
@d Returns the objects as a new table by ID.
]=]
function Iterable:toTable()
	if self._key then
		local ret = {}
		for _, v in ipairs(self._arr) do
			ret[v[self._key]] = v
		end
		return ret
	else
		return self:toArray()
	end
end

--[=[
@m random
@r T?
@d Returns a random object.
]=]
function Iterable:random()
	return self._arr[math.random(#self._arr)]
end

--[=[
@m copy
@r Iterable<T>
@d Returns a copy of the list.
]=]
function Iterable:copy()
	return Iterable(self:toArray(), self._key)
end

--[=[
@m select
@p ... string
@r table[]
@d Returns a row for every object with the values of these properties, like `members:select('id', 'name')`.
]=]
function Iterable:select(...)
	local rows = {}
	local keys, n = {...}, select('#', ...)
	for _, v in ipairs(self._arr) do
		local row = {}
		for i = 1, n do
			row[i] = v[keys[i]]
		end
		table.insert(rows, row)
	end
	return rows
end

return Iterable