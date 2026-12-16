--[=[
@c Date
@op s integer Seconds since 1970.
@op us integer Extra microseconds.
@d A point in time with microsecond precision. Without arguments, it is now. Supports adding and subtracting a Time, subtracting a Date, and comparisons.
]=]

local uv = require('uv')
local class = require('../class')
local enums = require('../enums')
local typing = require('../typing')
local constants = require('../constants')

local Time = require('./Time')

local isInstance = class.isInstance
local checkInteger, checkType = typing.checkInteger, typing.checkType
local checkSnowflake = typing.checkSnowflake

local MS_PER_S = constants.MS_PER_S
local US_PER_MS = constants.US_PER_MS
local US_PER_S = US_PER_MS * MS_PER_S
local DISCORD_EPOCH = constants.DISCORD_EPOCH

local function offset()
	local utc = os.date('!*t') ---@cast utc osdate
	return os.difftime(os.time(), os.time(utc))
end

local function decompose(a, b, c)
	return math.modf(a / b), math.fmod(a, b) * c
end

local function normalize(x, y, z)
	local a, b = decompose(x, 1, z)
	local c, d = decompose(y, z, 1)
	return a + c, b + d
end

local properties = { -- name, pattern, default
	date = {
		{'year', '(%d%d%d%d)', 1970},
		{'month', '%d%d%d%d%-(%d%d)', 1},
		{'day', '%d%d%d%d%-%d%d%-(%d%d)', 1},
	},
	time = {
		{'hour', '(%d%d)', 0},
		{'min', '%d%d:(%d%d)', 0},
		{'sec', '%d%d:%d%d:(%d%d)', 0},
		{'usec', '%d%d:%d%d:%d%d.(%d%d%d%d%d%d)', 0},
	},
}

local function toTime(tbl, utc)
	local new = {}
	for _, v in ipairs(properties.date) do
		new[v[1]] = math.floor(tbl[v[1]] or v[3])
	end
	for _, v in ipairs(properties.time) do
		new[v[1]] = math.floor(tbl[v[1]] or v[3])
	end
	if utc then
		new.isdst = false
	end
	local sec = os.time(new)
	if not sec then
		return error('date could not be converted to time')
	end
	if utc then
		sec = sec + offset()
	end
	return sec, new.usec
end

local function toDate(fmt, t)
	local d = os.date(fmt, t)
	if not d then
		return error('time could not be converted to date')
	end
	return d
end

local Date = class('Date')

local function checkDateValue(obj)
	if isInstance(obj, Date) then
		return obj:toMicroseconds()
	end
	return error('cannot perform operation')
end

function Date:__init(s, us)
	if s or us then
		s = s and checkInteger(s, 10, 0) or 0
		us = us and checkInteger(us, 10, 0) or 0
	else
		s, us = uv.gettimeofday()
	end
	self._s, self._us = s, us
end

function Date:__eq(other)
	return checkDateValue(self) == checkDateValue(other)
end

function Date:__lt(other)
	return checkDateValue(self) < checkDateValue(other)
end

function Date:__le(other)
	return checkDateValue(self) <= checkDateValue(other)
end

function Date:__add(other)
	if isInstance(other, Time) then
		local n = self:toMicroseconds() + other:toMicroseconds()
		if n >= 0 and n % 1 == 0 then
			return Date.fromMicroseconds(n)
		end
	end
	return error('cannot perform operation')
end

function Date:__sub(other)
	if isInstance(other, Date) then
		return Time.fromMicroseconds(self:toMicroseconds() - other:toMicroseconds())
	elseif isInstance(other, Time) then
		local n = self:toMicroseconds() - other:toMicroseconds()
		if n >= 0 and n % 1 == 0 then
			return Date.fromMicroseconds(n)
		end
	end
	return error('cannot perform operation')
end

function Date.__mod()
	return error('cannot perform operation')
end

function Date.__mul()
	return error('cannot perform operation')
end

function Date.__div()
	return error('cannot perform operation')
end

local function parseString(patterns, tbl, str)
	local valid = false
	for _, v in ipairs(patterns) do
		local i, j, n = str:find(v[2])
		tbl[v[1]] = n or v[3]
		if i == 1 and j == #str then
			valid = true
			break
		end
	end
	if not valid then
		error('invalid ISO 8601 string', 3)
	end
	return tbl
end

