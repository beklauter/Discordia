local fs = require('fs')
local docs = require('./docs')

local f = string.format
local insert, concat, sort = table.insert, table.concat, table.sort

local root = module.dir .. '/..'
local parsed = docs.parse(root .. '/libs')
local classes, order, events = parsed.classes, parsed.order, parsed.events

local GROUPS = {
	{'client', 'Client'},
	{'containers', 'Discord objects'},
	{'voice', 'Voice'},
	{'utils', 'Utilities'},
}

local TAGS = {
	{'http', 'Makes a REST request. Returns `nil` and an error message when the request fails.'},
	{'ws', 'Sends a gateway message.'},
	{'mem', 'Reads the cache only, never makes a request.'},
}
local OPTIONAL = {body = true, query = true, files = true, reason = true}

local endpoints = {}
local api = assert(fs.readFileSync(root .. '/libs/client/API.lua'))
for name, params, method, route in api:gmatch('function API:(%w+)%(([^)]*)%) return self:request {%s*method = "(%u+)",%s*route = "([^"]+)"') do
	local list = {}
	for p in params:gmatch('[%w_]+') do insert(list, p) end
	insert(endpoints, {name = name, params = list, method = method, route = route})
end

local exports = {}
for name, path in assert(fs.readFileSync(root .. '/init.lua')):gmatch("(%w+) = require%('%./libs/[%w/]*/(%w+)'%)") do
	if classes[path] then
		exports[path] = name
	end
end

local check = args[2] == '--check'
local stale, written = {}, {}

local function write(path, text)
	written[path] = true
	if check then
		if fs.readFileSync(root .. '/' .. path) ~= text then
			insert(stale, path)
		end
	else
		assert(fs.writeFileSync(root .. '/' .. path, text))
	end
end

local function luaType(t)
	t = t:gsub('[%a_][%w_]*', function(name)
		if classes[name] or name == 'API' then
			return 'discordia.' .. name
		end
	end)
	return t
end

local function nilable(t)
	if t == 'boolean' or t:find('?', 1, true) or t:find('nil', 1, true) then
		return t
	end
	return t .. '?'
end

local function paramList(params)
	local names = {}
	for _, p in ipairs(params) do
		insert(names, p.optional and p.name .. '?' or p.name)
	end
	return concat(names, ', ')
end

local function luaParams(buf, params)
	for _, p in ipairs(params) do
		local name = p.optional and p.name ~= '...' and p.name .. '?' or p.name
		insert(buf, f('---@param %s %s%s', name, luaType(p.type), p.desc and ' ' .. p.desc or ''))
	end
end

local function returns(method)
	local list = {}
	for i, r in ipairs(method.returns) do
		insert(list, {type = method.tags.http and i == 1 and nilable(r.type) or r.type, desc = r.desc})
	end
	if method.tags.http then
		insert(list, {type = 'string?', desc = 'err'})
	end
	return list
end

local function callbackType(event)
	local args = {}
	for _, p in ipairs(event.params) do
		insert(args, f('%s: %s', p.name, luaType(p.type)))
	end
	return concat(args, ', ')
end

