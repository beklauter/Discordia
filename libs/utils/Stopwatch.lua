--[=[
@c Stopwatch
@op stopped boolean Create it stopped.
@d Measures elapsed time with a high-resolution clock. It starts running when it is created.
]=]

local uv = require('uv')
local class = require('../class')
local constants = require('../constants')
local Time = require('./Time')

local NS_PER_US = constants.NS_PER_US

local Stopwatch = class('Stopwatch')

function Stopwatch:__init(stopped)
	local t = uv.hrtime()
	self._initial = t
	self._final = stopped and t or nil
end

--[=[
@m toString
@r string
@d Returns the elapsed time as text.
]=]
function Stopwatch:toString()
	return self:getTime():toString()
end

--[=[
@m getTime
@r Time
@d Returns the elapsed time.
]=]
function Stopwatch:getTime()
	local ns = (self._final or uv.hrtime()) - self._initial
	return Time.fromMicroseconds(ns / NS_PER_US)
end

--[=[
@m start
@d Continues a stopped stopwatch.
]=]
function Stopwatch:start()
	if not self._final then return end
	self._initial = self._initial + uv.hrtime() - self._final
	self._final = nil
end

--[=[
@m stop
@d Stops the stopwatch.
]=]
function Stopwatch:stop()
	if self._final then return end
	self._final = uv.hrtime()
end

--[=[
@m reset
@d Sets the elapsed time to zero.
]=]
function Stopwatch:reset()
	self._initial = self._final or uv.hrtime()
end

return Stopwatch