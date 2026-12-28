local Capabilities = require("./Capabilities")
local Services = require("./Services")

local Filesystem = {
	_Memory = {},
}

local function EnsureParent(path)
	local parent = string.match(path, "^(.*)/[^/]+$")
	if not parent or parent == "" then
		return
	end
	local current = ""
	for segment in string.gmatch(parent, "[^/]+") do
		current = current == "" and segment or (current .. "/" .. segment)
		pcall(function()
			if typeof(isfolder) == "function" and not isfolder(current) then
				if typeof(makefolder) == "function" then
					makefolder(current)
				end
			end
		end)
	end
end

function Filesystem.Write(path, data)
	if typeof(path) ~= "string" or path == "" then
		return false, "Invalid path"
	end
	data = tostring(data)
	Filesystem._Memory[path] = data
	if Capabilities.NativeFilesystem then
		EnsureParent(path)
		local ok, err = pcall(function()
			writefile(path, data)
		end)
		if not ok then
			return false, tostring(err)
		end
	end
	return true, nil
end

function Filesystem.Read(path)
	if typeof(path) ~= "string" or path == "" then
		return nil
	end
	if Capabilities.NativeFilesystem then
		local exists = false
		pcall(function()
			exists = isfile(path)
		end)
		if exists then
			local ok, data = pcall(function()
				return readfile(path)
			end)
			if ok and typeof(data) == "string" then
				Filesystem._Memory[path] = data
				return data
			end
		end
	end
	return Filesystem._Memory[path]
end

function Filesystem.Exists(path)
	if Capabilities.NativeFilesystem then
		local exists = false
		pcall(function()
			exists = isfile(path)
		end)
		if exists then
			return true
		end
	end
	return Filesystem._Memory[path] ~= nil
end

function Filesystem.Delete(path)
	Filesystem._Memory[path] = nil
	if Capabilities.NativeFilesystem then
		pcall(function()
			if isfile(path) and typeof(delfile) == "function" then
				delfile(path)
			end
		end)
	end
	return true
end

function Filesystem.List(path)
	if Capabilities.NativeFilesystem and typeof(listfiles) == "function" then
		local ok, files = pcall(function()
			return listfiles(path)
		end)
		if ok and typeof(files) == "table" then
			return files
		end
	end
	local results = {}
	local prefix = path == "" and "" or (path .. "/")
	for key in Filesystem._Memory do
		if string.sub(key, 1, #prefix) == prefix then
			results[#results + 1] = key
		end
	end
	return results
end

function Filesystem.SetClipboard(text)
	text = tostring(text or "")
	if typeof(setclipboard) == "function" then
		local ok = pcall(setclipboard, text)
		if ok then
			return true
		end
	end
	if typeof(toclipboard) == "function" then
		local ok = pcall(toclipboard, text)
		if ok then
			return true
		end
	end
	if typeof(syn) == "table" and typeof(syn.write_clipboard) == "function" then
		local ok = pcall(syn.write_clipboard, text)
		if ok then
			return true
		end
	end
	return false
end

function Filesystem.HttpGet(url)
	local ok, body = pcall(function()
		return game:HttpGetAsync(url)
	end)
	if ok and typeof(body) == "string" then
		return body
	end
	ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and typeof(body) == "string" then
		return body
	end
	ok, body = pcall(function()
		return Services.HttpService:GetAsync(url)
	end)
	if ok and typeof(body) == "string" then
		return body
	end
	if typeof(request) == "function" then
		ok, body = pcall(function()
			local response = request({
				Url = url,
				Method = "GET",
				Headers = {
					["User-Agent"] = "FlintUI/1.0",
				},
			})
			return response and response.Body
		end)
		if ok and typeof(body) == "string" then
			return body
		end
	end
	return nil
end

return Filesystem
