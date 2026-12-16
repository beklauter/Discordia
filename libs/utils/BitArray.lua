--[=[
@c BitArray
@op value integer|string|table A number, a number as a string, a list of bit positions, or another BitArray.
@op base integer The base of a string value, 2 to 36.
@d A bit field of any size. Bits are counted from 1.
]=]

local class = require('../class')
local typing = require('../typing')

local Digits = require('./Digits')

local function checkBase(base)
	return typing.checkInteger(base, 10, 2, 36)
end

local function checkBit(bit)
	return typing.checkInteger(bit, 10, 1)
end

local BitArray = class('BitArray')

local function checkDigits(obj, inputBase, makeCopy)

	local t = type(obj)

	if t == 'number' then

		local n = typing.checkInteger(obj, inputBase, 0)
		return Digits.fromNumber(n, 2)

	elseif t == 'string' then

		typing.checkInteger(obj, inputBase, 0)
		return Digits.fromString(obj, inputBase, 2)

	elseif t == 'table' then

		if inputBase then
			error('do not provide a base with a table')
		end

		if class.isInstance(obj, BitArray) then
			return makeCopy and obj._digits:copy() or obj._digits
		elseif Digits.isInstance(obj) then
			return makeCopy and obj:copy() or obj
		else
			local max = 0
			local digits = Digits(2)
			for _, v in pairs(obj) do
				local n = checkBit(v)
				digits[n] = 1
				if n > max then
					max = n
				end
			end
			digits:fill(max)
			return digits
		end

	elseif t == 'nil' then

		return Digits(2)

	end

	error('invalid number format: ' .. tostring(obj))

end

function BitArray:__init(obj, inputBase)
	inputBase = inputBase and checkBase(inputBase)
	self._digits = checkDigits(obj, inputBase, true)
end

--[=[
@m toString
@op base integer
@op length integer Pad with zeros to this length.
@r string
@d Returns the bits as a number in a base, default 2.
]=]
function BitArray:toString(outputBase, len)
	outputBase = outputBase and checkBase(outputBase) or 2
	len = len and typing.checkInteger(len, 10, 1)
	return self._digits:toString(outputBase, len)
end

--[=[
@m toBin
@op length integer
@r string
@d Returns the bits in base 2.
]=]
function BitArray:toBin(len)
	return self:toString(2, len)
end

--[=[
@m toOct
@op length integer
@r string
@d Returns the bits in base 8.
]=]
function BitArray:toOct(len)
	return self:toString(8, len)
end

--[=[
@m toDec
@op length integer
@r string
@d Returns the bits in base 10, the format Discord uses for permissions.
]=]
function BitArray:toDec(len)
	return self:toString(10, len)
end

--[=[
@m toHex
@op length integer
@r string
@d Returns the bits in base 16.
]=]
function BitArray:toHex(len)
	return self:toString(16, len)
end

--[=[
@m toNumber
@r number
@d Returns the bits as a Lua number. Large values lose precision.
]=]
function BitArray:toNumber()
	return self._digits:toNumber()
end

--[=[
@m toTable
@p filter table
@r table
@d Returns a table with the same keys as `filter`, where each value is whether that bit is set.
]=]
function BitArray:toTable(filter)
	local tbl = {}
	for k, v in pairs(typing.checkType('table', filter)) do
		tbl[k] = self:has(v)
	end
	return tbl
end

--[=[
@m copy
@r BitArray
@d Returns a copy.
]=]
function BitArray:copy()
	return BitArray(self)
end

function BitArray:__eq(other)
	local a = checkDigits(self)
	local b = checkDigits(other)
	local n, m = #a, #b
	if n ~= m then
		return false
	end
	for i = n, 1, -1 do
		if a[i] ~= b[i] then
			return false
		end
	end
	return true
end

--[=[
@m has
@p n integer
@r boolean
@d Returns whether a bit is set.
]=]
function BitArray:has(n)
	n = checkBit(n)
	return self._digits[n] == 1
end

--[=[
@m enable
@p n integer
@d Sets a bit.
]=]
function BitArray:enable(n)
	n = checkBit(n)
	self._digits:fill(n - 1)
	self._digits[n] = 1
end

--[=[
@m disable
@p n integer
@d Clears a bit.
]=]
function BitArray:disable(n)
	n = checkBit(n)
	self._digits[n] = 0
	self._digits:trim()
end

--[=[
@m toggle
@p n integer
@d Flips a bit.
]=]
function BitArray:toggle(n)
	n = checkBit(n)
	self._digits[n] = self._digits[n] == 0 and 1 or 0
	self._digits:trim()
end

--[=[
@m union
@p other BitArray|integer|string
@r BitArray
@d Returns the bits set in either.
]=]
function BitArray:union(other)
	local a = checkDigits(self)
	local b = checkDigits(other)
	local c = a:bitop(b, 'OR')
	return BitArray(c)
end

--[=[
@m intersection
@p other BitArray|integer|string
@r BitArray
@d Returns the bits set in both.
]=]
function BitArray:intersection(other)
	local a = checkDigits(self)
	local b = checkDigits(other)
	local c = a:bitop(b, 'AND')
	return BitArray(c)
end

--[=[
@m difference
@p other BitArray|integer|string
@r BitArray
@d Returns the bits set here but not in `other`.
]=]
function BitArray:difference(other)
	local a = checkDigits(self)
	local b = checkDigits(other)
	local c = Digits(2)
	for i in ipairs(a) do
		c[i] = b[i] == 0 and 1 or 0
	end
	c = a:bitop(c, 'AND')
	return BitArray(c)
end

--[=[
@m symmetricDifference
@p other BitArray|integer|string
@r BitArray
@d Returns the bits set in exactly one of them.
]=]
function BitArray:symmetricDifference(other)
	local a = checkDigits(self)
	local b = checkDigits(other)
	local c = a:bitop(b, 'XOR')
	return BitArray(c)
end

return BitArray