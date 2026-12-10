local Ref = {}

local REF_PREFIX = "@"

local function is_ref(v)
	return type(v) == T_STR and v:sub(1, 1) == REF_PREFIX
end

local function walk_path(root, path)
	local cur = root
	for part in path:gmatch("[^%.]+") do
		if cur == nil then
			return nil
		end
		if type(cur) ~= T_TAB then
			return nil
		end
		cur = cur[part]
	end
	return cur
end

function Ref.parse_body(body)
	assert:type(body, T_STR)
	local path, arg = body:match("^([^:]+):?(.*)$")
	assert(path and path ~= "", "empty ref body")
	if arg == "" then
		arg = nil
	end
	local head, rest = path:match("^([^%.]+)%.(.+)$")
	assert(head and rest, "ref needs root.path form: @" .. body)
	return head, rest, arg
end

function Ref.parse(value)
	assert(is_ref(value), "not a ref: " .. tostring(value))
	return Ref.parse_body(value:sub(2))
end

local function ref_root(head)
	if head == "shaders" then
		return Shaders
	end
	local roots = Ref._roots
	return roots and roots[head]
end

function Ref.instantiate(value)
	assert(is_ref(value), "instantiate expects @ ref: " .. tostring(value))
	local head, rest, arg = Ref.parse(value)
	local root = ref_root(head)
	assert(root ~= nil, "unknown ref root: " .. head .. " in " .. value)
	if head == "shaders" then
		assert(Shaders.paths[rest], "unknown shader: " .. value)
	end
	local ctor = walk_path(root, rest)
	assert(ctor ~= nil, "ref not found: " .. value)
	if arg then
		return ctor(arg)
	end
	return ctor()
end

function Ref.resolve(value, seen)
	if is_ref(value) then
		local path = value:sub(2)
		assert(path ~= "" and not path:find("^room%."), "unsupported ref: " .. value)
		local roots = Ref._roots
		assert(roots, "Ref.resolve before Ref.set_roots")
		local head, rest, _ = Ref.parse_body(path)
		if head == "shaders" then
			return value
		end
		local root = roots[head]
		assert(root ~= nil, "unknown ref root: " .. head .. " in " .. value)
		local resolved = walk_path(root, rest)
		if resolved == nil and head == "palette" and rest:match("^diffuse%.") then
			local key = rest:sub(#"diffuse." + 1)
			assert(Palette and Palette.get_diffuse, "Palette not loaded for " .. value)
			return { unpack(Palette.get_diffuse(key)) }
		end
		assert(resolved ~= nil, "ref not found: " .. value)
		if type(resolved) == T_TAB then
			return Ref.resolve(tablex.copy(resolved), seen)
		end
		return resolved
	end

	if type(value) ~= T_TAB then
		return value
	end

	seen = seen or {}
	if seen[value] then
		return seen[value]
	end

	local out = {}
	seen[value] = out
	for k, v in pairs(value) do
		out[Ref.resolve(k, seen)] = Ref.resolve(v, seen)
	end
	return out
end

function Ref.set_roots(roots)
	assert:type(roots, T_TAB)
	Ref._roots = roots
end

return Ref