local function generateTypes()
	local buf = {'---@meta discordia', ''}

	insert(buf, '---@class discordia')
	local names = {}
	for path, name in pairs(exports) do insert(names, {name, path}) end
	sort(names, function(a, b) return a[1] < b[1] end)
	for _, v in ipairs(names) do
		insert(buf, f('---@field %s discordia.%s', v[1], v[2]))
	end
	insert(buf, '---@field enums discordia.enums')
	insert(buf, '---@field class fun(name: string, base?: table): table, table, table')
	insert(buf, 'local discordia = {}')
	insert(buf, '')

	for _, name in ipairs(order) do
		local class = classes[name]
		local full = 'discordia.' .. name .. (class.generic and '<' .. class.generic .. '>' or '')
		insert(buf, '---' .. class.desc)
		insert(buf, f('---@class %s%s', full, class.base and ': ' .. luaType(class.base) or ''))
		for _, p in ipairs(class.properties) do
			insert(buf, f('---@field %s %s %s', p.name, luaType(p.type), p.desc))
		end
		if exports[name] then
			local args = {}
			for _, p in ipairs(class.params) do
				insert(args, f('%s%s: %s', p.name, p.optional and '?' or '', luaType(p.type)))
			end
			insert(buf, f('---@overload fun(%s): discordia.%s', concat(args, ', '), name))
		end
		insert(buf, f('local %s = {}', name))
		insert(buf, '')

		for _, m in ipairs(class.methods) do
			insert(buf, '---' .. m.desc)
			if class.generic and not m.tags.static then
				insert(buf, '---@generic ' .. class.generic)
				insert(buf, f('---@param self discordia.%s<%s>', name, class.generic))
			end
			luaParams(buf, m.params)
			for _, r in ipairs(returns(m)) do
				insert(buf, f('---@return %s%s', luaType(r.type), r.desc and ' ' .. r.desc or ''))
			end
			local args = {}
			for _, p in ipairs(m.params) do insert(args, p.name) end
			insert(buf, f('function %s%s%s(%s) end', name, m.tags.static and '.' or ':', m.name, concat(args, ', ')))
			insert(buf, '')
		end

		if name == 'Client' then
			for _, e in ipairs(events) do
				local event, callback = f('---@param event %q', e.name), f('fun(%s): any', callbackType(e))
				insert(buf, f('---%s\n%s\n---@param callback %s\n---@return function\nfunction Client:on(event, callback) end\n', e.desc, event, callback))
				insert(buf, f('---%s\n%s\n---@param callback %s\n---@return function\nfunction Client:once(event, callback) end\n', e.desc, event, callback))
				local results = {'---@return boolean success'}
				for _, p in ipairs(e.params) do
					insert(results, f('---@return %s %s', luaType(p.type), p.name))
				end
				insert(buf, f('---%s\n%s\n---@param timeout? number\n---@param predicate? fun(%s): boolean\n%s\nfunction Client:waitFor(event, timeout, predicate) end\n',
					e.desc, event, callbackType(e), concat(results, '\n')))
			end
		end
	end

	insert(buf, '---Every endpoint of the Discord REST API. Each method returns the decoded response, or `nil` and an error message.')
	insert(buf, '---@class discordia.API')
	insert(buf, 'local API = {}')
	insert(buf, '')
	for _, endpoint in ipairs(endpoints) do
		insert(buf, f('---`%s %s`', endpoint.method, endpoint.route))
		for _, p in ipairs(endpoint.params) do
			local t = OPTIONAL[p] and p ~= 'reason' and 'table' or 'string'
			insert(buf, f('---@param %s%s %s', p, OPTIONAL[p] and '?' or '', t))
		end
		insert(buf, '---@return table?\n---@return string? err')
		insert(buf, f('function API:%s(%s) end', endpoint.name, concat(endpoint.params, ', ')))
		insert(buf, '')
	end

	insert(buf, '---@class discordia.enums')
	local enums = require('../libs/enums')
	local enumNames = {}
	for k in pairs(enums) do insert(enumNames, k) end
	sort(enumNames)
	for _, k in ipairs(enumNames) do
		insert(buf, f('---@field %s discordia.enums.%s', k, k))
	end
	insert(buf, 'local enums = {}')
	insert(buf, '')
	for _, k in ipairs(enumNames) do
		insert(buf, f('---@class discordia.enums.%s', k))
		local keys = {}
		for key, value in pairs(enums[k]) do insert(keys, {key, value}) end
		sort(keys, function(a, b) return a[1] < b[1] end)
		for _, v in ipairs(keys) do
			if v[1]:match('^[%a_][%w_]*$') then
				insert(buf, f('---@field %s %s', v[1], type(v[2]) == 'number' and 'integer' or 'string'))
			end
		end
		insert(buf, '')
	end

	insert(buf, 'return discordia')
	insert(buf, '')
	return concat(buf, '\n')
