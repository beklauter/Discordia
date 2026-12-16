--[=[
@c Clock x Emitter
@d Emits an event when a part of the date changes, checked every second: `sec`, `min`, `hour`, `day`, `month`, `year`, `wday`, `yday` and `isdst`. Each event gets the `os.date('*t')` table.
]=]

local helpers = require('../helpers')
local class = require('../class')
local Emitter = require('./Emitter')

local Clock = class('Clock', Emitter)

function Clock:__init()
	Emitter.__init(self)
	self._interval = nil
end

--[=[
@m start
@op utc boolean Use UTC instead of local time.
@d Starts the clock.
]=]
function Clock:start(utc)
	if self._interval then return end
	local fmt = utc and '!*t' or '*t'
	local prev = os.date(fmt)
	self._interval = helpers.setInterval(1000, function()
		local now = os.date(fmt) ---@cast now osdate
		for k, v in pairs(now) do
			if v ~= prev[k] then
				self:emit(k, now)
			end
		end
		prev = now
	end)
end

--[=[
@m stop
@d Stops the clock.
]=]
function Clock:stop()
	if not self._interval then return end
	helpers.clearTimer(self._interval)
	self._interval = nil
end

return Clock