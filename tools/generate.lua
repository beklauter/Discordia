local fs = require('fs')
local json = require('json')

local f = string.format
local insert, concat, sort = table.insert, table.concat, table.sort

local BEGIN = '---- begin generated code ----'
local END = '---- end generated code ----'
local METHODS = {'get', 'post', 'put', 'patch', 'delete'}

local ENUM_NAMES = {
	OAuth2Scopes = 'oauth2Scope',
	AvailableLocalesEnum = 'locale',
}

local spec = assert(json.decode(assert(fs.readFileSync(assert(args[2], 'usage: luvit tools/generate.lua openapi.json')))))
local root = module.dir .. '/../'

local function camel(str)
	return (str:gsub('_(%w)', string.upper))
end

local function identifier(str)
	return (assert(str:match('^[%a_][%w_]*$'), 'not a valid Lua name: ' .. str))
end

local function oneLine(str)
	return str and (str:gsub('%s+', ' ')) or nil
end

local function replace(path, code)
	local old = assert(fs.readFileSync(root .. path))
	local i = assert(old:find(BEGIN, 1, true), 'begin marker missing in ' .. path)
	local _, j = old:find(END, 1, true)
	assert(j, 'end marker missing in ' .. path)
	local new = old:sub(1, i - 1) .. BEGIN .. '\n\n' .. code .. END .. old:sub(j + 1)
	assert(fs.writeFileSync(root .. path, new))
	print(f('%s: %i bytes', path, #new))
end

local function resolve(obj)
	local ref = obj['$ref']
	if not ref then return obj end
	local node = spec
	for key in ref:gmatch('[^/#]+') do
		node = node[key]
	end
	return node
end

local function generateEndpoints()

	local paths = {}
	for path in pairs(spec.paths) do insert(paths, path) end
	sort(paths)

	local buf = {}
	for _, path in ipairs(paths) do
		local item = spec.paths[path]
		for _, method in ipairs(METHODS) do
			local op = item[method]
			if op then

				local args, options = {}, {}
				local params = {}
				for name in path:gmatch('{([%w_]+)}') do
					insert(params, identifier(name))
				end
				for _, name in ipairs(params) do insert(args, name) end

				insert(options, f('\tmethod = %q,', method:upper()))
				insert(options, f('\troute = %q,', path))
				if #params > 0 then
					insert(options, f('\tparams = {%s},', concat(params, ', ')))
				end

				local body = op.requestBody
				local content = body and body.content
				local schema = content and resolve((content['application/json'] or content['multipart/form-data']).schema)
				if schema and schema.properties and next(schema.properties) == nil then
					body = nil
				end
				if body then
					insert(args, 'body')
					insert(options, '\tbody = body,')
					local t = schema and schema.type
					if t == 'array' or type(t) == 'table' and t[1] == 'array' then
						insert(options, '\tarray = true,')
					end
					if content['multipart/form-data'] and not content['application/json'] then
						insert(options, '\tform = true,')
					elseif content['multipart/form-data'] then
						insert(args, 'files')
						insert(options, '\tfiles = files,')
					end
				end

				for _, param in ipairs(op.parameters or {}) do
					if resolve(param)['in'] == 'query' then
						insert(args, 'query')
						insert(options, '\tquery = query,')
						break
					end
				end

				if method ~= 'get' then
					insert(args, 'reason')
					insert(options, '\treason = reason,')
				end

				local name = identifier(camel(op.operationId))
				insert(buf, f('function API:%s(%s) return self:request {\n%s\n} end\n\n', name, concat(args, ', '), concat(options, '\n')))

			end
		end
	end

	replace('libs/client/API.lua', concat(buf))

end

local function enumName(schema)
	if ENUM_NAMES[schema] then return ENUM_NAMES[schema] end
	local name = schema
		:gsub('Statuses$', 'Status')
		:gsub('ies$', 'y')
		:gsub('([^su])s$', '%1')
	name = name:gsub('^(%u+)(%u%l)', function(a, b) return a:lower() .. b end)
	return identifier((name:gsub('^%u', string.lower)))
end

local function valueName(title)
	local name = title:lower():gsub('[^%w]+', '_'):gsub('^_', ''):gsub('_$', '')
	name = camel(name)
	if name:find('^%d') then name = '_' .. name end
	return identifier(name)
end

local function generateEnums()

	local schemas = {}
	for name, schema in pairs(spec.components.schemas) do
		if schema.oneOf and schema.oneOf[1] and schema.oneOf[1].const ~= nil then
			insert(schemas, name)
		end
	end
	sort(schemas, function(a, b) return enumName(a) < enumName(b) end)

	local buf, seen = {}, {}
	for _, schema in ipairs(schemas) do
		local name = enumName(schema)
		assert(not seen[name], 'duplicate enumeration: ' .. name)
		seen[name] = true
		insert(buf, f('enum %q {\n', name))
		local keys = {}
		for _, value in ipairs(spec.components.schemas[schema].oneOf) do
			local key = valueName(value.title)
			assert(not keys[key], f('duplicate value %s in %s', key, name))
			keys[key] = true
			local line = f('\t%s = %s,', key, type(value.const) == 'string' and f('%q', value.const) or tostring(value.const))
			local desc = oneLine(value.description)
			insert(buf, desc and f('%s -- %s\n', line, desc) or line .. '\n')
		end
		insert(buf, '}\n\n')
	end

	replace('libs/enums.lua', concat(buf))

end

generateEndpoints()
generateEnums()