end

local function code(t)
	return '`' .. t .. '`'
end

local function escape(t)
	return (t:gsub('<', '&lt;'):gsub('>', '&gt;'))
end

local function typeCell(t)
	return (escape(t):gsub('[%a_][%w_]*', function(name)
		if classes[name] then
			return f('[%s](%s.md)', name, name)
		end
	end):gsub('|', ' \\| '))
end

local function inherited(class)
	local list, own = {}, {}
	for _, p in ipairs(class.properties) do own[p.name] = true end
	for _, m in ipairs(class.methods) do own[m.name] = true end
	local base = class.base and classes[class.base]
	while base do
		local names = {}
		for _, p in ipairs(base.properties) do
			if not own[p.name] then insert(names, code(p.name)) end
			own[p.name] = true
		end
		for _, m in ipairs(base.methods) do
			if not own[m.name] then insert(names, code(m.name .. '()')) end
			own[m.name] = true
		end
		if #names > 0 then
			insert(list, f('Inherited from [%s](%s.md): %s', base.name, base.name, concat(names, ', ')))
		end
		base = base.base and classes[base.base]
	end
	return list
end

local function generateClass(class)
	local buf = {'# ' .. class.name .. (class.generic and '&lt;' .. class.generic .. '&gt;' or ''), ''}
	if class.base then
		insert(buf, f('Extends [%s](%s.md)', class.base, class.base))
		insert(buf, '')
	end
	insert(buf, class.desc)
	insert(buf, '')

	if exports[class.name] then
		insert(buf, '## Constructor')
		insert(buf, '')
		insert(buf, code(f('discordia.%s(%s)', exports[class.name], paramList(class.params))))
		insert(buf, '')
		for _, p in ipairs(class.params) do
			insert(buf, f('- %s %s%s', code(p.name), typeCell(p.type), p.desc and ': ' .. p.desc or ''))
		end
		if #class.params > 0 then insert(buf, '') end
	end

	if #class.properties > 0 then
		insert(buf, '## Properties')
		insert(buf, '')
		insert(buf, '| Name | Type | Description |')
		insert(buf, '|---|---|---|')
		for _, p in ipairs(class.properties) do
			insert(buf, f('| %s | %s | %s |', p.name, typeCell(p.type), p.desc))
		end
		insert(buf, '')
	end

	for _, line in ipairs(inherited(class)) do
		insert(buf, line)
		insert(buf, '')
	end

	if #class.methods > 0 then
		insert(buf, '## Methods')
		insert(buf, '')
		for _, m in ipairs(class.methods) do
			insert(buf, f('### %s%s%s(%s)', class.name, m.tags.static and '.' or ':', m.name, paramList(m.params)))
			insert(buf, '')
			insert(buf, m.desc)
			insert(buf, '')
			for _, p in ipairs(m.params) do
				insert(buf, f('- %s %s%s%s', code(p.name), typeCell(p.type), p.optional and ' (optional)' or '', p.desc and ': ' .. p.desc or ''))
			end
			if #m.params > 0 then insert(buf, '') end
			local list = returns(m)
			if #list > 0 then
				local types = {}
				for _, r in ipairs(list) do insert(types, typeCell(r.type)) end
				insert(buf, 'Returns ' .. concat(types, ', '))
				insert(buf, '')
			end
			for _, tag in ipairs(TAGS) do
				if m.tags[tag[1]] then
					insert(buf, '*' .. tag[2] .. '*')
					insert(buf, '')
				end
			end
		end
	end

	return concat(buf, '\n')
end

