local Filesystem = require("./Filesystem")
local Services = require("./Services")
local Util = require("./Util")

local Config = {}

function Config.SanitizePath(path)
	if typeof(path) ~= "string" then
		return nil
	end
	path = Util.Trim(path)
	if path == "" then
		return nil
	end
	path = string.gsub(path, "\\", "/")
	if not string.match(path, "%.json$") then
		path = path .. ".json"
	end
	return path
end

function Config.Init(window, props)
	props = props or {}
	local folderName = Util.SanitizeFileName(window.Title, "FlintUI")
	local folder = "FlintUI/configs/" .. folderName
	local defaultPath = "FlintUI/" .. folderName .. ".json"
	local config = {
		AutoSave = props.AutoSave == true or props.Auto == true,
		AutoLoad = props.AutoLoad == true,
		Path = Config.SanitizePath(props.Path) or defaultPath,
		Folder = folder,
	}
	function config:Save(name)
		return Config.Save(window, name)
	end
	function config:Load(name)
		return Config.Load(window, name)
	end
	function config:Reset()
		return Config.Reset(window)
	end
	function config:List()
		return Config.List(window)
	end
	function config:Delete(name)
		return Config.Delete(window, name)
	end
	function config:SetPath(path)
		local sanitized = Config.SanitizePath(path)
		if sanitized then
			self.Path = sanitized
		end
		return self
	end
	window.Config = config
	return config
end

function Config.Read(window)
	local config = window.Config
	if not config or not config.Path then
		return false
	end
	local raw = Filesystem.Read(config.Path)
	if not raw or raw == "" then
		return false
	end
	local ok, data = pcall(function()
		return Services.HttpService:JSONDecode(raw)
	end)
	if ok and typeof(data) == "table" then
		window._LoadedConfig = data
		return true
	end
	return false
end

function Config.GetPath(window, name)
	local config = window.Config
	if not config then
		return nil
	end
	if name ~= nil and name ~= "" then
		local safeName = Util.SanitizeFileName(name, "config")
		return config.Folder .. "/" .. safeName .. ".json"
	end
	return Config.SanitizePath(config.Path) or config.Path
end

function Config.Save(window, name)
	local config = window.Config
	if not config then
		return false, "No configuration"
	end
	local path = Config.GetPath(window, name)
	if not path then
		return false, "Invalid path"
	end
	local data = {}
	for flag, element in window._Registry do
		if element.Serialize then
			local ok, value = pcall(element.Serialize, element)
			if ok and value ~= nil then
				data[flag] = value
			end
		end
	end
	local okEncode, encoded = pcall(function()
		return Services.HttpService:JSONEncode(data)
	end)
	if not okEncode or typeof(encoded) ~= "string" then
		return false, "Encoding failed"
	end
	return Filesystem.Write(path, encoded)
end

function Config.Apply(window, data)
	if typeof(data) ~= "table" then
		return false
	end
	window._LoadingConfig = true
	for flag, value in data do
		local element = window._Registry[flag]
		if element and element.Deserialize and element.Set then
			local okDecode, decoded = pcall(element.Deserialize, element, value)
			if okDecode then
				pcall(element.Set, element, decoded)
				element._ConfigApplied = true
			end
		end
	end
	window._LoadingConfig = false
	return true
end

function Config.Load(window, name)
	local config = window.Config
	if not config then
		return false, "No configuration"
	end
	local path = Config.GetPath(window, name)
	if not path then
		return false, "Invalid path"
	end
	local raw = Filesystem.Read(path)
	if not raw or raw == "" then
		return false, "Config not found"
	end
	local ok, data = pcall(function()
		return Services.HttpService:JSONDecode(raw)
	end)
	if not ok or typeof(data) ~= "table" then
		return false, "Decode failed"
	end
	window._LoadedConfig = data
	Config.Apply(window, data)
	return true
end

function Config.Reset(window)
	for _, element in window._Registry do
		if element.Reset then
			pcall(element.Reset, element)
		end
	end
	return true
end

function Config.List(window)
	local config = window.Config
	if not config then
		return {}
	end
	local files = Filesystem.List(config.Folder)
	local names = {}
	local seen = {}
	for _, path in files do
		local name = string.match(tostring(path), "([^/\\]+)%.json$")
		if name and not seen[name] then
			seen[name] = true
			names[#names + 1] = name
		end
	end
	table.sort(names)
	return names
end

function Config.Delete(window, name)
	local config = window.Config
	if not config or name == nil or name == "" then
		return false
	end
	local safeName = Util.SanitizeFileName(name, "config")
	return Filesystem.Delete(config.Folder .. "/" .. safeName .. ".json")
end

function Config.ScheduleSave(window)
	if not window or window._Destroyed then
		return
	end
	local config = window.Config
	if not config or not config.AutoSave then
		return
	end
	window._Dirty = true
	window._SaveToken = (window._SaveToken or 0) + 1
	local token = window._SaveToken
	task.delay(0.35, function()
		if window._Destroyed or window._LoadingConfig then
			return
		end
		if window._SaveToken == token and window.Config and window.Config.AutoSave then
			window._Dirty = false
			Config.Save(window)
		end
	end)
end

return Config
