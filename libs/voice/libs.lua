local function load(path)
	local lib = require(path)
	if type(lib) == 'table' and next(lib) then
		return lib
	end
end

return {
	sodium = load('./sodium'),
	opus = load('./opus'),
	dave = load('./dave'),
}
