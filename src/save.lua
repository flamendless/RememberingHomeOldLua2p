local SAVE_DEFAULTS = {
	splash_done = false,
	intro_done = false,
	outside_intro_done = false,
	shed_generator = {
		inspected = false,
		on = false,
	},
	events = {},
}

local Save = {
	data = tablex.deep_copy(SAVE_DEFAULTS),
	checkpoints = {},
	valid_checkpoints = false,
	exists = false,
}

local SAVE_FILENAME = "save_data"
local KEY_FILENAME = "data_store"

local function merge_defaults(data, defaults)
	assert:type(data, T_TAB)
	assert:type(defaults, T_TAB)
	for k, default_val in pairs(defaults) do
		local saved_val = data[k]
		if saved_val == nil then
			if type(default_val) == T_TAB then
				data[k] = tablex.deep_copy(default_val)
			else
				data[k] = default_val
			end
		elseif type(default_val) == T_TAB and type(saved_val) == T_TAB then
			merge_defaults(saved_val, default_val)
		end
	end
end

local function validate_checkpoints(data)
	assert:type(data, T_TAB)
end

function Save.init()
	local content, exists = Utils.file.read(SAVE_FILENAME)
	local key, exists_key = Utils.file.read(KEY_FILENAME)

	if exists and exists_key then
		local hashed = love.data.hash(Enums.hash_algorithm.sha256, content)
		if key == hashed then
			local data = Utils.serial.de(content)
			merge_defaults(data, SAVE_DEFAULTS)
			Save.data = data
			validate_checkpoints(data)
		else
			local error_msg = string.format(
				"Data integrity is not valid.\n\
				Please do not modify the files: '%s' and '%s'.\n\
				Please delete the files in '%s' and restart the game",
				SAVE_FILENAME,
				KEY_FILENAME,
				love.filesystem.getSaveDirectory()
			)
			error(error_msg)
		end
	else
		Save.overwrite()
	end

	Save.exists = exists
	Log.info("Save Data:", pretty.string(Save.data))
end

function Save.overwrite()
	local data = Utils.serial.write(SAVE_FILENAME, Save.data)
	local hashed = love.data.hash(Enums.hash_algorithm.sha256, data)
	Utils.file.write(KEY_FILENAME, hashed)
	Log.info("Save overwritten")
end

function Save.toggle_flag(id, should_overwrite)
	assert:type(id, T_STR)
	assert(Save.data[id] ~= nil, id)
	assert:type_or_nil(should_overwrite, T_BOO)
	Save.data[id] = not Save.data[id]
	if should_overwrite then
		Save.overwrite()
	end
end

function Save.set_flag(id, value, should_overwrite)
	assert:type(id, T_STR)
	assert(Save.data[id] ~= nil, id)
	assert:type(value, T_BOO)
	assert:type_or_nil(should_overwrite, T_BOO)
	Save.data[id] = value
	if should_overwrite then
		Save.overwrite()
	end
end

function Save.set_shed_generator(field, value, should_overwrite)
	assert(field == "inspected" or field == "on", field)
	assert:type(value, T_BOO)
	assert:type_or_nil(should_overwrite, T_BOO)
	Save.data.shed_generator[field] = value
	if should_overwrite then
		Save.overwrite()
	end
end

return Save