local function generateEvents()
	local buf = {'# Events', '', 'Listen with `client:on(name, callback)`, `client:once(name, callback)` or wait with `client:waitFor(name, timeout, predicate)`.', ''}
	for _, e in ipairs(events) do
		insert(buf, f('### %s(%s)', e.name, paramList(e.params)))
		insert(buf, '')
		insert(buf, e.desc)
		insert(buf, '')
		for _, p in ipairs(e.params) do
			insert(buf, f('- %s %s%s', code(p.name), typeCell(p.type), p.desc and ': ' .. p.desc or ''))
		end
		if #e.params > 0 then insert(buf, '') end
	end
	return concat(buf, '\n')
end

local function generateEnums()
	local enums = require('../libs/enums')
	local buf = {'# Enums', '', 'Access them with `discordia.enums.name.key`. Calling an enum with a key or a value, like `enums.status(\'idle\')`, checks it and returns the value.', ''}
	local names = {}
	for k in pairs(enums) do insert(names, k) end
	sort(names)
	for _, name in ipairs(names) do
		insert(buf, '## ' .. name)
		insert(buf, '')
		insert(buf, '| Name | Value |')
		insert(buf, '|---|---|')
		local keys = {}
		for k, v in pairs(enums[name]) do insert(keys, {k, v}) end
		sort(keys, function(a, b)
			if type(a[2]) == type(b[2]) and a[2] ~= b[2] then return a[2] < b[2] end
			return a[1] < b[1]
		end)
		for _, v in ipairs(keys) do
			insert(buf, f('| %s | %s |', v[1], type(v[2]) == 'number' and f('%.0f', v[2]) or code(v[2])))
		end
		insert(buf, '')
	end
	return concat(buf, '\n')
end

local function generateAPI()
	local buf = {'# API', '', '`client.api` has a method for every endpoint of the Discord REST API, generated from Discord\'s OpenAPI specification. Each method returns the decoded response, or `nil` and an error message.', '', '| Method | Request |', '|---|---|'}
	for _, e in ipairs(endpoints) do
		insert(buf, f('| %s | `%s %s` |', code(f('%s(%s)', e.name, concat(e.params, ', '))), e.method, e.route))
	end
	insert(buf, '')
	return concat(buf, '\n')
end

local function generateIndex()
	local buf = {'# Discordia 3 documentation', '', 'Generated from the doc blocks in the source by `luvit tools/docgen.lua`.', '',
		'- [Events](Events.md)', '- [Enums](Enums.md)', '- [API](API.md): every REST endpoint', ''}
	for _, group in ipairs(GROUPS) do
		insert(buf, '## ' .. group[2])
		insert(buf, '')
		for _, name in ipairs(order) do
			local class = classes[name]
			if class.file:match('^' .. group[1] .. '/') then
				insert(buf, f('- [%s](%s.md): %s', name, name, class.desc:match('^(.-%.)%s') or class.desc))
			end
		end
		insert(buf, '')
	end
	return concat(buf, '\n')
end

fs.mkdirSync(root .. '/docs')
fs.mkdirSync(root .. '/types')
local old = fs.readdirSync(root .. '/docs')
write('types/discordia.lua', generateTypes())
write('docs/README.md', generateIndex())
write('docs/Events.md', generateEvents())
write('docs/Enums.md', generateEnums())
write('docs/API.md', generateAPI())
for _, name in ipairs(order) do
	write('docs/' .. name .. '.md', generateClass(classes[name]))
end

for _, name in ipairs(old) do
	if not written['docs/' .. name] then
		insert(stale, 'docs/' .. name)
		if not check then
			fs.unlinkSync(root .. '/docs/' .. name)
		end
	end
end

if check then
	if #stale > 0 then
		print('Out of date, run luvit tools/docgen.lua: ' .. concat(stale, ', '))
		return process:exit(1)
	end
	print('Docs and types are up to date')
else
	print(f('Wrote docs/ and types/discordia.lua for %i classes and %i events', #order, #events))
end
