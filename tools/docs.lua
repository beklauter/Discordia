local fs = require('fs')

local insert, sort = table.insert, table.sort

local function scan(dir, list)
	for name, kind in fs.scandirSync(dir) do
		local path = dir .. '/' .. name
		if kind == 'directory' then
			scan(path, list)
		elseif name:match('%.lua$') then
			insert(list, path)
		end
	end
	return list
end

local function entries(text)
	local list = {}
	for line in (text .. '\n'):gmatch('(.-)\r?\n') do
		local tag, rest = line:match('^%s*@(%a+)%s*(.*)$')
		if tag then
			insert(list, {tag = tag, text = rest})
		elseif #list > 0 and line:match('%S') then
			local last = list[#list]
			last.text = last.text .. ' ' .. line:match('^%s*(.-)%s*$')
		end
	end
	return list
end

local function fail(path, block, msg)
	return error(string.format('%s: %s in block: %s', path, msg, block), 0)
end

local function parseBlock(path, block)
	local list = entries(block)
	local head = list[1]
	if not head then
		return fail(path, block, 'empty doc block')
	end
	if head.tag == 'p' and #list == 1 then
		local name, type, desc = head.text:match('^(%S+)%s+(%S+)%s+(.+)$')
		if not name then
			return fail(path, block, 'property needs a name, a type and a description')
		end
		return {kind = 'property', name = name, type = type, desc = desc}
	end
	local kinds = {c = 'class', m = 'method', e = 'event'}
	local doc = {kind = kinds[head.tag], params = {}, returns = {}, tags = {}}
	if not doc.kind then
		return fail(path, block, 'unknown block @' .. head.tag)
	end
	if doc.kind == 'class' then
		doc.name, doc.base = head.text:match('^(%S+)%s*x?%s*(%S*)$')
		doc.base = doc.base ~= '' and doc.base or nil
	else
		doc.name = head.text:match('^(%S+)$')
	end
	if not doc.name then
		return fail(path, block, 'missing name')
	end
	for i = 2, #list do
		local entry = list[i]
		if entry.tag == 'p' or entry.tag == 'op' then
			local name, type, desc = entry.text:match('^(%S+)%s+(%S+)%s*(.*)$')
			if not name then
				return fail(path, block, 'parameter needs a name and a type')
			end
			insert(doc.params, {name = name, type = type, desc = desc ~= '' and desc or nil, optional = entry.tag == 'op'})
		elseif entry.tag == 'r' then
			local type, desc = entry.text:match('^(%S+)%s*(.*)$')
			insert(doc.returns, {type = type, desc = desc ~= '' and desc or nil})
		elseif entry.tag == 't' then
			doc.tags[entry.text] = true
		elseif entry.tag == 'd' then
			doc.desc = entry.text
		else
			return fail(path, block, 'unknown tag @' .. entry.tag)
		end
	end
	if not doc.desc then
		return fail(path, block, 'missing @d description')
	end
	return doc
end

local function parse(root)
	local classes, events, order = {}, {}, {}
	local files = scan(root, {})
	sort(files)
	for _, path in ipairs(files) do
		local source = assert(fs.readFileSync(path))
		local class
		for block in source:gmatch('%-%-%[=%[(.-)%]=%]') do
			local doc = parseBlock(path, block)
			if doc.kind == 'class' then
				if class then
					return fail(path, block, 'second class in one file')
				end
				class = doc
				doc.file = path:sub(#root + 2)
				doc.properties, doc.methods = {}, {}
				doc.generic = doc.name:match('<(.+)>$')
				doc.name = doc.name:gsub('<.+>$', '')
				classes[doc.name] = doc
				insert(order, doc.name)
			elseif doc.kind == 'event' then
				insert(events, doc)
			elseif not class then
				return fail(path, block, 'property or method before the class block')
			elseif doc.kind == 'property' then
				insert(class.properties, doc)
			else
				insert(class.methods, doc)
			end
		end
	end
	sort(events, function(a, b) return a.name < b.name end)
	return {classes = classes, order = order, events = events}
end

return {parse = parse}
