local fs = require('fs')
local docs = require('../tools/docs')

local root = module.dir .. '/../libs'
local parsed = docs.parse(root)
local problems = {}

local function problem(...)
	table.insert(problems, string.format(...))
end

local INTERNAL = {API = true, Shard = true}
local PRIMITIVES = {string = true, integer = true, number = true, boolean = true, table = true, ['function'] = true, ['nil'] = true, any = true, thread = true, userdata = true, T = true, fun = true}

local function checkType(where, t)
	for name in t:gmatch('[%a_][%w_]*') do
		if not PRIMITIVES[name] and not parsed.classes[name] and name ~= 'API' then
			problem('%s: unknown type %s', where, name)
		end
	end
end

local found = {}
for _, dir in ipairs({'client', 'containers', 'utils', 'voice'}) do
	for _, file in ipairs(fs.readdirSync(root .. '/' .. dir)) do
		local cls = file:match('%.lua$') and require('../libs/' .. dir .. '/' .. file:sub(1, -5))
		if type(cls) == 'table' and rawget(cls, '__getter') and not INTERNAL[cls.__name] then
			local name = cls.__name
			found[name] = true
			local doc = parsed.classes[name]
			if not doc then
				problem('%s: no class block', name)
			else
				local base = getmetatable(cls).__index
				if (base and base.__name) ~= doc.base then
					problem('%s: base is %s, docs say %s', name, tostring(base and base.__name), tostring(doc.base))
				end
				local props, methods = {}, {}
				for _, p in ipairs(doc.properties) do
					if props[p.name] then problem('%s.%s: documented twice', name, p.name) end
					props[p.name] = true
					if not rawget(cls.__getter, p.name) then problem('%s.%s: documented property does not exist', name, p.name) end
					checkType(name .. '.' .. p.name, p.type)
				end
				for _, m in ipairs(doc.methods) do
					if methods[m.name] then problem('%s:%s: documented twice', name, m.name) end
					methods[m.name] = true
					if type(rawget(cls, m.name)) ~= 'function' then problem('%s:%s: documented method does not exist', name, m.name) end
					for _, p in ipairs(m.params) do checkType(name .. ':' .. m.name, p.type) end
					for _, r in ipairs(m.returns) do checkType(name .. ':' .. m.name, r.type) end
				end
				for _, p in ipairs(doc.params) do checkType(name, p.type) end
				for k in pairs(cls.__getter) do
					if not props[k] then problem('%s.%s: property not documented', name, k) end
				end
				for k, v in pairs(cls) do
					if type(v) == 'function' and not k:match('^_') and not methods[k] then
						problem('%s:%s: method not documented', name, k)
					end
				end
			end
		end
	end
end

for name in pairs(parsed.classes) do
	if not found[name] then
		problem('%s: class block for a class that does not exist', name)
	end
end

local emitted = {}
local function scan(dir)
	for name, kind in fs.scandirSync(dir) do
		local path = dir .. '/' .. name
		if kind == 'directory' then
			scan(path)
		elseif name:match('%.lua$') and name ~= 'Clock.lua' then
			for event in assert(fs.readFileSync(path)):gmatch("emit%('(%w+)'") do
				emitted[event] = true
			end
		end
	end
end
scan(root)

local documented = {}
for _, e in ipairs(parsed.events) do
	if documented[e.name] then problem('event %s: documented twice', e.name) end
	documented[e.name] = true
	if not emitted[e.name] then problem('event %s: documented but never emitted', e.name) end
	for _, p in ipairs(e.params) do checkType('event ' .. e.name, p.type) end
end
for name in pairs(emitted) do
	if not documented[name] then problem('event %s: not documented', name) end
end

if #problems > 0 then
	table.sort(problems)
	error(#problems .. ' documentation problems:\n' .. table.concat(problems, '\n'))
end