--[=[
@m fromISO
@t static
@p str string
@r Date
@d Creates a date from an ISO 8601 timestamp, like the ones Discord sends.
]=]
function Date.fromISO(str)

	str = checkType('string', str)
	local tbl = {isdst = false}

	local d, t = str:match('(.*)T(.*)')
	parseString(properties.date, tbl, d or str)

	if t then
		local s, z, o = t:match('(.*)([Z%+%-])(.*)')
		if s and z and o then
			parseString(properties.time, tbl, s)
			if z ~= 'Z' and o ~= '00:00' then
				if z == '+' then
					for k, v in pairs(parseString(properties.time, {}, o)) do
						tbl[k] = tbl[k] - v
					end
				elseif z == '-' then
					for k, v in pairs(parseString(properties.time, {}, o)) do
						tbl[k] = tbl[k] + v
					end
				end
			end
		else
			parseString(properties.time, tbl, t)
		end
	end

	return Date.fromTableUTC(tbl)

end

--[=[
@m fromSnowflake
@t static
@p id string
@r Date
@d Creates a date from the time inside a Discord ID.
]=]
function Date.fromSnowflake(id)
	return Date.fromMilliseconds(math.floor(checkSnowflake(id) / 2^22) + DISCORD_EPOCH)
end

--[=[
@m fromTable
@t static
@p tbl table
@r Date
@d Creates a date from an `os.date('*t')` table in local time.
]=]
function Date.fromTable(tbl)
	return Date(toTime(checkType('table', tbl)))
end

--[=[
@m fromTableUTC
@t static
@p tbl table
@r Date
@d Creates a date from an `os.date('!*t')` table in UTC.
]=]
function Date.fromTableUTC(tbl)
	return Date(toTime(checkType('table', tbl), true))
end

--[=[
@m fromSeconds
@t static
@p s integer
@r Date
@d Creates a date from seconds since 1970.
]=]
function Date.fromSeconds(s)
	return Date(checkInteger(s, 10, 0))
end

--[=[
@m fromMilliseconds
@t static
@p ms integer
@r Date
@d Creates a date from milliseconds since 1970.
]=]
function Date.fromMilliseconds(ms)
	return Date(0, checkInteger(ms, 10, 0) * US_PER_MS)
end

--[=[
@m fromMicroseconds
@t static
@p us integer
@r Date
@d Creates a date from microseconds since 1970.
]=]
function Date.fromMicroseconds(us)
	return Date(0, checkInteger(us, 10, 0))
end

--[=[
@m toISO
@r string
@d Returns the date as an ISO 8601 timestamp in UTC, like `2026-01-01T12:00:00Z`. Discord accepts it for embed timestamps and other dates.
]=]
function Date:toISO()
	local s, us = self:toParts()
	if us > 0 then
		return toDate('!%FT%T', s) .. string.format('.%06iZ', us)
	else
		return toDate('!%FT%TZ', s)
	end
end

--[=[
@m toSnowflake
@r string
@d Returns the smallest Discord ID of this time, useful for `before` and `after` queries.
]=]
function Date:toSnowflake()
	return string.format('%i', (self:toMilliseconds() - DISCORD_EPOCH) * 2^22)
end

--[=[
@m toTable
@r table
@d Returns the date as an `os.date('*t')` table in local time, with `usec`.
]=]
function Date:toTable()
	local sec, usec = self:toParts()
	local tbl = toDate('*t', sec)
	tbl.usec = usec ---@diagnostic disable-line:inject-field
	return tbl
end

--[=[
@m toTableUTC
@r table
@d Returns the date as an `os.date('!*t')` table in UTC, with `usec`.
]=]
function Date:toTableUTC()
	local sec, usec = self:toParts()
	local tbl = toDate('!*t', sec)
	tbl.usec = usec ---@diagnostic disable-line:inject-field
	return tbl
end

--[=[
@m toString
@op format string
@r string
@d Formats the date with `os.date`.
]=]
function Date:toString(fmt)
	return toDate(fmt, self:toSeconds())
end

--[=[
@m toSeconds
@r number
@d Returns the seconds since 1970.
]=]
function Date:toSeconds()
	return self._s + self._us / US_PER_S
end

--[=[
@m toMilliseconds
@r number
@d Returns the milliseconds since 1970.
]=]
function Date:toMilliseconds()
	return self._s * MS_PER_S + self._us / US_PER_MS
end

--[=[
@m toMicroseconds
@r number
@d Returns the microseconds since 1970.
]=]
function Date:toMicroseconds()
	return self._s * US_PER_S + self._us
end

--[=[
@m toParts
@r integer
@r integer
@d Returns the whole seconds and the extra microseconds.
]=]
function Date:toParts()
	return normalize(self._s, self._us, US_PER_S)
end

--[=[
@m toMention
@op style string A key of `enums.timestampStyle`, like `relativeTime`.
@r string
@d Returns a Discord timestamp that shows in each user's time zone, like `<t:1700000000:R>`.
]=]
function Date:toMention(style)
	local t = math.floor(self:toSeconds())
	if style then
		return string.format('<t:%s:%s>', t, enums.timestampStyle(style))
	else
		return string.format('<t:%s>', t)
	end
end

return Date