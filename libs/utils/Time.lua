--[=[
@c Time
@op value number Microseconds.
@d A duration, stored in microseconds. Supports `+`, `-`, `*`, `/`, `%` and comparisons.
]=]

local class = require('../class')
local typing = require('../typing')
local constants = require('../constants')

local isInstance = class.isInstance
local checkNumber = typing.checkNumber

local US_PER_MS   =               constants.US_PER_MS
local US_PER_S    = US_PER_MS   * constants.MS_PER_S
local US_PER_MIN  = US_PER_S    * constants.S_PER_MIN
local US_PER_HOUR = US_PER_MIN  * constants.MIN_PER_HOUR
local US_PER_DAY  = US_PER_HOUR * constants.HOUR_PER_DAY
local US_PER_WEEK = US_PER_DAY  * constants.DAY_PER_WEEK

local units = {
	{'weeks', US_PER_WEEK},
	{'days', US_PER_DAY},
	{'hours', US_PER_HOUR},
	{'minutes', US_PER_MIN},
	{'seconds', US_PER_S},
	{'milliseconds', US_PER_MS},
	{'microseconds', 1},
}

local function decompose(a, b)
	return math.modf(a / b), math.fmod(a, b)
end

local Time, get = class('Time')

local function checkTimeValue(obj)
	if isInstance(obj, Time) then
		return obj:toMicroseconds()
	end
	return error('cannot perform operation')
end

function Time:__init(value)
	self._value = value and checkNumber(value) or 0
end

function Time:__eq(other)
	return checkTimeValue(self) == checkTimeValue(other)
end

function Time:__lt(other)
	return checkTimeValue(self) < checkTimeValue(other)
end

function Time:__le(other)
	return checkTimeValue(self) <= checkTimeValue(other)
end

function Time:__add(other)
	return Time(checkTimeValue(self) + checkTimeValue(other))
end

function Time:__sub(other)
	return Time(checkTimeValue(self) - checkTimeValue(other))
end

function Time:__mod(other)
	return Time(checkTimeValue(self) % checkTimeValue(other))
end

function Time:__mul(other)
	if tonumber(other) then
		return Time(checkTimeValue(self) * other)
	elseif tonumber(self) then
		return Time(self * checkTimeValue(other))
	else
		return error('cannot perform operation')
	end
end

function Time:__div(other)
	if tonumber(other) then
		return Time(checkTimeValue(self) / other)
	elseif tonumber(self) then
		return error('division not commutative')
	else
		return error('cannot perform operation')
	end
end

--[=[
@m toString
@r string
@d Returns the duration as text, like `1 hour, 5 minutes`.
]=]
function Time:toString()
	local ret = {}
	local v = self._value
	for _, unit in ipairs(units) do
		local n
		n, v = decompose(v, unit[2])
		if n == 1 or n == -1 then
			table.insert(ret, n .. ' ' .. unit[1]:sub(1, -2))
		elseif n ~= 0 then
			table.insert(ret, n .. ' ' .. unit[1])
		end
	end
	return #ret > 0 and table.concat(ret, ', ') or '0 ' .. units[#units][1]
end

--[=[
@m fromWeeks
@t static
@p t number
@r Time
@d Creates a duration from weeks.
]=]
function Time.fromWeeks(t)
	return Time(checkNumber(t) * US_PER_WEEK)
end

--[=[
@m fromDays
@t static
@p t number
@r Time
@d Creates a duration from days.
]=]
function Time.fromDays(t)
	return Time(checkNumber(t) * US_PER_DAY)
end

--[=[
@m fromHours
@t static
@p t number
@r Time
@d Creates a duration from hours.
]=]
function Time.fromHours(t)
	return Time(checkNumber(t) * US_PER_HOUR)
end

--[=[
@m fromMinutes
@t static
@p t number
@r Time
@d Creates a duration from minutes.
]=]
function Time.fromMinutes(t)
	return Time(checkNumber(t) * US_PER_MIN)
end
--[=[
@m fromSeconds
@t static
@p t number
@r Time
@d Creates a duration from seconds.
]=]
function Time.fromSeconds(t)
	return Time(checkNumber(t) * US_PER_S)
end

--[=[
@m fromMilliseconds
@t static
@p t number
@r Time
@d Creates a duration from milliseconds.
]=]
function Time.fromMilliseconds(t)
	return Time(checkNumber(t) * US_PER_MS)
end

--[=[
@m fromMicroseconds
@t static
@p t number
@r Time
@d Creates a duration from microseconds.
]=]
function Time.fromMicroseconds(t)
	return Time(checkNumber(t))
end

--[=[
@m fromTable
@t static
@p t table
@r Time
@d Creates a duration from a table with `weeks`, `days`, `hours`, `minutes`, `seconds`, `milliseconds` and `microseconds`.
]=]
function Time.fromTable(t)
	local n = 0
	for _, v in ipairs(units) do
		local m = t[v[1]]
		if m then
			n = n + checkNumber(m) * v[2]
		end
	end
	return Time(n)
end

--[=[
@m toWeeks
@r number
@d Returns the duration in weeks.
]=]
function Time:toWeeks()
	return self._value / US_PER_WEEK
end

--[=[
@m toDays
@r number
@d Returns the duration in days.
]=]
function Time:toDays()
	return self._value / US_PER_DAY
end

--[=[
@m toHours
@r number
@d Returns the duration in hours.
]=]
function Time:toHours()
	return self._value / US_PER_HOUR
end

--[=[
@m toMinutes
@r number
@d Returns the duration in minutes.
]=]
function Time:toMinutes()
	return self._value / US_PER_MIN
end

--[=[
@m toSeconds
@r number
@d Returns the duration in seconds.
]=]
function Time:toSeconds()
	return self._value / US_PER_S
end

--[=[
@m toMilliseconds
@r number
@d Returns the duration in milliseconds.
]=]
function Time:toMilliseconds()
	return self._value / US_PER_MS
end

--[=[
@m toMicroseconds
@r number
@d Returns the duration in microseconds.
]=]
function Time:toMicroseconds()
	return self._value
end

--[=[
@m toTable
@r table
@d Returns the duration split into `weeks`, `days`, `hours`, `minutes`, `seconds`, `milliseconds` and `microseconds`.
]=]
function Time:toTable()
	local ret = {}
	local v = self._value
	for _, unit in ipairs(units) do
		ret[unit[1]], v = decompose(v, unit[2])
	end
	return ret
end

return Time