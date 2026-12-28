local __FLINT_BUNDLE={cache={}::any}do do local function __modImpl()local Capabilities = {
	CanvasGroup = false,
	UIBlur = false,
	UIShadow = false,
	UIFlexItem = false,
	HapticEffect = false,
	CornerPerSide = false,
	NativeFilesystem = false,
	HttpGet = false,
	Loadstring = false,
	Clipboard = false,
	Request = false,
	Gethui = false,
}

local function Probe(className, configure)
	local ok, object = pcall(Instance.new, className)
	if not ok or not object then
		return false, nil
	end
	if configure then
		local configured = pcall(configure, object)
		if not configured then
			pcall(object.Destroy, object)
			return false, nil
		end
	end
	return true, object
end

Capabilities.CanvasGroup = Probe("CanvasGroup")
Capabilities.UIFlexItem = Probe("UIFlexItem", function(object)
	object.FlexMode = Enum.UIFlexMode.Fill
end)
local hasBlur, blurProbe = Probe("UIBlur", function(object)
	object.Strength = "Medium"
end)
Capabilities.UIBlur = hasBlur
if blurProbe then
	pcall(blurProbe.Destroy, blurProbe)
end
local hasShadow, shadowProbe = Probe("UIShadow", function(object)
	object.BlurRadius = UDim.new(0, 12)
end)
Capabilities.UIShadow = hasShadow
if shadowProbe then
	pcall(shadowProbe.Destroy, shadowProbe)
end
Capabilities.HapticEffect = Probe("HapticEffect", function()
	local ok = pcall(function()
		return Enum.HapticEffectType.UIClick
	end)
	if not ok then
		error("no haptic types")
	end
end)
Capabilities.CornerPerSide = Probe("UICorner", function(object)
	object.TopLeftRadius = UDim.new(0, 2)
	object.BottomRightRadius = UDim.new(0, 2)
end)
Capabilities.NativeFilesystem = typeof(writefile) == "function"
	and typeof(readfile) == "function"
	and typeof(isfile) == "function"
	and typeof(makefolder) == "function"
Capabilities.HttpGet = typeof(game.HttpGetAsync) == "function" or typeof(game.HttpGet) == "function"
Capabilities.Loadstring = typeof(loadstring) == "function"
Capabilities.Clipboard = typeof(setclipboard) == "function" or typeof(toclipboard) == "function"
Capabilities.Request = typeof(request) == "function" or typeof(http_request) == "function"
Capabilities.Gethui = typeof(gethui) == "function"

return Capabilities
end function __FLINT_BUNDLE.a():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.a if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.a=v end return v.c end end do local function __modImpl()
local Fonts = {}
local cache = {}

local weights = {
	Thin = Enum.FontWeight.Thin,
	ExtraLight = Enum.FontWeight.ExtraLight,
	Light = Enum.FontWeight.Light,
	Regular = Enum.FontWeight.Regular,
	Medium = Enum.FontWeight.Medium,
	SemiBold = Enum.FontWeight.SemiBold,
	Bold = Enum.FontWeight.Bold,
	ExtraBold = Enum.FontWeight.ExtraBold,
	Heavy = Enum.FontWeight.Heavy,
}

local fallbacks = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	SemiBold = Enum.Font.GothamBold,
	Bold = Enum.Font.GothamBold,
}

function Fonts.Get(weight, style)
	weight = weight or "Medium"
	local key = tostring(weight) .. ":" .. tostring(style or "Normal")
	if cache[key] then
		return cache[key]
	end
	local weightEnum = weights[weight] or Enum.FontWeight.Medium
	local styleEnum = style == "Italic" and Enum.FontStyle.Italic or Enum.FontStyle.Normal
	local ok, font = pcall(function()
		return Font.new("rbxassetid://12187365364", weightEnum, styleEnum)
	end)
	if not ok or not font then
		local okEnum, enumFont = pcall(function()
			return Font.fromEnum(fallbacks[weight] or Enum.Font.Gotham)
		end)
		if okEnum and enumFont then
			font = enumFont
		else
			font = Font.fromEnum(Enum.Font.Gotham)
		end
	end
	cache[key] = font
	return font
end

function Fonts.Code()
	if cache.Code then
		return cache.Code
	end
	local ok, font = pcall(function()
		return Font.fromEnum(Enum.Font.Code)
	end)
	cache.Code = ok and font or Fonts.Get("Regular")
	return cache.Code
end

return Fonts
end function __FLINT_BUNDLE.b():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.b if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.b=v end return v.c end end do local function __modImpl()
local CloneRef = (typeof(cloneref) == "function" and cloneref)
	or (typeof(clonereference) == "function" and clonereference)
	or function(instance)
		return instance
	end

local function GetService(name)
	local ok, service = pcall(function()
		return game:GetService(name)
	end)
	if ok and service then
		return CloneRef(service)
	end
	return nil
end

local Services = {
	UserInputService = GetService("UserInputService"),
	Players = GetService("Players"),
	RunService = GetService("RunService"),
	ReplicatedStorage = GetService("ReplicatedStorage"),
	Workspace = GetService("Workspace"),
	TweenService = GetService("TweenService"),
	HttpService = GetService("HttpService"),
	GuiService = GetService("GuiService"),
	TextService = GetService("TextService"),
	CoreGui = GetService("CoreGui"),
	StarterGui = GetService("StarterGui"),
	Lighting = GetService("Lighting"),
	SoundService = GetService("SoundService"),
	HapticService = GetService("HapticService"),
}

Services.LocalPlayer = Services.Players and Services.Players.LocalPlayer or nil
Services.IsStudio = Services.RunService and Services.RunService:IsStudio() or false

local function ResolveContainer()
	local ok, hui = pcall(function()
		if typeof(gethui) == "function" then
			return gethui()
		end
		return nil
	end)
	if ok and typeof(hui) == "Instance" then
		return hui
	end
	if Services.CoreGui then
		return Services.CoreGui
	end
	local player = Services.LocalPlayer
	if player then
		local okGui, gui = pcall(function()
			return player:WaitForChild("PlayerGui", 5)
		end)
		if okGui and gui then
			return gui
		end
		if player.PlayerGui then
			return player.PlayerGui
		end
	end
	error("[FlintUI] No GUI container is available")
end

Services.Container = ResolveContainer()

function Services.Get(name)
	return GetService(name)
end

function Services.Protect(screenGui)
	if typeof(syn) == "table" and typeof(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, screenGui)
		return screenGui
	end
	if typeof(protect_gui) == "function" then
		pcall(protect_gui, screenGui)
		return screenGui
	end
	if typeof(protectgui) == "function" then
		pcall(protectgui, screenGui)
	end
	return screenGui
end

function Services.Viewport()
	local camera = Services.Workspace and Services.Workspace.CurrentCamera
	if camera then
		local size = camera.ViewportSize
		if size and size.X > 0 and size.Y > 0 then
			return size
		end
	end
	local gui = Services.StarterGui
	if gui then
		local ok, size = pcall(function()
			return gui.AbsoluteSize
		end)
		if ok and size then
			return size
		end
	end
	return Vector2.new(1280, 720)
end

return Services
end function __FLINT_BUNDLE.c():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.c if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.c=v end return v.c end end do local function __modImpl()
local Capabilities = __FLINT_BUNDLE.a()
local Services = __FLINT_BUNDLE.c()

local Haptic = {
	Enabled = false,
	_Effects = {},
	_Types = {},
	_Container = nil,
}

local function ResolveTypes()
	local types = {}
	if not Capabilities.HapticEffect then
		return types
	end
	pcall(function()
		types.Click = Enum.HapticEffectType.UIHover or Enum.HapticEffectType.UIClick
	end)
	pcall(function()
		types.Notify = Enum.HapticEffectType.UIClick
	end)
	return types
end

Haptic._Types = ResolveTypes()

function Haptic.SetContainer(container)
	Haptic._Container = container
end

local function GetEffect(kind)
	local effectType = Haptic._Types[kind]
	if not effectType then
		return nil
	end
	local existing = Haptic._Effects[kind]
	if existing and existing.Parent then
		return existing
	end
	local ok, effect = pcall(Instance.new, "HapticEffect")
	if not ok or not effect then
		return nil
	end
	local configured = pcall(function()
		effect.Type = effectType
		effect.Parent = Haptic._Container or Services.Container
	end)
	if not configured then
		pcall(effect.Destroy, effect)
		return nil
	end
	Haptic._Effects[kind] = effect
	return effect
end

function Haptic.Play(kind)
	if not Haptic.Enabled or not Haptic._Types[kind] then
		return
	end
	local effect = GetEffect(kind)
	if effect then
		pcall(function()
			effect:Play()
		end)
	end
end

function Haptic.Click()
	Haptic.Play("Click")
end

function Haptic.Notify()
	Haptic.Play("Notify")
end

function Haptic.Success()
	Haptic.Play("Notify")
end

function Haptic.Error()
	Haptic.Play("Click")
end

function Haptic.SetEnabled(enabled)
	Haptic.Enabled = enabled == true
	if not Haptic.Enabled then
		for kind, effect in Haptic._Effects do
			pcall(effect.Destroy, effect)
			Haptic._Effects[kind] = nil
		end
	end
end

return Haptic
end function __FLINT_BUNDLE.d():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.d if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.d=v end return v.c end end do local function __modImpl()
local Capabilities = __FLINT_BUNDLE.a()
local Services = __FLINT_BUNDLE.c()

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
end function __FLINT_BUNDLE.e():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.e if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.e=v end return v.c end end do local function __modImpl()
local Signal = {}
Signal.__index = Signal

function Signal.new(name)
	return setmetatable({
		_Name = name,
		_Handlers = {},
		_NextId = 0,
	}, Signal)
end

function Signal:Connect(callback)
	assert(typeof(callback) == "function", "Signal callback must be a function")
	self._NextId += 1
	local id = self._NextId
	local connection = {
		Connected = true,
	}
	function connection:Disconnect()
		if not self.Connected then
			return
		end
		self.Connected = false
		self._Signal._Handlers[self._Id] = nil
	end
	connection._Signal = self
	connection._Id = id
	connection._Callback = callback
	self._Handlers[id] = connection
	return connection
end

function Signal:Once(callback)
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		callback(...)
	end)
	return connection
end

function Signal:Fire(...)
	local firstKey, firstConn = next(self._Handlers)
	if firstKey == nil then
		return
	end
	if next(self._Handlers, firstKey) == nil then
		if firstConn.Connected then
			local ok, err = pcall(firstConn._Callback, ...)
			if not ok then
				warn(
					"[FlintUI] Signal '" .. tostring(self._Name or "anonymous") .. "' handler failed: " .. tostring(err)
				)
			end
		end
		return
	end
	local snapshot = {}
	for _, connection in self._Handlers do
		if connection.Connected then
			snapshot[#snapshot + 1] = connection
		end
	end
	for _, connection in snapshot do
		if connection.Connected then
			local ok, err = pcall(connection._Callback, ...)
			if not ok then
				warn(
					"[FlintUI] Signal '" .. tostring(self._Name or "anonymous") .. "' handler failed: " .. tostring(err)
				)
			end
		end
	end
end

function Signal:Wait()
	local thread = coroutine.running()
	local connection
	connection = self:Connect(function(...)
		if connection then
			connection:Disconnect()
		end
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

function Signal:DisconnectAll()
	for _, connection in self._Handlers do
		connection.Connected = false
	end
	table.clear(self._Handlers)
end

return Signal
end function __FLINT_BUNDLE.f():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.f if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.f=v end return v.c end end do local function __modImpl()
local Capabilities = __FLINT_BUNDLE.a()
local Filesystem = __FLINT_BUNDLE.e()
local Signal = __FLINT_BUNDLE.f()

local Icons = {
	Module = nil,
	Loaded = false,
	Loading = false,
	Error = nil,
	Type = "lucide",
	URL = "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua",
	WarnOnError = true,
	Ready = Signal.new("IconsReady"),
	_Pending = {},
	_Cache = {},
	_Fallback = {
		x = "×",
		["x-circle"] = "×",
		check = "✓",
		["check-circle"] = "✓",
		["circle-check"] = "✓",
		plus = "+",
		minus = "-",
		["chevron-down"] = "▾",
		["chevron-up"] = "▴",
		["chevron-left"] = "‹",
		["chevron-right"] = "›",
		["chevrons-up-down"] = "↕",
		search = "⌕",
		["search-large"] = "⌕",
		settings = "⚙",
		["settings-2"] = "⚙",
		cog = "⚙",
		key = "K",
		["key-round"] = "K",
		lock = "L",
		["lock-open"] = "U",
		shield = "◆",
		["shield-check"] = "◆",
		["shield-alert"] = "◆",
		bell = "!",
		["bell-ring"] = "!",
		info = "i",
		warning = "!",
		["triangle-alert"] = "!",
		["alert-circle"] = "!",
		trash = "X",
		copy = "□",
		home = "H",
		house = "H",
		sparkles = "✦",
		star = "★",
		heart = "♥",
		eye = "o",
		["eye-off"] = "—",
		sun = "☀",
		moon = "☾",
		["sun-moon"] = "◐",
		user = "●",
		users = "●●",
		image = "▣",
		code = "</>",
		terminal = ">_",
		sliders = "≡",
		["sliders-horizontal"] = "≡",
		palette = "◉",
		["palette-2"] = "◉",
		["arrow-right"] = "→",
		["arrow-left"] = "←",
		["arrow-up"] = "↑",
		["arrow-down"] = "↓",
		refresh = "↻",
		restart = "↻",
		play = "▶",
		pause = "❚❚",
		zap = "⚡",
		flame = "▲",
		crown = "♛",
		tag = "#",
		loader = "◌",
		box = "■",
		layers = "☰",
		filter = "▽",
		clock = "◔",
		globe = "◎",
		["log-out"] = "↪",
		["move-diagonal"] = "◢",
		["move-vertical"] = "↕",
		fingerprint = "◈",
		["id-card"] = "▭",
		["toggle-left"] = "◐",
		["square-check"] = "☑",
		keyboard = "⌨",
		["bar-chart-3"] = "▂▄▆",
		activity = "∿",
		gauge = "◔",
		list = "☰",
		["align-left"] = "≡",
		type = "T",
		["layout-grid"] = "▦",
		["columns-2"] = "◫",
		["rows-2"] = "⬒",
		["app-window"] = "▭",
		["external-link"] = "↗",
		["cloud-download"] = "↓",
		puzzle = "◇",
		command = "⌘",
		bookmark = "⚑",
		link = "∞",
		hash = "#",
		["mouse-pointer-click"] = "▸",
		["text-cursor-input"] = "I",
	},
}

local function ParseIcon(icon)
	if typeof(icon) ~= "string" then
		return nil, ""
	end
	local pack, name = string.match(icon, "^([%w_%-]+):(.+)$")
	if pack then
		return pack, name
	end
	return nil, icon
end

function Icons.FallbackGlyph(icon)
	local _, name = ParseIcon(icon)
	if name == nil or name == "" then
		return "?"
	end
	local lower = string.lower(name)
	if Icons._Fallback[lower] then
		return Icons._Fallback[lower]
	end
	local tail = string.match(lower, "([%w]+)$") or lower
	if Icons._Fallback[tail] then
		return Icons._Fallback[tail]
	end
	local ok, first = pcall(function()
		local offset = utf8.offset(name, 2)
		if offset then
			return string.upper(string.sub(name, 1, offset - 1))
		end
		return string.upper(string.sub(name, 1, 1))
	end)
	return ok and first or "?"
end

local function Adopt(module, iconType)
	if typeof(module) ~= "table" or typeof(module.Icon) ~= "function" then
		return false, "Icon module is missing Icon()"
	end
	Icons.Module = module
	Icons.Type = iconType or Icons.Type
	Icons.Loaded = true
	Icons.Loading = false
	Icons.Error = nil
	pcall(function()
		if typeof(module.SetIconsType) == "function" then
			module.SetIconsType(Icons.Type)
		end
	end)
	for packName, icons in Icons._Pending do
		pcall(function()
			if typeof(module.AddIcons) == "function" then
				module.AddIcons(packName, icons)
			end
		end)
	end
	table.clear(Icons._Pending)
	table.clear(Icons._Cache)
	Icons.Ready:Fire(module)
	return true, nil
end

local function LoadSource(source, iconType)
	if typeof(source) ~= "string" or source == "" then
		return false, "Empty icon source"
	end
	if not Capabilities.Loadstring then
		return false, "loadstring is unavailable"
	end
	local chunk, compileError = loadstring(source, "=FlintUI.Icons")
	if not chunk then
		return false, tostring(compileError)
	end
	local ok, result = pcall(chunk)
	if not ok then
		return false, tostring(result)
	end
	return Adopt(result, iconType)
end

function Icons.Load(options)
	options = options or {}
	if options.Type then
		Icons.Type = options.Type
	end
	if options.URL then
		Icons.URL = options.URL
	end
	if options.WarnOnError ~= nil then
		Icons.WarnOnError = options.WarnOnError
	end
	if options.Module then
		return Adopt(options.Module, Icons.Type)
	end
	if Icons.Loading or (Icons.Loaded and not options.Reload) then
		return true, nil
	end
	Icons.Loading = true
	Icons.Error = nil
	if typeof(options.Source) == "string" then
		local ok, err = LoadSource(options.Source, Icons.Type)
		if not ok then
			Icons.Loading = false
			Icons.Error = err
			if Icons.WarnOnError then
				warn("[FlintUI] Footagesus Icons failed to load: " .. tostring(err))
			end
			Icons.Ready:Fire(nil)
		end
		return ok, err
	end
	local url = options.URL or Icons.URL
	task.spawn(function()
		local source = Filesystem.HttpGet(url)
		if not source then
			Icons.Loading = false
			Icons.Error = "HTTP request failed"
			if Icons.WarnOnError then
				warn("[FlintUI] Footagesus Icons could not be fetched; using fallback glyphs")
			end
			Icons.Ready:Fire(nil)
			return
		end
		local ok, err = LoadSource(source, Icons.Type)
		if not ok then
			Icons.Loading = false
			Icons.Error = err
			if Icons.WarnOnError then
				warn("[FlintUI] Footagesus Icons failed to load: " .. tostring(err))
			end
			Icons.Ready:Fire(nil)
		end
	end)
	return true, nil
end

function Icons.SetType(iconType)
	if typeof(iconType) ~= "string" then
		return
	end
	Icons.Type = iconType
	if Icons.Module then
		pcall(function()
			if typeof(Icons.Module.SetIconsType) == "function" then
				Icons.Module.SetIconsType(iconType)
			end
		end)
	end
end

function Icons.Register(packName, icons)
	if typeof(packName) ~= "string" or typeof(icons) ~= "table" then
		return false
	end
	table.clear(Icons._Cache)
	if Icons.Module and typeof(Icons.Module.AddIcons) == "function" then
		local ok = pcall(Icons.Module.AddIcons, packName, icons)
		return ok
	end
	Icons._Pending[packName] = icons
	return true
end

local function NormalizeResult(first, second, iconType, depth)
	if typeof(first) == "string" then
		if
			string.find(first, "rbxasset", 1, true)
			or string.find(first, "rbxthumb", 1, true)
			or string.find(first, "http", 1, true)
		then
			return {
				Direct = first,
			}
		end
		return nil
	end
	if typeof(first) ~= "table" then
		if typeof(second) == "string" and depth == 0 then
			return {
				Direct = second,
			}
		end
		return nil
	end
	local sheet = first[1] or first.Sheet or first.Image
	local data = first[2] or second or first.Data
	if typeof(sheet) == "number" then
		sheet = "rbxassetid://" .. tostring(sheet)
	end
	if typeof(sheet) ~= "string" then
		return nil
	end
	if typeof(data) ~= "table" then
		return {
			Direct = sheet,
		}
	end
	local normalized = {
		Sheet = sheet,
		RectSize = data.ImageRectSize or Vector2.new(0, 0),
		RectOffset = data.ImageRectPosition or Vector2.new(0, 0),
		Parts = nil,
	}
	if typeof(data.Parts) == "table" and depth == 0 then
		local parts = {}
		for index = 1, #data.Parts do
			local partName = data.Parts[index]
			local okPart, partFirst, partSecond = pcall(Icons.Module.Icon, partName, iconType, true)
			if okPart then
				local partData = NormalizeResult(partFirst, partSecond, iconType, 1)
				if partData then
					parts[#parts + 1] = partData
				end
			end
		end
		if #parts > 0 then
			normalized.Parts = parts
		end
	end
	return normalized
end

function Icons.Resolve(icon, iconType)
	if typeof(icon) == "number" then
		return {
			Direct = "rbxassetid://" .. tostring(icon),
		}
	end
	if typeof(icon) ~= "string" or icon == "" then
		return nil
	end
	local lower = string.lower(icon)
	if
		string.find(lower, "rbxasset://", 1, true)
		or string.find(lower, "rbxassetid://", 1, true)
		or string.find(lower, "rbxthumb://", 1, true)
		or string.find(lower, "http://", 1, true)
		or string.find(lower, "https://", 1, true)
		or string.find(lower, "data:", 1, true)
	then
		return {
			Direct = icon,
		}
	end
	local module = Icons.Module
	if not module or typeof(module.Icon) ~= "function" then
		return nil
	end
	local pack, _ = ParseIcon(icon)
	local targetType = pack or iconType or Icons.Type
	local cacheKey = tostring(targetType) .. ":" .. icon
	local cached = Icons._Cache[cacheKey]
	if cached ~= nil then
		return cached ~= false and cached or nil
	end
	local ok, first, second = pcall(module.Icon, icon, targetType, true)
	if not ok then
		Icons._Cache[cacheKey] = false
		return nil
	end
	local normalized = NormalizeResult(first, second, targetType, 0)
	if normalized then
		Icons._Cache[cacheKey] = normalized
		return normalized
	end
	if typeof(module.GetIcon) == "function" then
		local okGet, direct = pcall(module.GetIcon, icon, targetType)
		if okGet and typeof(direct) == "string" and direct ~= "" then
			local entry = {
				Direct = direct,
			}
			Icons._Cache[cacheKey] = entry
			return entry
		end
	end
	Icons._Cache[cacheKey] = false
	return nil
end

return Icons
end function __FLINT_BUNDLE.g():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.g if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.g=v end return v.c end end do local function __modImpl()
local Services = __FLINT_BUNDLE.c()

local Util = {}
local guidCounter = 0

function Util.GenerateGUID()
	guidCounter += 1
	local ok, guid = pcall(function()
		return Services.HttpService:GenerateGUID(false)
	end)
	if ok and typeof(guid) == "string" then
		return guid
	end
	return string.format("flint-%d-%d-%d", os.time(), math.random(100000, 999999), guidCounter)
end

function Util.IsFinite(value)
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function Util.Clamp(value, minValue, maxValue)
	if value < minValue then
		return minValue
	elseif value > maxValue then
		return maxValue
	end
	return value
end

function Util.Lerp(a, b, alpha)
	return a + (b - a) * alpha
end

function Util.RoundToStep(value, minValue, maxValue, step)
	if not Util.IsFinite(value) then
		value = minValue
	end
	value = Util.Clamp(value, minValue, maxValue)
	if Util.IsFinite(step) and step > 0 then
		local steps = math.floor((value - minValue) / step + 0.5)
		value = minValue + steps * step
		value = Util.Clamp(value, minValue, maxValue)
		local decimals = math.clamp(-math.floor(math.log10(step) + 0.000001), 0, 6)
		local scale = 10 ^ decimals
		value = math.floor(value * scale + 0.5) / scale
	end
	return value
end

function Util.AutoStep(span)
	if span >= 100 then
		return 1
	elseif span >= 10 then
		return 0.5
	elseif span >= 1 then
		return 0.01
	end
	return 0.001
end

function Util.TrimNumber(value, decimals)
	local places = decimals or 2
	local text = string.format("%." .. tostring(places) .. "f", value)
	if not string.find(text, ".", 1, true) then
		return text
	end
	text = string.gsub(text, "0+$", "")
	text = string.gsub(text, "%.$", "")
	if text == "-0" then
		text = "0"
	end
	return text
end

function Util.FormatNumber(value, decimals)
	if not Util.IsFinite(value) then
		return tostring(value)
	end
	local text
	if decimals then
		text = string.format("%." .. tostring(decimals) .. "f", value)
	elseif math.abs(value - math.floor(value + 0.5)) < 0.000001 then
		text = string.format("%d", math.floor(value + 0.5))
	else
		text = Util.TrimNumber(value, 2)
	end
	local sign = ""
	if string.sub(text, 1, 1) == "-" then
		sign = "-"
		text = string.sub(text, 2)
	end
	local integerPart, decimalPart = string.match(text, "^(%d+)(.*)$")
	local formatted = string.reverse(string.gsub(string.reverse(integerPart or text), "(%d%d%d)", "%1,"))
	if string.sub(formatted, 1, 1) == "," then
		formatted = string.sub(formatted, 2)
	end
	return sign .. formatted .. (decimalPart or "")
end

function Util.Trim(text)
	if typeof(text) ~= "string" then
		return ""
	end
	text = string.gsub(text, "^%s+", "")
	text = string.gsub(text, "%s+$", "")
	return text
end

function Util.DeriveFlag(title)
	if typeof(title) ~= "string" then
		return "Flag"
	end
	local parts = {}
	for word in string.gmatch(title, "%w+") do
		parts[#parts + 1] = string.upper(string.sub(word, 1, 1)) .. string.sub(word, 2)
	end
	local flag = table.concat(parts)
	if flag == "" then
		return "Flag"
	end
	return flag
end

function Util.SanitizeFileName(name, fallback)
	local cleaned = string.gsub(tostring(name or ""), "[^%w%-%_%. ]", "")
	cleaned = Util.Trim(cleaned)
	cleaned = string.gsub(cleaned, "%s+", "_")
	if cleaned == "" or cleaned == "." or cleaned == ".." then
		return fallback or "flintui"
	end
	return string.sub(cleaned, 1, 64)
end

function Util.DeepCopy(value, seen)
	if typeof(value) ~= "table" then
		return value
	end
	seen = seen or {}
	if seen[value] then
		return seen[value]
	end
	local copy = {}
	seen[value] = copy
	for key, item in value do
		copy[Util.DeepCopy(key, seen)] = Util.DeepCopy(item, seen)
	end
	return copy
end

function Util.ToColor3(value, depth)
	depth = depth or 0
	if depth > 4 then
		warn("[FlintUI] Color resolution exceeded depth for " .. tostring(value))
		return nil
	end
	local valueType = typeof(value)
	if valueType == "Color3" then
		return value
	end
	if valueType == "string" then
		local hex = string.match(value, "^#?(%x%x%x%x%x%x)$")
		if hex then
			return Color3.fromHex("#" .. hex)
		end
		local short = string.match(value, "^#?(%x%x%x)$")
		if short then
			local expanded = string.sub(short, 1, 1)
				.. string.sub(short, 1, 1)
				.. string.sub(short, 2, 2)
				.. string.sub(short, 2, 2)
				.. string.sub(short, 3, 3)
				.. string.sub(short, 3, 3)
			return Color3.fromHex("#" .. expanded)
		end
		return nil
	end
	if valueType == "table" then
		if value.Color ~= nil and value.Color ~= value then
			return Util.ToColor3(value.Color, depth + 1)
		end
		local r = value.R or value.r or value[1]
		local g = value.G or value.g or value[2]
		local b = value.B or value.b or value[3]
		if Util.IsFinite(r) and Util.IsFinite(g) and Util.IsFinite(b) then
			if r > 1 or g > 1 or b > 1 then
				return Color3.fromRGB(r, g, b)
			end
			return Color3.new(r, g, b)
		end
	end
	return nil
end

function Util.ToHex(color)
	if typeof(color) ~= "Color3" then
		return "#FFFFFF"
	end
	local ok, hex = pcall(function()
		return color:ToHex()
	end)
	if ok and typeof(hex) == "string" then
		return "#" .. string.upper(hex)
	end
	return string.format(
		"#%02X%02X%02X",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5)
	)
end

function Util.Luminance(color)
	local function linear(channel)
		if channel <= 0.03928 then
			return channel / 12.92
		end
		return ((channel + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * linear(color.R) + 0.7152 * linear(color.G) + 0.0722 * linear(color.B)
end

function Util.ContrastText(color, lightColor, darkColor)
	local light = lightColor or Color3.fromHex("#FFFFFF")
	local dark = darkColor or Color3.fromHex("#0B1020")
	if Util.Luminance(color) > 0.48 then
		return dark
	end
	return light
end

function Util.LerpColor(a, b, alpha)
	return a:Lerp(b, math.clamp(alpha, 0, 1))
end

function Util.Shade(color, amount)
	local target = Util.Luminance(color) > 0.5 and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
	return color:Lerp(target, math.clamp(amount, 0, 1))
end

local mouseNames = {
	[Enum.UserInputType.MouseButton1] = "MB1",
	[Enum.UserInputType.MouseButton2] = "MB2",
	[Enum.UserInputType.MouseButton3] = "MB3",
}

function Util.KeyName(value)
	if typeof(value) ~= "EnumItem" or value == Enum.KeyCode.Unknown then
		return "None"
	end
	return mouseNames[value] or value.Name
end

function Util.NormalizeKey(value)
	if typeof(value) == "EnumItem" then
		if value.EnumType == Enum.KeyCode or value.EnumType == Enum.UserInputType then
			return value
		end
		return Enum.KeyCode.Unknown
	end
	if typeof(value) == "string" then
		local okKey, key = pcall(function()
			return Enum.KeyCode[value]
		end)
		if okKey and key then
			return key
		end
		local okMouse, mouse = pcall(function()
			return Enum.UserInputType[value]
		end)
		if okMouse and mouse and mouseNames[mouse] then
			return mouse
		end
	end
	return Enum.KeyCode.Unknown
end

function Util.IsClickInput(input)
	local inputType = input.UserInputType
	return inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch
end

function Util.SafeCall(label, callback, ...)
	if typeof(callback) ~= "function" then
		return true, nil
	end
	local results = table.pack(pcall(callback, ...))
	if not results[1] then
		warn("[FlintUI] " .. tostring(label or "Callback") .. " failed: " .. tostring(results[2]))
		return false, nil
	end
	return true, table.unpack(results, 2, results.n)
end

function Util.IsLight(color)
	return Util.Luminance(color) > 0.5
end

function Util.GetHWID()
	if Util._HWID then
		return Util._HWID
	end
	local function Clean(value)
		if typeof(value) ~= "string" then
			return nil
		end
		local text = Util.Trim(value)
		if text == "" then
			return nil
		end
		return text
	end
	local value = nil
	local ok, result = pcall(function()
		if typeof(gethwid) == "function" then
			return gethwid()
		end
		if typeof(get_hwid) == "function" then
			return get_hwid()
		end
		if typeof(hwid) == "function" then
			return hwid()
		end
		if typeof(syn) == "table" and typeof(syn.get_hwid) == "function" then
			return syn.get_hwid()
		end
		return nil
	end)
	if ok then
		value = Clean(result)
	end
	if not value then
		local okClient, clientId = pcall(function()
			return game:GetService("RbxAnalyticsService"):GetClientId()
		end)
		if okClient then
			value = Clean(clientId)
		end
	end
	Util._HWID = value or "Unavailable"
	return Util._HWID
end

function Util.Debounce(fn, waitSeconds)
	local token = 0
	return function(...)
		token += 1
		local current = token
		local args = table.pack(...)
		task.delay(waitSeconds or 0.15, function()
			if current == token then
				fn(table.unpack(args, 1, args.n))
			end
		end)
	end
end

function Util.Throttle(fn, intervalSeconds)
	local lastCall = 0
	local interval = intervalSeconds or 0.1
	return function(...)
		local now = os.clock()
		if now - lastCall >= interval then
			lastCall = now
			return fn(...)
		end
		return nil
	end
end

return Util
end function __FLINT_BUNDLE.h():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.h if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.h=v end return v.c end end do local function __modImpl()
local function C(hex, transparency)
	return {
		Color = Color3.fromHex(hex),
		Transparency = transparency or 0,
	}
end

local function Extend(base, overrides)
	local theme = table.clone(base)
	for key, value in overrides do
		theme[key] = value
	end
	return theme
end

local MacOSDark = {
	Backdrop = C("#0D111B", 0.14),
	BackdropTop = C("#1B2338", 0.14),
	BackdropBottom = C("#0B0E17", 0.10),
	Panel = C("#131826", 0.16),
	PanelTop = C("#1C2338", 0.16),
	PanelBottom = C("#101420", 0.20),
	Card = C("#FFFFFF", 0.92),
	CardHover = C("#FFFFFF", 0.86),
	CardBorder = C("#FFFFFF", 0.84),
	CardBorderHover = C("#FFFFFF", 0.70),
	SidebarPill = C("#FFFFFF", 0.91),
	SidebarPillBorder = C("#FFFFFF", 0.84),
	Text = C("#F7F9FF", 0),
	TextSecondary = C("#E2E8F8", 0.26),
	TextMuted = C("#CBD5EE", 0.44),
	TextOnAccent = C("#FFFFFF", 0),
	Icon = C("#F5F7FF", 0.16),
	Accent = C("#0A84FF", 0),
	Accent2 = C("#64D2FF", 0),
	AccentSoft = C("#0A84FF", 0.82),
	AccentBorder = C("#0A84FF", 0.52),
	AccentGlow = C("#0A84FF", 0.62),
	Danger = C("#FF453A", 0),
	DangerSoft = C("#FF453A", 0.82),
	DangerBorder = C("#FF453A", 0.50),
	Success = C("#30D158", 0),
	SuccessSoft = C("#30D158", 0.82),
	SuccessBorder = C("#30D158", 0.50),
	Warning = C("#FFD60A", 0),
	WarningSoft = C("#FFD60A", 0.82),
	WarningBorder = C("#FFD60A", 0.50),
	Info = C("#64D2FF", 0),
	InfoSoft = C("#64D2FF", 0.82),
	InfoBorder = C("#64D2FF", 0.50),
	Field = C("#FFFFFF", 0.91),
	FieldBorder = C("#FFFFFF", 0.85),
	FieldFocus = C("#0A84FF", 0.25),
	Placeholder = C("#F5F7FF", 0.58),
	Track = C("#FFFFFF", 0.86),
	Knob = C("#FFFFFF", 0),
	Button = C("#FFFFFF", 0.92),
	ButtonHover = C("#FFFFFF", 0.86),
	ButtonBorder = C("#FFFFFF", 0.84),
	Separator = C("#FFFFFF", 0.89),
	Shadow = C("#000000", 0.52),
	Overlay = C("#000000", 0.42),
	Sheen = C("#FFFFFF", 0.90),
	CodeBg = C("#05070C", 0.32),
	CodeText = C("#DCE6FF", 0),
	SwitchOff = C("#FFFFFF", 0.85),
	SwitchBorder = C("#FFFFFF", 0.80),
	Menu = C("#121622", 0.16),
	MenuBorder = C("#FFFFFF", 0.82),
	Dock = C("#11141E", 0.18),
	AmbientA = C("#0A84FF", 0.58),
	AmbientB = C("#BF5AF2", 0.62),
	AmbientC = C("#64D2FF", 0.66),
	MacRed = C("#FF5F57", 0),
	MacYellow = C("#FEBC2E", 0),
	MacGreen = C("#28C840", 0),
	GlassHighlight = C("#FFFFFF", 0.76),
	GlassEdge = C("#000000", 0.72),
	KeyBg = C("#FFFFFF", 0.91),
	KeyBorder = C("#FFFFFF", 0.84),
	Tooltip = C("#11141E", 0.10),
	TooltipText = C("#F5F7FF", 0),
	ScrollThumb = C("#FFFFFF", 0.62),
	White = C("#FFFFFF", 0),
	Black = C("#000000", 0),
}

local MacOSLight = {
	Backdrop = C("#EEF2FA", 0.14),
	BackdropTop = C("#FFFFFF", 0.16),
	BackdropBottom = C("#DDE5F4", 0.18),
	Panel = C("#FFFFFF", 0.28),
	PanelTop = C("#FFFFFF", 0.22),
	PanelBottom = C("#F0F3FA", 0.30),
	Card = C("#FFFFFF", 0.58),
	CardHover = C("#FFFFFF", 0.44),
	CardBorder = C("#0B1020", 0.88),
	CardBorderHover = C("#007AFF", 0.55),
	SidebarPill = C("#FFFFFF", 0.40),
	SidebarPillBorder = C("#FFFFFF", 0.16),
	Text = C("#0B1020", 0),
	TextSecondary = C("#0B1020", 0.42),
	TextMuted = C("#0B1020", 0.62),
	TextOnAccent = C("#FFFFFF", 0),
	Icon = C("#0B1020", 0.22),
	Accent = C("#007AFF", 0),
	Accent2 = C("#32ADE6", 0),
	AccentSoft = C("#007AFF", 0.86),
	AccentBorder = C("#007AFF", 0.42),
	AccentGlow = C("#007AFF", 0.72),
	Danger = C("#FF3B30", 0),
	DangerSoft = C("#FF3B30", 0.86),
	DangerBorder = C("#FF3B30", 0.45),
	Success = C("#248A3D", 0),
	SuccessSoft = C("#34C759", 0.84),
	SuccessBorder = C("#34C759", 0.45),
	Warning = C("#B25000", 0),
	WarningSoft = C("#FF9500", 0.84),
	WarningBorder = C("#FF9500", 0.45),
	Info = C("#0071A4", 0),
	InfoSoft = C("#32ADE6", 0.84),
	InfoBorder = C("#32ADE6", 0.45),
	Field = C("#FFFFFF", 0.48),
	FieldBorder = C("#0B1020", 0.86),
	FieldFocus = C("#007AFF", 0.30),
	Placeholder = C("#0B1020", 0.58),
	Track = C("#0B1020", 0.86),
	Knob = C("#FFFFFF", 0),
	Button = C("#FFFFFF", 0.52),
	ButtonHover = C("#FFFFFF", 0.32),
	ButtonBorder = C("#FFFFFF", 0.20),
	Separator = C("#0B1020", 0.88),
	Shadow = C("#0B1220", 0.72),
	Overlay = C("#050810", 0.48),
	Sheen = C("#FFFFFF", 0.55),
	CodeBg = C("#0B1220", 0.04),
	CodeText = C("#E6EDF7", 0),
	SwitchOff = C("#0B1020", 0.82),
	SwitchBorder = C("#0B1020", 0.86),
	Menu = C("#FFFFFF", 0.20),
	MenuBorder = C("#FFFFFF", 0.10),
	Dock = C("#FFFFFF", 0.18),
	AmbientA = C("#64D2FF", 0.62),
	AmbientB = C("#BF5AF2", 0.66),
	AmbientC = C("#FF9F0A", 0.72),
	MacRed = C("#FF5F57", 0),
	MacYellow = C("#FEBC2E", 0),
	MacGreen = C("#28C840", 0),
	GlassHighlight = C("#FFFFFF", 0.20),
	GlassEdge = C("#0B1020", 0.86),
	KeyBg = C("#FFFFFF", 0.50),
	KeyBorder = C("#0B1020", 0.84),
	Tooltip = C("#FFFFFF", 0.12),
	TooltipText = C("#0B1020", 0),
	ScrollThumb = C("#0B1020", 0.55),
	White = C("#FFFFFF", 0),
	Black = C("#000000", 0),
}

local Themes = {
	["macOS Dark"] = MacOSDark,
	["macOS Light"] = MacOSLight,
	["iOS Dark"] = Extend(MacOSDark, {
		Backdrop = C("#0A0C18", 0.12),
		BackdropTop = C("#20264F", 0.24),
		BackdropBottom = C("#070914", 0.06),
		Panel = C("#10152A", 0.18),
		PanelTop = C("#1A2040", 0.20),
		PanelBottom = C("#090D1C", 0.26),
		Card = C("#FFFFFF", 0.93),
		Accent = C("#5E5CE6", 0),
		Accent2 = C("#BF5AF2", 0),
		AccentSoft = C("#5E5CE6", 0.82),
		AccentBorder = C("#5E5CE6", 0.50),
		AccentGlow = C("#5E5CE6", 0.62),
		FieldFocus = C("#5E5CE6", 0.25),
		AmbientA = C("#5E5CE6", 0.56),
		AmbientB = C("#FF375F", 0.68),
		AmbientC = C("#64D2FF", 0.62),
	}),
	["iOS Light"] = Extend(MacOSLight, {
		Backdrop = C("#F2F4FF", 0.16),
		BackdropTop = C("#FFFFFF", 0.18),
		BackdropBottom = C("#E3E8FF", 0.20),
		Panel = C("#FFFFFF", 0.32),
		PanelTop = C("#FFFFFF", 0.24),
		PanelBottom = C("#F2F4FF", 0.34),
		Accent = C("#5E5CE6", 0),
		Accent2 = C("#BF5AF2", 0),
		AccentSoft = C("#5E5CE6", 0.86),
		AccentBorder = C("#5E5CE6", 0.42),
		AccentGlow = C("#5E5CE6", 0.72),
		CardBorderHover = C("#5E5CE6", 0.55),
		FieldFocus = C("#5E5CE6", 0.30),
		AmbientA = C("#5E5CE6", 0.64),
		AmbientB = C("#FF375F", 0.68),
		AmbientC = C("#64D2FF", 0.62),
	}),
	Midnight = Extend(MacOSDark, {
		Backdrop = C("#050A18", 0.16),
		BackdropTop = C("#0F2447", 0.34),
		BackdropBottom = C("#03060F", 0.10),
		Panel = C("#081226", 0.24),
		PanelTop = C("#10264A", 0.28),
		PanelBottom = C("#050C1B", 0.34),
		Accent = C("#64D2FF", 0),
		Accent2 = C("#0A84FF", 0),
		AccentSoft = C("#64D2FF", 0.82),
		AccentBorder = C("#64D2FF", 0.52),
		AccentGlow = C("#64D2FF", 0.62),
		FieldFocus = C("#64D2FF", 0.25),
		AmbientA = C("#0A84FF", 0.55),
		AmbientB = C("#5E5CE6", 0.66),
		AmbientC = C("#30D158", 0.70),
	}),
	Aurora = Extend(MacOSDark, {
		Backdrop = C("#07110F", 0.18),
		BackdropTop = C("#123A31", 0.34),
		BackdropBottom = C("#040A09", 0.10),
		Panel = C("#0A1A17", 0.24),
		PanelTop = C("#13332C", 0.28),
		PanelBottom = C("#06110F", 0.34),
		Accent = C("#30D158", 0),
		Accent2 = C("#63E6E2", 0),
		AccentSoft = C("#30D158", 0.82),
		AccentBorder = C("#30D158", 0.50),
		AccentGlow = C("#30D158", 0.60),
		FieldFocus = C("#30D158", 0.25),
		AmbientA = C("#30D158", 0.60),
		AmbientB = C("#00C8B3", 0.64),
		AmbientC = C("#64D2FF", 0.68),
	}),
	Sunset = Extend(MacOSDark, {
		Backdrop = C("#140C0A", 0.18),
		BackdropTop = C("#4A2318", 0.34),
		BackdropBottom = C("#0A0504", 0.10),
		Panel = C("#1C1210", 0.24),
		PanelTop = C("#3A2119", 0.28),
		PanelBottom = C("#0F0807", 0.34),
		Text = C("#FFF7ED", 0),
		TextSecondary = C("#FFF7ED", 0.36),
		TextMuted = C("#FFF7ED", 0.56),
		Accent = C("#FF9F0A", 0),
		Accent2 = C("#FF375F", 0),
		AccentSoft = C("#FF9F0A", 0.82),
		AccentBorder = C("#FF9F0A", 0.50),
		AccentGlow = C("#FF9F0A", 0.60),
		FieldFocus = C("#FF9F0A", 0.25),
		AmbientA = C("#FF9F0A", 0.58),
		AmbientB = C("#FF375F", 0.64),
		AmbientC = C("#BF5AF2", 0.68),
	}),
	Mint = Extend(MacOSDark, {
		Backdrop = C("#071212", 0.18),
		BackdropTop = C("#12403F", 0.34),
		BackdropBottom = C("#040A0A", 0.10),
		Panel = C("#0A1C1C", 0.24),
		PanelTop = C("#143B3B", 0.28),
		PanelBottom = C("#061111", 0.34),
		Accent = C("#63E6E2", 0),
		Accent2 = C("#30D158", 0),
		AccentSoft = C("#63E6E2", 0.82),
		AccentBorder = C("#63E6E2", 0.50),
		AccentGlow = C("#63E6E2", 0.60),
		FieldFocus = C("#63E6E2", 0.25),
		AmbientA = C("#63E6E2", 0.60),
		AmbientB = C("#30D158", 0.64),
		AmbientC = C("#64D2FF", 0.68),
	}),
	Violet = Extend(MacOSDark, {
		Backdrop = C("#100A18", 0.18),
		BackdropTop = C("#35205A", 0.34),
		BackdropBottom = C("#07040C", 0.10),
		Panel = C("#170F26", 0.24),
		PanelTop = C("#2D1C4C", 0.28),
		PanelBottom = C("#0C0715", 0.34),
		Accent = C("#BF5AF2", 0),
		Accent2 = C("#5E5CE6", 0),
		AccentSoft = C("#BF5AF2", 0.82),
		AccentBorder = C("#BF5AF2", 0.50),
		AccentGlow = C("#BF5AF2", 0.60),
		FieldFocus = C("#BF5AF2", 0.25),
		AmbientA = C("#BF5AF2", 0.58),
		AmbientB = C("#5E5CE6", 0.64),
		AmbientC = C("#FF375F", 0.68),
	}),
	Graphite = Extend(MacOSDark, {
		Backdrop = C("#0D0E11", 0.18),
		BackdropTop = C("#2A2C33", 0.34),
		BackdropBottom = C("#07080A", 0.10),
		Panel = C("#14161B", 0.24),
		PanelTop = C("#23262D", 0.28),
		PanelBottom = C("#0B0C10", 0.34),
		Accent = C("#AEAEB2", 0),
		Accent2 = C("#FFFFFF", 0),
		AccentSoft = C("#AEAEB2", 0.82),
		AccentBorder = C("#AEAEB2", 0.50),
		AccentGlow = C("#AEAEB2", 0.60),
		FieldFocus = C("#AEAEB2", 0.25),
		AmbientA = C("#8E8E93", 0.58),
		AmbientB = C("#48484A", 0.62),
		AmbientC = C("#AEAEB2", 0.68),
	}),
}

local Accents = {
	Blue = Color3.fromHex("#0A84FF"),
	Purple = Color3.fromHex("#BF5AF2"),
	Pink = Color3.fromHex("#FF375F"),
	Red = Color3.fromHex("#FF453A"),
	Orange = Color3.fromHex("#FF9F0A"),
	Yellow = Color3.fromHex("#FFD60A"),
	Green = Color3.fromHex("#30D158"),
	Mint = Color3.fromHex("#63E6E2"),
	Teal = Color3.fromHex("#40C8E0"),
	Cyan = Color3.fromHex("#64D2FF"),
	Indigo = Color3.fromHex("#5E5CE6"),
	Graphite = Color3.fromHex("#8E8E93"),
	White = Color3.fromHex("#FFFFFF"),
}

return {
	Themes = Themes,
	Accents = Accents,
	Order = {
		"macOS Dark",
		"macOS Light",
		"iOS Dark",
		"iOS Light",
		"Midnight",
		"Aurora",
		"Sunset",
		"Mint",
		"Violet",
		"Graphite",
	},
	AccentOrder = {
		"Blue",
		"Indigo",
		"Purple",
		"Pink",
		"Red",
		"Orange",
		"Yellow",
		"Green",
		"Mint",
		"Teal",
		"Cyan",
		"Graphite",
		"White",
	},
}
end function __FLINT_BUNDLE.i():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.i if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.i=v end return v.c end end do local function __modImpl()
local Signal = __FLINT_BUNDLE.f()
local Util = __FLINT_BUNDLE.h()
local ThemeData = __FLINT_BUNDLE.i()

local Theme = {
	Current = "macOS Dark",
	Themes = ThemeData.Themes,
	Order = ThemeData.Order,
	Accents = ThemeData.Accents,
	AccentOrder = ThemeData.AccentOrder,
	AccentOverride = nil,
	AccentName = nil,
	OnChange = Signal.new("Theme"),
	_Bindings = setmetatable({}, { __mode = "k" }),
}

local function MakeColor(color, transparency)
	return {
		Color = color,
		Transparency = transparency or 0,
	}
end

function Theme:Get(value)
	local valueType = typeof(value)
	if valueType == "Color3" then
		return MakeColor(value, 0)
	end
	if valueType == "table" then
		local color = Util.ToColor3(value)
		if color then
			return MakeColor(color, value.Transparency or 0)
		end
		return MakeColor(Color3.new(1, 1, 1), 1)
	end
	if valueType ~= "string" then
		return MakeColor(Color3.new(1, 1, 1), 0)
	end
	if
		self.AccentOverride
		and (
			value == "Accent"
			or value == "Accent2"
			or value == "AccentSoft"
			or value == "AccentBorder"
			or value == "AccentGlow"
			or value == "TextOnAccent"
		)
	then
		return self.AccentOverride[value]
	end
	local definition = self.Themes[self.Current] or self.Themes["macOS Dark"]
	local seen = {}
	local current = value
	while typeof(current) == "string" do
		if seen[current] then
			return MakeColor(Color3.new(1, 1, 1), 0)
		end
		seen[current] = true
		if self.AccentOverride and self.AccentOverride[current] then
			current = self.AccentOverride[current]
		else
			current = definition[current]
		end
		if current == nil then
			current = self.Themes["macOS Dark"][value]
			if current == nil then
				return MakeColor(Color3.new(1, 1, 1), 0)
			end
		end
	end
	if typeof(current) == "Color3" then
		return MakeColor(current, 0)
	end
	if typeof(current) == "table" then
		local color = Util.ToColor3(current)
		if color then
			return MakeColor(color, current.Transparency or 0)
		end
	end
	return MakeColor(Color3.new(1, 1, 1), 0)
end

function Theme:Color(value)
	return self:Get(value).Color
end

function Theme:Transparency(value)
	return self:Get(value).Transparency
end

local function ApplyBinding(entry, cache)
	local instance = entry.Instance
	if not instance then
		return
	end
	local function Resolve(token)
		if cache and typeof(token) == "string" then
			local cached = cache[token]
			if cached then
				return cached
			end
			local resolved = Theme:Get(token)
			cache[token] = resolved
			return resolved
		end
		return Theme:Get(token)
	end
	if entry.Kind == "glow" then
		local resolved = Resolve(entry.Value)
		local keypoints = {}
		for _, point in entry.Keypoints do
			keypoints[#keypoints + 1] =
				NumberSequenceKeypoint.new(point[1], math.clamp(point[2] + (entry.Extra or 0), 0, 1))
		end
		local ok = pcall(function()
			instance.Color = ColorSequence.new(resolved.Color)
			instance.Transparency = NumberSequence.new(keypoints)
			if entry.Rotation ~= nil then
				instance.Rotation = entry.Rotation
			end
		end)
		return ok
	end
	if entry.Kind == "gradient" then
		local first = Resolve(entry.A)
		local second = Resolve(entry.B)
		local ok = pcall(function()
			instance.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, first.Color),
				ColorSequenceKeypoint.new(1, second.Color),
			})
			local ramp = entry.TransparencyRamp
			if ramp then
				instance.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(
						0,
						math.clamp(first.Transparency + (entry.Extra or 0) + (ramp[1] or 0), 0, 1)
					),
					NumberSequenceKeypoint.new(
						1,
						math.clamp(second.Transparency + (entry.Extra or 0) + (ramp[2] or 0), 0, 1)
					),
				})
			end
		end)
		return ok
	end
	local resolved = Resolve(entry.Value)
	local transparency = math.clamp(resolved.Transparency + (entry.Extra or 0), 0, 1)
	local property = entry.Property
	local ok = pcall(function()
		if property == "BackgroundColor3" then
			instance.BackgroundColor3 = resolved.Color
			instance.BackgroundTransparency = transparency
		elseif property == "TextColor3" then
			instance.TextColor3 = resolved.Color
			instance.TextTransparency = transparency
		elseif property == "ImageColor3" then
			instance.ImageColor3 = resolved.Color
			instance.ImageTransparency = transparency
		elseif property == "Color" then
			instance.Color = resolved.Color
			pcall(function()
				instance.Transparency = transparency
			end)
		elseif property == "PlaceholderColor3" then
			instance.PlaceholderColor3 = resolved.Color
		elseif
			property == "BackgroundTransparency"
			or property == "TextTransparency"
			or property == "ImageTransparency"
			or property == "Transparency"
		then
			instance[property] = transparency
		else
			instance[property] = resolved.Color
		end
	end)
	return ok
end

function Theme:_SetEntry(instance, property, entry)
	local map = self._Bindings[instance]
	if not map then
		map = {}
		self._Bindings[instance] = map
	end
	map[property] = entry
end

function Theme:Bind(instance, property, value, extra)
	local entry = {
		Kind = "property",
		Instance = instance,
		Property = property,
		Value = value,
		Extra = extra or 0,
	}
	self:_SetEntry(instance, property, entry)
	ApplyBinding(entry)
	return self:Get(value)
end

function Theme:BindGradient(gradient, first, second, rotation, extra, transparencyRamp)
	local entry = {
		Kind = "gradient",
		Instance = gradient,
		Property = "Gradient",
		A = first,
		B = second,
		Extra = extra or 0,
		TransparencyRamp = transparencyRamp,
	}
	self:_SetEntry(gradient, "Gradient", entry)
	if rotation ~= nil then
		pcall(function()
			gradient.Rotation = rotation
		end)
	end
	ApplyBinding(entry)
	return entry
end

function Theme:BindGlow(gradient, value, rotation, keypoints, extra)
	local entry = {
		Kind = "glow",
		Instance = gradient,
		Property = "Glow",
		Value = value,
		Rotation = rotation,
		Keypoints = keypoints or {
			{ 0, 0.85 },
			{ 0.5, 0.95 },
			{ 1, 1 },
		},
		Extra = extra or 0,
	}
	self:_SetEntry(gradient, "Glow", entry)
	ApplyBinding(entry)
	return entry
end

function Theme:Unbind(instance, property)
	local map = self._Bindings[instance]
	if not map then
		return
	end
	if property then
		map[property] = nil
		if next(map) == nil then
			self._Bindings[instance] = nil
		end
	else
		self._Bindings[instance] = nil
	end
end

function Theme:Cleanup(root)
	if not root then
		return
	end
	self._Bindings[root] = nil
	local ok, descendants = pcall(function()
		return root:GetDescendants()
	end)
	if ok and typeof(descendants) == "table" then
		for _, descendant in descendants do
			self._Bindings[descendant] = nil
		end
	end
end

function Theme:Update()
	local dead = {}
	local cache = {}
	for instance, map in self._Bindings do
		local okParent, parent = pcall(function()
			return instance.Parent
		end)
		if not okParent or parent == nil then
			dead[#dead + 1] = instance
		else
			for _, entry in map do
				ApplyBinding(entry, cache)
			end
		end
	end
	for _, instance in dead do
		self._Bindings[instance] = nil
	end
end

function Theme:ClearBindings()
	table.clear(self._Bindings)
end

function Theme:SetTheme(name)
	if typeof(name) ~= "string" then
		return false
	end
	local target = nil
	for themeName in self.Themes do
		if string.lower(themeName) == string.lower(name) then
			target = themeName
			break
		end
	end
	if not target then
		warn("[FlintUI] Theme '" .. tostring(name) .. "' does not exist")
		return false
	end
	self.Current = target
	self.AccentOverride = nil
	self.AccentName = nil
	self:Update()
	self.OnChange:Fire(target)
	return true
end

function Theme:SetAccent(accent)
	local color = nil
	local accentName = nil
	if typeof(accent) == "string" then
		for name, value in self.Accents do
			if string.lower(name) == string.lower(accent) then
				color = value
				accentName = name
				break
			end
		end
		if not color then
			color = Util.ToColor3(accent)
		end
	elseif typeof(accent) == "Color3" then
		color = accent
	elseif typeof(accent) == "table" then
		color = Util.ToColor3(accent)
	end
	if not color then
		warn("[FlintUI] Accent '" .. tostring(accent) .. "' is not valid")
		return false
	end
	local lightAccent = color:Lerp(Color3.fromHex("#FFFFFF"), 0.28)
	self.AccentOverride = {
		Accent = MakeColor(color, 0),
		Accent2 = MakeColor(lightAccent, 0),
		AccentSoft = MakeColor(color, 0.82),
		AccentBorder = MakeColor(color, 0.50),
		AccentGlow = MakeColor(color, 0.62),
		TextOnAccent = MakeColor(Util.ContrastText(color, Color3.fromHex("#FFFFFF"), Color3.fromHex("#07101E")), 0),
	}
	self.AccentName = accentName
	self:Update()
	self.OnChange:Fire(self.Current)
	return true
end

function Theme:ToggleTheme()
	local lower = string.lower(self.Current)
	local target
	if string.find(lower, "light", 1, true) then
		local candidate = string.gsub(self.Current, "[Ll]ight", function(text)
			if text == "Light" then
				return "Dark"
			end
			return "dark"
		end)
		if self.Themes[candidate] then
			target = candidate
		end
	else
		local candidate = string.gsub(self.Current, "[Dd]ark", function(text)
			if text == "Dark" then
				return "Light"
			end
			return "light"
		end)
		if self.Themes[candidate] then
			target = candidate
		end
	end
	if not target then
		target = string.find(lower, "light", 1, true) and "macOS Dark" or "macOS Light"
	end
	return self:SetTheme(target)
end

function Theme:GetThemes()
	return table.clone(self.Order)
end

function Theme:GetAccents()
	return table.clone(self.AccentOrder)
end

return Theme
end function __FLINT_BUNDLE.j():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.j if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.j=v end return v.c end end do local function __modImpl()
local Services = __FLINT_BUNDLE.c()

local Anim = {
	ReducedMotion = false,
	_InfoCache = {},
}

local function GetInfo(duration, style, direction)
	local key = string.format("%.3f:%s:%s", duration, tostring(style), tostring(direction))
	local info = Anim._InfoCache[key]
	if not info then
		info = TweenInfo.new(duration, style, direction)
		Anim._InfoCache[key] = info
	end
	return info
end

function Anim.Tween(instance, duration, properties, style, direction)
	if not instance then
		return nil
	end
	duration = duration or 0.2
	if Anim.ReducedMotion and duration > 0.08 then
		duration = 0.08
	end
	style = style or Enum.EasingStyle.Quad
	direction = direction or Enum.EasingDirection.Out
	local ok, tween = pcall(function()
		local created = Services.TweenService:Create(instance, GetInfo(duration, style, direction), properties)
		created:Play()
		return created
	end)
	if ok then
		return tween
	end
	pcall(function()
		for property, value in properties do
			instance[property] = value
		end
	end)
	return nil
end

function Anim.Cancel(tween)
	if tween then
		pcall(function()
			tween:Cancel()
		end)
	end
end

function Anim.Set(instance, properties)
	if not instance then
		return
	end
	for property, value in properties do
		pcall(function()
			instance[property] = value
		end)
	end
end

function Anim.Scale(scaleObject, target, duration, style, direction)
	if not scaleObject then
		return nil
	end
	return Anim.Tween(scaleObject, duration or 0.2, {
		Scale = target,
	}, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out)
end

return Anim
end function __FLINT_BUNDLE.k():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.k if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.k=v end return v.c end end do local function __modImpl()
local Fonts = __FLINT_BUNDLE.b()
local Icons = __FLINT_BUNDLE.g()
local Theme = __FLINT_BUNDLE.j()

local Icon = {}

local function MakeImage(parent)
	local image = Instance.new("ImageLabel")
	image.Name = "Glyph"
	image.BackgroundTransparency = 1
	image.BorderSizePixel = 0
	image.Size = UDim2.fromScale(1, 1)
	image.Position = UDim2.fromScale(0, 0)
	image.ScaleType = Enum.ScaleType.Fit
	image.Parent = parent
	return image
end

local function MakeFallback(parent, glyph, colorSpec)
	local label = Instance.new("TextLabel")
	label.Name = "Fallback"
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Size = UDim2.fromScale(1, 1)
	label.Position = UDim2.fromScale(0, 0)
	label.Text = glyph
	label.FontFace = Fonts.Get("SemiBold")
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.RichText = false
	label.Parent = parent
	Theme:Bind(label, "TextColor3", colorSpec)
	return label
end

function Icon.Create(options)
	options = options or {}
	local size = options.Size or 18
	local width, height = size, size
	if typeof(size) == "Vector2" then
		width = size.X
		height = size.Y
	end
	local frame = Instance.new("Frame")
	frame.Name = options.Name or "Icon"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromOffset(width, height)
	frame.ClipsDescendants = false
	frame.Active = false

	local handle = {
		Instance = frame,
		Icon = options.Icon,
		Color = options.Color or "Icon",
		Colors = options.Colors,
		Type = options.Type,
		Alive = true,
		_Children = {},
		_ReadyConnection = nil,
	}

	local function Clear()
		for _, child in handle._Children do
			if child and child.Parent then
				child:Destroy()
			end
		end
		table.clear(handle._Children)
	end

	function handle.Render()
		if not handle.Alive then
			return
		end
		Clear()
		local resolved = Icons.Resolve(handle.Icon, handle.Type)
		local colors = handle.Colors
		if resolved then
			local primaryColor = colors and colors[1] or handle.Color
			local function AddImage(sheet, rectSize, rectOffset, colorSpec, zIndex)
				local image = MakeImage(frame)
				image.Image = sheet
				if rectSize and rectOffset and (rectSize.X > 0 or rectSize.Y > 0) then
					image.ImageRectSize = rectSize
					image.ImageRectOffset = rectOffset
				end
				image.ZIndex = zIndex
				Theme:Bind(image, "ImageColor3", colorSpec or primaryColor)
				handle._Children[#handle._Children + 1] = image
				return image
			end
			if resolved.Direct then
				AddImage(resolved.Direct, nil, nil, primaryColor, 1)
			elseif resolved.Sheet then
				AddImage(resolved.Sheet, resolved.RectSize, resolved.RectOffset, primaryColor, 1)
				if resolved.Parts then
					for index, part in resolved.Parts do
						local partColor = (colors and colors[index + 1]) or primaryColor
						if part.Direct then
							AddImage(part.Direct, nil, nil, partColor, index + 1)
						elseif part.Sheet then
							AddImage(part.Sheet, part.RectSize, part.RectOffset, partColor, index + 1)
						end
					end
				end
			end
			if #handle._Children == 0 then
				handle._Children[#handle._Children + 1] =
					MakeFallback(frame, Icons.FallbackGlyph(handle.Icon), primaryColor)
			end
		else
			handle._Children[#handle._Children + 1] =
				MakeFallback(frame, Icons.FallbackGlyph(handle.Icon), colors and colors[1] or handle.Color)
		end
	end

	function handle.SetColor(_, color)
		handle.Color = color
		handle.Render()
		return handle
	end

	function handle.SetSize(_, newSize)
		local w, h = newSize, newSize
		if typeof(newSize) == "Vector2" then
			w = newSize.X
			h = newSize.Y
		end
		frame.Size = UDim2.fromOffset(w, h)
		return handle
	end

	function handle.Set(_, icon, color)
		local iconChanged = handle.Icon ~= icon
		local colorChanged = color ~= nil and handle.Color ~= color
		handle.Icon = icon
		if color ~= nil then
			handle.Color = color
		end
		if iconChanged or colorChanged then
			handle.Render()
		end
		return handle
	end

	function handle.Destroy()
		if not handle.Alive then
			return
		end
		handle.Alive = false
		if handle._ReadyConnection then
			handle._ReadyConnection:Disconnect()
			handle._ReadyConnection = nil
		end
		Clear()
		if frame.Parent then
			frame:Destroy()
		end
	end

	if options.Parent then
		frame.Parent = options.Parent
	end
	handle.Render()
	if not Icons.Loaded then
		handle._ReadyConnection = Icons.Ready:Connect(function()
			if handle._ReadyConnection then
				handle._ReadyConnection:Disconnect()
				handle._ReadyConnection = nil
			end
			if handle.Alive then
				handle.Render()
			end
		end)
	end
	return handle
end

return Icon
end function __FLINT_BUNDLE.l():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.l if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.l=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()

local Primitives = {}

function Primitives.Create(className, properties, children)
	local object = Instance.new(className)
	local parent = nil
	if properties then
		for key, value in properties do
			if key == "Parent" then
				parent = value
			else
				pcall(function()
					object[key] = value
				end)
			end
		end
	end
	if children then
		for _, child in children do
			if child then
				child.Parent = object
			end
		end
	end
	if parent then
		object.Parent = parent
	end
	return object
end

function Primitives.Corner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 0)
	corner.Parent = instance
	return corner
end

function Primitives.Stroke(instance, token, thickness, extra, applyMode)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = applyMode or Enum.ApplyStrokeMode.Border
	stroke.Thickness = thickness or 1
	pcall(function()
		stroke.LineJoinMode = Enum.LineJoinMode.Round
	end)
	stroke.Parent = instance
	Theme:Bind(stroke, "Color", token or "CardBorder", extra or 0)
	return stroke
end

function Primitives.Gradient(instance, first, second, rotation, extra, transparencyRamp)
	local gradient = Instance.new("UIGradient")
	gradient.Parent = instance
	Theme:BindGradient(gradient, first or "Accent", second or "Accent2", rotation or 90, extra or 0, transparencyRamp)
	return gradient
end

function Primitives.GradientFill(instance, first, second, rotation, transparencyToken, extra)
	instance.BackgroundColor3 = Color3.new(1, 1, 1)
	local gradient = Instance.new("UIGradient")
	gradient.Parent = instance
	Theme:BindGradient(gradient, first or "PanelTop", second or "PanelBottom", rotation or 120, extra or 0)
	if transparencyToken then
		Theme:Bind(instance, "BackgroundTransparency", transparencyToken, extra or 0)
	end
	return gradient
end

function Primitives.AddGradientBackground(parent, radius, first, second, rotation, transparencyToken, zIndex)
	local bg = Instance.new("Frame")
	bg.Name = "GradientBg"
	bg.Size = UDim2.fromScale(1, 1)
	bg.Position = UDim2.fromScale(0, 0)
	bg.BackgroundColor3 = Color3.new(1, 1, 1)
	bg.BackgroundTransparency = 0
	bg.BorderSizePixel = 0
	bg.Active = false
	bg.ZIndex = zIndex or 0
	bg.Parent = parent
	if radius and radius > 0 then
		Primitives.Corner(bg, radius)
	end
	local gradient = Primitives.GradientFill(bg, first, second, rotation, transparencyToken)
	return bg, gradient
end

function Primitives.Shade(instance, topTransparency, bottomTransparency, rotation)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, topTransparency or 0),
		NumberSequenceKeypoint.new(1, bottomTransparency or 0),
	})
	gradient.Rotation = rotation or 90
	gradient.Parent = instance
	return gradient
end

function Primitives.AddBlurLayer(parent, radius, strength, zIndex)
	if not Capabilities.UIBlur then
		return nil, nil
	end
	local layer = Instance.new("Frame")
	layer.Name = "BlurLayer"
	layer.BackgroundTransparency = 1
	layer.BorderSizePixel = 0
	layer.Size = UDim2.fromScale(1, 1)
	layer.Position = UDim2.fromScale(0, 0)
	layer.Active = false
	layer.ZIndex = zIndex or parent.ZIndex
	layer.Parent = parent
	Primitives.Corner(layer, radius or 0)
	local ok, blur = pcall(Instance.new, "UIBlur")
	if not ok or not blur then
		layer:Destroy()
		return nil, nil
	end
	pcall(function()
		blur.Strength = strength or "Medium"
		blur.Color = Color3.new(1, 1, 1)
		blur.Transparency = 0
		blur.Parent = layer
	end)
	return layer, blur
end

function Primitives.Shadow(instance, token, blur, offsetY, spreadX, spreadY, transparency)
	if not Capabilities.UIShadow then
		return nil
	end
	local ok, shadow = pcall(Instance.new, "UIShadow")
	if not ok or not shadow then
		return nil
	end
	local configured = pcall(function()
		shadow.BlurRadius = UDim.new(0, blur or 32)
		shadow.Offset = UDim.new(0, 0, 0, offsetY or 14)
		shadow.Spread = UDim.new(0, spreadX or 0, 0, spreadY or 0)
		shadow.ZIndex = -1
		shadow.Parent = instance
	end)
	if not configured then
		pcall(shadow.Destroy, shadow)
		return nil
	end
	Theme:Bind(shadow, "Color", token or "Shadow", transparency or 0)
	return shadow
end

function Primitives.AddSheen(frame, radius, topTransparency, zIndex)
	local sheen = Instance.new("Frame")
	sheen.Name = "Sheen"
	sheen.BackgroundColor3 = Color3.new(1, 1, 1)
	sheen.BackgroundTransparency = 0
	sheen.BorderSizePixel = 0
	sheen.Size = UDim2.new(1, 0, 0.46, 0)
	sheen.Position = UDim2.fromScale(0, 0)
	sheen.Active = false
	sheen.ZIndex = zIndex or ((frame.ZIndex or 1) + 1)
	sheen.Parent = frame
	Primitives.Corner(sheen, radius or 0)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, topTransparency or 0.88),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Rotation = 90
	gradient.Parent = sheen
	return sheen
end

function Primitives.GlassPanel(options)
	options = options or {}
	local radius = options.Radius or 20
	local frame = Primitives.Create(options.ClassName or "Frame", {
		Name = options.Name or "Glass",
		Size = options.Size or UDim2.fromScale(1, 1),
		Position = options.Position,
		AnchorPoint = options.AnchorPoint,
		AutomaticSize = options.AutomaticSize,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = options.ClipsDescendants == true,
		Visible = options.Visible,
		ZIndex = options.ZIndex or 1,
		LayoutOrder = options.LayoutOrder,
		Active = options.Active == true,
	})
	Primitives.Corner(frame, radius)
	local stroke =
		Primitives.Stroke(frame, options.Stroke or "CardBorder", options.StrokeThickness or 1, options.StrokeExtra or 0)
	if options.GradientTop and options.GradientBottom then
		if frame:IsA("CanvasGroup") then
			frame.BackgroundTransparency = 1
			Primitives.AddGradientBackground(
				frame,
				radius,
				options.GradientTop,
				options.GradientBottom,
				options.GradientRotation or 115,
				options.Fill or "Panel",
				0
			)
		else
			Primitives.GradientFill(
				frame,
				options.GradientTop,
				options.GradientBottom,
				options.GradientRotation or 115,
				options.Fill or "Panel"
			)
		end
	else
		Theme:Bind(frame, "BackgroundColor3", options.Fill or "Panel")
	end
	local layers = {
		Frame = frame,
		Stroke = stroke,
		Blur = nil,
		BlurObject = nil,
		Sheen = nil,
		Shadow = nil,
	}
	if options.Blur ~= false then
		layers.Blur, layers.BlurObject =
			Primitives.AddBlurLayer(frame, radius, options.BlurStrength or "Medium", frame.ZIndex)
	end
	if options.Sheen ~= false then
		layers.Sheen = Primitives.AddSheen(frame, radius, options.SheenTop or 0.9, frame.ZIndex + 1)
	end
	if options.Shadow ~= false then
		layers.Shadow = Primitives.Shadow(
			frame,
			options.ShadowToken or "Shadow",
			options.ShadowBlur or 36,
			options.ShadowOffsetY or 16,
			options.SpreadX,
			options.SpreadY,
			options.ShadowTransparency or 0.25
		)
	end
	if options.Parent then
		frame.Parent = options.Parent
	end
	return frame, stroke, layers
end

function Primitives.Card(options)
	options = options or {}
	local clickable = options.Clickable == true
	local card = Primitives.Create(clickable and "TextButton" or "Frame", {
		Name = options.Name or "Card",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = clickable and "" or nil,
		AutoButtonColor = false,
		ClipsDescendants = false,
		LayoutOrder = options.LayoutOrder,
		Visible = options.Visible,
		Active = options.Active == true or clickable,
	})
	Primitives.Corner(card, options.Radius or 16)
	Theme:Bind(card, "BackgroundColor3", options.Fill or "Card")
	local stroke = Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.Shade(card, 0, 0.08, 90)
	if options.Parent then
		card.Parent = options.Parent
	end
	Primitives.Create("UIPadding", {
		Parent = card,
		PaddingTop = UDim.new(0, options.PaddingY or 12),
		PaddingBottom = UDim.new(0, options.PaddingY or 12),
		PaddingLeft = UDim.new(0, options.PaddingX or 16),
		PaddingRight = UDim.new(0, options.PaddingX or 16),
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = card,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, options.Gap or 8),
	})

	local result = {
		Instance = card,
		Content = content,
		Header = nil,
		TitleBlock = nil,
		Title = nil,
		Description = nil,
		Icon = nil,
		IconBadge = nil,
		Right = nil,
		Body = nil,
		Stroke = stroke,
		HoverState = {
			hovered = false,
			disabled = false,
		},
	}

	local titleText = options.Title
	local descText = options.Description
	local hasIcon = options.Icon ~= nil and options.Icon ~= ""
	local hasHeader = titleText ~= nil or descText ~= nil or hasIcon or (options.RightWidth or 0) > 0
	if hasHeader then
		local header = Primitives.Create("Frame", {
			Name = "Header",
			Parent = content,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
		})
		Primitives.Create("UIListLayout", {
			Parent = header,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
		})
		result.Header = header
		local iconWidth = 0
		local rightWidth = options.RightWidth or 0
		if hasIcon then
			local badge = Primitives.Create("Frame", {
				Name = "IconBadge",
				Parent = header,
				Size = UDim2.fromOffset(options.IconBadgeSize or 34, options.IconBadgeSize or 34),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 1,
				ZIndex = 2,
			})
			Primitives.Corner(badge, 10)
			Theme:Bind(badge, "BackgroundColor3", options.IconBackground or "AccentSoft", 0.04)
			local iconHandle = Icon.Create({
				Parent = badge,
				Icon = options.Icon,
				Size = options.IconSize or 18,
				Color = options.IconColor or "Accent",
				Name = "Icon",
			})
			iconHandle.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
			iconHandle.Instance.Position = UDim2.fromScale(0.5, 0.5)
			iconHandle.Instance.ZIndex = 3
			result.Icon = iconHandle
			result.IconBadge = badge
			iconWidth = options.IconBadgeSize or 34
		end
		local gapCount = (hasIcon and 1 or 0) + (rightWidth > 0 and 1 or 0)
		local titleBlock = Primitives.Create("Frame", {
			Name = "TitleBlock",
			Parent = header,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0)
				or UDim2.new(1, -(iconWidth + rightWidth + gapCount * 10), 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			ZIndex = 2,
		})
		if Capabilities.UIFlexItem then
			Primitives.Create("UIFlexItem", {
				Parent = titleBlock,
				FlexMode = Enum.UIFlexMode.Fill,
			})
		end
		result.TitleBlock = titleBlock
		Primitives.Create("UIListLayout", {
			Parent = titleBlock,
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 2),
		})
		if titleText ~= nil then
			local title = Primitives.Create("TextLabel", {
				Name = "Title",
				Parent = titleBlock,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = tostring(titleText),
				TextSize = options.TitleSize or 15,
				FontFace = Fonts.Get(options.TitleWeight or "SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextWrapped = true,
				LayoutOrder = 1,
				ZIndex = 2,
			})
			Theme:Bind(title, "TextColor3", options.TitleColor or "Text")
			result.Title = title
		end
		if descText ~= nil and descText ~= "" then
			local description = Primitives.Create("TextLabel", {
				Name = "Description",
				Parent = titleBlock,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = tostring(descText),
				TextSize = options.DescriptionSize or 12,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true,
				LayoutOrder = 2,
				ZIndex = 2,
			})
			Theme:Bind(description, "TextColor3", "TextSecondary")
			result.Description = description
		end
		if rightWidth > 0 then
			local right = Primitives.Create("Frame", {
				Name = "Right",
				Parent = header,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, rightWidth, 0, options.RightHeight or 36),
				LayoutOrder = 3,
				ZIndex = 3,
			})
			result.Right = right
		end
	end
	if options.Body then
		local body = Primitives.Create("Frame", {
			Name = "Body",
			Parent = content,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Visible = options.BodyVisible ~= false,
			ZIndex = 2,
		})
		result.Body = body
	end
	if options.Hover ~= false then
		Primitives.WireCard(card, stroke, result.HoverState)
	end
	return result
end

function Primitives.WireCard(card, stroke, state)
	state = state or {
		hovered = false,
		disabled = false,
	}
	card.Active = true
	local function ApplyHover(hovered, instant)
		state.hovered = hovered
		local active = hovered and not state.disabled
		local fill = Theme:Get(active and "CardHover" or "Card")
		local border = Theme:Get(active and "CardBorderHover" or "CardBorder")
		if instant then
			card.BackgroundColor3 = fill.Color
			card.BackgroundTransparency = fill.Transparency
			stroke.Color = border.Color
			stroke.Transparency = border.Transparency
		else
			Anim.Tween(card, 0.18, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = fill.Transparency,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			Anim.Tween(stroke, 0.18, {
				Color = border.Color,
				Transparency = border.Transparency,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end
	state.ApplyHover = ApplyHover
	card.MouseEnter:Connect(function()
		if state.hovered then
			return
		end
		ApplyHover(true, false)
	end)
	card.MouseLeave:Connect(function()
		if not state.hovered then
			return
		end
		ApplyHover(false, false)
	end)
	return state
end

function Primitives.SetDim(label, dim, baseTransparency)
	if not label then
		return
	end
	Anim.Tween(label, 0.18, {
		TextTransparency = math.clamp((baseTransparency or 0) + (dim and 0.42 or 0), 0, 1),
	})
end

local buttonStyles = {
	Primary = {
		fill = "Accent",
		hoverFill = "Accent2",
		text = "TextOnAccent",
		hoverText = "TextOnAccent",
		icon = "TextOnAccent",
		hoverIcon = "TextOnAccent",
		stroke = "AccentBorder",
		hoverStroke = "TextOnAccent",
		hoverStrokeExtra = 0.35,
	},
	Secondary = {
		fill = "Button",
		hoverFill = "ButtonHover",
		text = "Text",
		hoverText = "Text",
		icon = "Text",
		hoverIcon = "Text",
		stroke = "ButtonBorder",
		hoverStroke = "CardBorderHover",
		hoverStrokeExtra = 0,
	},
	Glass = {
		fill = "Button",
		hoverFill = "ButtonHover",
		text = "Text",
		hoverText = "Text",
		icon = "Text",
		hoverIcon = "Text",
		stroke = "ButtonBorder",
		hoverStroke = "CardBorderHover",
		hoverStrokeExtra = 0,
	},
	Ghost = {
		fill = "White",
		fillExtra = 1,
		hoverFill = "Card",
		hoverFillExtra = 0,
		text = "TextSecondary",
		hoverText = "Text",
		icon = "TextSecondary",
		hoverIcon = "Text",
		stroke = "White",
		strokeExtra = 1,
		hoverStroke = "CardBorder",
		hoverStrokeExtra = 0,
	},
	Danger = {
		fill = "DangerSoft",
		hoverFill = "Danger",
		text = "Danger",
		hoverText = "TextOnAccent",
		icon = "Danger",
		hoverIcon = "TextOnAccent",
		stroke = "DangerBorder",
		hoverStroke = "Danger",
		hoverStrokeExtra = 0,
	},
	Success = {
		fill = "SuccessSoft",
		hoverFill = "Success",
		text = "Success",
		hoverText = "TextOnAccent",
		icon = "Success",
		hoverIcon = "TextOnAccent",
		stroke = "SuccessBorder",
		hoverStroke = "Success",
		hoverStrokeExtra = 0,
	},
}

function Primitives.Button(options)
	options = options or {}
	local styleName = options.Style or options.Variant or "Secondary"
	local style = buttonStyles[styleName] or buttonStyles.Secondary
	local height = options.Height or 40
	local fullWidth = options.FullWidth == true
	local button = Primitives.Create("TextButton", {
		Name = options.Name or "Button",
		Size = options.Size or (fullWidth and UDim2.new(1, 0, 0, height) or UDim2.new(0, 0, 0, height)),
		AutomaticSize = (not fullWidth and options.Size == nil) and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
		Active = options.Enabled ~= false,
		Visible = options.Visible,
		LayoutOrder = options.LayoutOrder,
		ZIndex = options.ZIndex,
	})
	Primitives.Corner(button, options.Radius or 12)
	Theme:Bind(button, "BackgroundColor3", style.fill, style.fillExtra or 0)
	local stroke = Primitives.Stroke(button, style.stroke, 1, style.strokeExtra or 0)
	if options.Gradient ~= false then
		Primitives.Shade(button, 0, 0.08, 90)
	end
	local scale = Primitives.Create("UIScale", {
		Parent = button,
		Scale = 1,
	})
	local container = Primitives.Create("Frame", {
		Name = "Content",
		Parent = button,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = fullWidth and UDim2.fromScale(1, 1) or UDim2.new(0, 0, 1, 0),
		AutomaticSize = fullWidth and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		ZIndex = (options.ZIndex or 1) + 1,
	})
	Primitives.Create("UIListLayout", {
		Parent = container,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 7),
	})
	Primitives.Create("UIPadding", {
		Parent = button,
		PaddingLeft = UDim.new(0, options.PaddingX or 14),
		PaddingRight = UDim.new(0, options.PaddingX or 14),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	})
	local handle = {
		Instance = button,
		Container = container,
		Stroke = stroke,
		Scale = scale,
		Style = styleName,
		Enabled = options.Enabled ~= false,
		Hovered = false,
		Label = nil,
		Icon = nil,
	}
	local iconHandle = nil
	if options.Icon ~= nil and options.Icon ~= "" then
		iconHandle = Icon.Create({
			Parent = container,
			Icon = options.Icon,
			Size = options.IconSize or 16,
			Color = style.icon,
			LayoutOrder = 1,
			Name = "Icon",
		})
		handle.Icon = iconHandle
	end
	if options.Title ~= nil and options.Title ~= "" then
		local label = Primitives.Create("TextLabel", {
			Name = "Label",
			Parent = container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = tostring(options.Title),
			TextSize = options.TextSize or 14,
			FontFace = Fonts.Get(options.Weight or "SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 2,
			ZIndex = (options.ZIndex or 1) + 2,
		})
		Theme:Bind(label, "TextColor3", style.text)
		handle.Label = label
	end
	local function ApplyBase(instant)
		local fill = Theme:Get(style.fill)
		local fillTransparency =
			math.clamp(fill.Transparency + (style.fillExtra or 0) + (handle.Enabled and 0 or 0.28), 0, 1)
		local border = Theme:Get(style.stroke)
		local borderTransparency =
			math.clamp(border.Transparency + (style.strokeExtra or 0) + (handle.Enabled and 0 or 0.3), 0, 1)
		if instant then
			button.BackgroundColor3 = fill.Color
			button.BackgroundTransparency = fillTransparency
			stroke.Color = border.Color
			stroke.Transparency = borderTransparency
		else
			Anim.Tween(button, 0.16, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = fillTransparency,
			})
			Anim.Tween(stroke, 0.16, {
				Color = border.Color,
				Transparency = borderTransparency,
			})
		end
	end
	local function ApplyHover(hovered, instant)
		handle.Hovered = hovered
		if not handle.Enabled then
			ApplyBase(instant)
			return
		end
		local active = hovered == true
		local fill = Theme:Get(active and style.hoverFill or style.fill)
		local fillTransparency = math.clamp(
			fill.Transparency + (active and (style.hoverFillExtra or style.fillExtra or 0) or (style.fillExtra or 0)),
			0,
			1
		)
		local border = Theme:Get(active and style.hoverStroke or style.stroke)
		local borderTransparency = math.clamp(
			border.Transparency + (active and (style.hoverStrokeExtra or 0) or (style.strokeExtra or 0)),
			0,
			1
		)
		local text = Theme:Get(active and style.hoverText or style.text)
		if instant then
			button.BackgroundColor3 = fill.Color
			button.BackgroundTransparency = fillTransparency
			stroke.Color = border.Color
			stroke.Transparency = borderTransparency
			if handle.Label then
				handle.Label.TextColor3 = text.Color
				handle.Label.TextTransparency = text.Transparency
			end
		else
			Anim.Tween(button, 0.16, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = fillTransparency,
			})
			Anim.Tween(stroke, 0.16, {
				Color = border.Color,
				Transparency = borderTransparency,
			})
			if handle.Label then
				Anim.Tween(handle.Label, 0.16, {
					TextColor3 = text.Color,
					TextTransparency = text.Transparency,
				})
			end
		end
		if handle.Icon then
			handle.Icon:SetColor(active and style.hoverIcon or style.icon)
		end
	end
	handle.ApplyBase = ApplyBase
	button.MouseEnter:Connect(function()
		if handle.Enabled then
			ApplyHover(true, false)
			Anim.Scale(scale, 1.025, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
	end)
	button.MouseLeave:Connect(function()
		ApplyHover(false, false)
		Anim.Scale(scale, 1, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end)
	button.InputBegan:Connect(function(input)
		if not handle.Enabled then
			return
		end
		if Util.IsClickInput(input) then
			Anim.Scale(scale, 0.97, 0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end)
	button.InputEnded:Connect(function(input)
		if Util.IsClickInput(input) then
			Anim.Scale(scale, handle.Hovered and 1.025 or 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	button.Activated:Connect(function()
		if not handle.Enabled then
			return
		end
		Haptic.Click()
		if options.OnClick then
			Util.SafeCall("Button.OnClick", options.OnClick, handle)
		end
	end)
	function handle:SetTitle(text)
		if self.Label then
			self.Label.Text = tostring(text)
		end
		return self
	end
	function handle:SetIcon(icon)
		if self.Icon then
			self.Icon:Set(icon)
		end
		return self
	end
	function handle:SetEnabled(enabled)
		self.Enabled = enabled == true
		button.Active = self.Enabled
		ApplyHover(self.Enabled and self.Hovered or false, true)
		return self
	end
	function handle:SetStyle(newStyle)
		style = buttonStyles[newStyle] or buttonStyles.Secondary
		self.Style = newStyle
		Theme:Bind(button, "BackgroundColor3", style.fill, style.fillExtra or 0)
		Theme:Bind(stroke, "Color", style.stroke, style.strokeExtra or 0)
		if self.Label then
			Theme:Bind(self.Label, "TextColor3", style.text)
		end
		if self.Icon then
			self.Icon:SetColor(style.icon)
		end
		ApplyHover(false, true)
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(button)
		if button.Parent then
			button:Destroy()
		end
	end
	if options.Parent then
		button.Parent = options.Parent
	end
	return handle
end

function Primitives.IconButton(options)
	options = options or {}
	local size = options.Size or 30
	local button = Primitives.Create("TextButton", {
		Name = options.Name or "IconButton",
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = options.LayoutOrder,
		ZIndex = options.ZIndex,
	})
	Primitives.Corner(button, options.Radius or 999)
	Theme:Bind(button, "BackgroundColor3", options.Fill or "Button", options.FillExtra or 0)
	local stroke = Primitives.Stroke(button, options.Stroke or "ButtonBorder", 1, options.StrokeExtra or 0)
	local scale = Primitives.Create("UIScale", {
		Parent = button,
		Scale = 1,
	})
	local iconHandle = Icon.Create({
		Parent = button,
		Icon = options.Icon or "lucide:circle",
		Size = options.IconSize or 16,
		Color = options.Color or "Text",
		Name = "Icon",
	})
	iconHandle.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	iconHandle.Instance.Position = UDim2.fromScale(0.5, 0.5)
	iconHandle.Instance.ZIndex = (options.ZIndex or 1) + 1
	local handle = {
		Instance = button,
		Icon = iconHandle,
		Stroke = stroke,
		Scale = scale,
		Hovered = false,
		Enabled = options.Enabled ~= false,
	}
	local baseFill = options.Fill or "Button"
	local hoverFill = options.HoverFill or "ButtonHover"
	local baseColor = options.Color or "Text"
	local hoverColor = options.HoverColor or "Text"
	local function Apply(hovered, instant)
		handle.Hovered = hovered
		local active = hovered and handle.Enabled
		local fill = Theme:Get(active and hoverFill or baseFill)
		local fillExtra = active and (options.HoverFillExtra or 0) or (options.FillExtra or 0)
		local border =
			Theme:Get(active and (options.HoverStroke or "CardBorderHover") or (options.Stroke or "ButtonBorder"))
		if instant then
			button.BackgroundColor3 = fill.Color
			button.BackgroundTransparency = math.clamp(fill.Transparency + fillExtra, 0, 1)
			stroke.Color = border.Color
			stroke.Transparency = math.clamp(border.Transparency + (active and 0 or (options.StrokeExtra or 0)), 0, 1)
		else
			Anim.Tween(button, 0.15, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + fillExtra, 0, 1),
			})
			Anim.Tween(stroke, 0.15, {
				Color = border.Color,
				Transparency = math.clamp(border.Transparency + (active and 0 or (options.StrokeExtra or 0)), 0, 1),
			})
		end
		iconHandle:SetColor(active and hoverColor or baseColor)
	end
	button.MouseEnter:Connect(function()
		Apply(true, false)
		Anim.Scale(scale, 1.08, 0.16)
	end)
	button.MouseLeave:Connect(function()
		Apply(false, false)
		Anim.Scale(scale, 1, 0.16)
	end)
	button.InputBegan:Connect(function(input)
		if Util.IsClickInput(input) and handle.Enabled then
			Anim.Scale(scale, 0.92, 0.08)
		end
	end)
	button.InputEnded:Connect(function(input)
		if Util.IsClickInput(input) then
			Anim.Scale(scale, handle.Hovered and 1.08 or 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	button.Activated:Connect(function()
		if not handle.Enabled then
			return
		end
		Haptic.Click()
		if options.OnClick then
			Util.SafeCall("IconButton.OnClick", options.OnClick, handle)
		end
	end)
	function handle:SetIcon(icon)
		iconHandle:Set(icon)
		return self
	end
	function handle:SetColor(color, hover)
		baseColor = color or baseColor
		hoverColor = hover or hoverColor
		iconHandle:SetColor(baseColor)
		return self
	end
	function handle:SetEnabled(enabled)
		self.Enabled = enabled == true
		button.Active = self.Enabled
		Apply(false, true)
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(button)
		if button.Parent then
			button:Destroy()
		end
	end
	if options.Parent then
		button.Parent = options.Parent
	end
	return handle
end

function Primitives.TopHighlight(parent, inset, transparency, zIndex)
	local line = Instance.new("Frame")
	line.Name = "TopHighlight"
	line.BackgroundColor3 = Color3.new(1, 1, 1)
	line.BackgroundTransparency = 0
	line.BorderSizePixel = 0
	line.AnchorPoint = Vector2.new(0.5, 0)
	line.Position = UDim2.new(0.5, 0, 0, 0)
	line.Size = UDim2.new(1, -(inset or 36), 0, 1)
	line.Active = false
	line.ZIndex = zIndex or ((parent.ZIndex or 1) + 2)
	line.Parent = parent
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, transparency or 0.55),
		NumberSequenceKeypoint.new(0.5, math.max((transparency or 0.55) - 0.12, 0.2)),
		NumberSequenceKeypoint.new(0.75, transparency or 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = line
	return line
end

function Primitives.Pill(options)
	options = options or {}
	local height = options.Height or 24
	local pill = Primitives.Create("Frame", {
		Name = options.Name or "Pill",
		Size = UDim2.new(0, 0, 0, height),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = options.LayoutOrder,
		ZIndex = options.ZIndex,
		Active = false,
	})
	Primitives.Corner(pill, options.Radius or 999)
	Theme:Bind(pill, "BackgroundColor3", options.Fill or "AccentSoft", options.FillExtra or 0)
	local stroke = Primitives.Stroke(pill, options.Stroke or "AccentBorder", 1, options.StrokeExtra or 0)
	Primitives.Create("UIPadding", {
		Parent = pill,
		PaddingLeft = UDim.new(0, options.PaddingX or 9),
		PaddingRight = UDim.new(0, options.PaddingX or 9),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	})
	Primitives.Create("UIListLayout", {
		Parent = pill,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
	})
	local handle = {
		Instance = pill,
		Label = nil,
		Icon = nil,
		Stroke = stroke,
	}
	if options.Icon then
		handle.Icon = Icon.Create({
			Parent = pill,
			Icon = options.Icon,
			Size = options.IconSize or 13,
			Color = options.IconColor or options.TextColor or "Text",
			LayoutOrder = 1,
			Name = "Icon",
		})
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = pill,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = tostring(options.Text or options.Title or ""),
		TextSize = options.TextSize or 11,
		FontFace = Fonts.Get(options.Weight or "SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
	})
	Theme:Bind(label, "TextColor3", options.TextColor or "Text")
	handle.Label = label
	function handle:SetText(text)
		label.Text = tostring(text)
		return self
	end
	function handle:SetColor(fillToken, strokeToken, textToken)
		Theme:Bind(pill, "BackgroundColor3", fillToken or "AccentSoft")
		if strokeToken then
			Theme:Bind(stroke, "Color", strokeToken)
		end
		if textToken then
			Theme:Bind(label, "TextColor3", textToken)
			if self.Icon then
				self.Icon:SetColor(textToken)
			end
		end
		return self
	end
	function handle:SetIcon(icon)
		if self.Icon then
			self.Icon:Set(icon)
		end
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(pill)
		if pill.Parent then
			pill:Destroy()
		end
	end
	if options.Parent then
		pill.Parent = options.Parent
	end
	return handle
end

function Primitives.Hitbox(parent, options)
	options = options or {}
	local hitbox = Primitives.Create("TextButton", {
		Name = options.Name or "Hitbox",
		Parent = parent,
		Size = options.Size or UDim2.fromScale(1, 1),
		Position = options.Position,
		AnchorPoint = options.AnchorPoint,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = options.ZIndex or 20,
	})
	return hitbox
end

return Primitives
end function __FLINT_BUNDLE.m():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.m if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.m=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Filesystem = __FLINT_BUNDLE.e()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Services = __FLINT_BUNDLE.c()
local Signal = __FLINT_BUNDLE.f()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()

local KeySystem = {}
KeySystem.__index = KeySystem

function KeySystem.new(library, props)
	props = props or {}
	local self = setmetatable({}, KeySystem)
	self.Library = library
	self.Title = props.Title or "FlintUI"
	self.Author = props.Author
	self.Body = props.Body or "Enter your license key to continue."
	self.Icon = props.Icon or "lucide:shield-check"
	self.IconColor = props.IconColor or "Accent"
	self.Placeholder = props.Placeholder or "Enter your key"
	self.ButtonTitle = props.ButtonTitle or "Unlock"
	self.Footer = props.Footer or "FlintUI Key System"
	self.GetKey = props.GetKey
	self.OnKey = props.OnKey
	self.Validate = props.Validate
	self.OnSuccess = props.OnSuccess or props.OnUnlock
	self.OnFail = props.OnFail
	self.OnClose = props.OnClose
	self.RememberValue = props.RememberKey == true or props.Remember == true
	self.KeyPath = props.KeyPath or "FlintUI/key.txt"
	self.MaxAttempts = math.max(1, math.floor(props.MaxAttempts or 5))
	self.Cooldown = tonumber(props.Cooldown) or 15
	self.KeepOpenOnSuccess = props.KeepOpenOnSuccess == true
	self.Unlocked = false
	self.Closed = false
	self.Destroyed = false
	self.Checking = false
	self.Attempts = 0
	self.LockUntil = 0
	self.UnlockedSignal = Signal.new("KeySystemUnlocked")
	self.Keys = {}
	local rawKeys = props.Keys or props.Key
	if typeof(rawKeys) == "string" then
		self.Keys = { rawKeys }
	elseif typeof(rawKeys) == "table" then
		for _, key in rawKeys do
			self.Keys[#self.Keys + 1] = tostring(key)
		end
	end
	if props.Theme then
		Theme:SetTheme(props.Theme)
	end
	if props.Accent then
		Theme:SetAccent(props.Accent)
	end
	if props.Haptics ~= nil then
		Haptic.SetEnabled(props.Haptics == true)
	end

	local viewport = Services.Viewport()
	local cardWidth = math.min(props.Width or 430, math.max(viewport.X - 32, 300))

	local screenGui = Primitives.Create("ScreenGui", {
		Name = "FlintUI_KeySystem",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = props.DisplayOrder or 9000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = true,
	})
	if library and library.TagScreenGui then
		library:TagScreenGui(screenGui)
	end
	Services.Protect(screenGui)
	screenGui.Parent = props.Parent or Services.Container
	self.ScreenGui = screenGui
	Haptic.SetContainer(screenGui)

	local backdrop = Primitives.Create("Frame", {
		Name = "Backdrop",
		Parent = screenGui,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 1,
	})
	self.Backdrop = backdrop
	local dimTarget = props.DimTransparency or 0.5

	local blurLayer = nil
	local blurObject = nil
	if Capabilities.UIBlur and props.Blur ~= false then
		blurLayer = Primitives.Create("Frame", {
			Name = "BlurLayer",
			Parent = backdrop,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 2,
		})
		local ok, blur = pcall(Instance.new, "UIBlur")
		if ok and blur then
			local configured = pcall(function()
				blur.Strength = "Heavy"
				blur.Color = Color3.new(1, 1, 1)
				blur.Transparency = 1
				blur.Parent = blurLayer
			end)
			if configured then
				blurObject = blur
			end
		end
	end
	self.BlurObject = blurObject

	local function AddBackdropGlow(name, token, rotation, keypoints)
		local glow = Primitives.Create("Frame", {
			Name = name,
			Parent = backdrop,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 1,
		})
		local gradient = Primitives.Create("UIGradient", {
			Parent = glow,
		})
		Theme:BindGlow(gradient, token, rotation, keypoints)
		return glow
	end
	self._BlobTweens = {}
	AddBackdropGlow("GlowAccent", "Accent", 30, {
		{ 0, 0.78 },
		{ 0.48, 0.94 },
		{ 1, 1 },
	})
	AddBackdropGlow("GlowAccent2", "Accent2", 210, {
		{ 0, 0.86 },
		{ 0.42, 0.96 },
		{ 1, 1 },
	})

	local card = Primitives.Create("Frame", {
		Name = "Card",
		Parent = backdrop,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(cardWidth, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Active = true,
		ZIndex = 5,
	})
	Primitives.Corner(card, 26)
	Primitives.GradientFill(card, "PanelTop", "PanelBottom", 125, "Panel")
	Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.AddBlurLayer(card, 26, "Heavy", 5)
	Primitives.AddSheen(card, 26, 0.9, 6)
	Primitives.TopHighlight(card, 48, 0.55, 7)
	Primitives.Shadow(card, "Shadow", 58, 22, -16, -14, 0.12)
	local cardScale = Primitives.Create("UIScale", {
		Parent = card,
		Scale = 0.92,
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 8,
	})
	Primitives.Create("UIPadding", {
		Parent = content,
		PaddingTop = UDim.new(0, 26),
		PaddingBottom = UDim.new(0, 22),
		PaddingLeft = UDim.new(0, 26),
		PaddingRight = UDim.new(0, 26),
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 14),
	})
	self.Card = card
	self.CardScale = cardScale
	self.Content = content

	local topbar = Primitives.Create("Frame", {
		Name = "Topbar",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 9,
	})
	Primitives.Create("UIListLayout", {
		Parent = topbar,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 12),
	})
	local badge = Primitives.Create("Frame", {
		Name = "IconBadge",
		Parent = topbar,
		Size = UDim2.fromOffset(52, 52),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 10,
	})
	Primitives.Corner(badge, 16)
	Theme:Bind(badge, "BackgroundColor3", "AccentSoft")
	Primitives.Stroke(badge, "AccentBorder", 1, 0.4)
	local badgeIcon = Icon.Create({
		Parent = badge,
		Icon = self.Icon,
		Size = 26,
		Color = self.IconColor,
	})
	badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	badgeIcon.Instance.ZIndex = 11
	local titleBlock = Primitives.Create("Frame", {
		Name = "TitleBlock",
		Parent = topbar,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -130, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 10,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = titleBlock,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Primitives.Create("UIListLayout", {
		Parent = titleBlock,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 2),
	})
	local titleLabel = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = titleBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(self.Title),
		TextSize = 22,
		FontFace = Fonts.Get("Bold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 10,
	})
	Theme:Bind(titleLabel, "TextColor3", "Text")
	if self.Author and self.Author ~= "" then
		local authorLabel = Primitives.Create("TextLabel", {
			Name = "Author",
			Parent = titleBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(self.Author),
			TextSize = 12,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 10,
		})
		Theme:Bind(authorLabel, "TextColor3", "TextMuted")
	end
	if props.CanClose ~= false then
		local closeButton = Primitives.IconButton({
			Parent = topbar,
			Icon = "lucide:x",
			Size = 28,
			IconSize = 14,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverStroke = "CardBorderHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			ZIndex = 10,
			Name = "Close",
			OnClick = function()
				self:Close()
			end,
		})
		self.CloseButton = closeButton
	end

	local thumbnail = props.Thumbnail
	local thumbnailImage = nil
	if typeof(thumbnail) == "string" then
		thumbnailImage = thumbnail
	elseif typeof(thumbnail) == "table" and thumbnail.Enabled ~= false and thumbnail.Image then
		thumbnailImage = thumbnail.Image
	end
	if thumbnailImage then
		local thumbFrame = Primitives.Create("Frame", {
			Name = "Thumbnail",
			Parent = content,
			Size = UDim2.new(1, 0, 0, (typeof(thumbnail) == "table" and thumbnail.Height) or 140),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			LayoutOrder = 2,
			ZIndex = 9,
		})
		Primitives.Corner(thumbFrame, 16)
		local image = Primitives.Create("ImageLabel", {
			Name = "Image",
			Parent = thumbFrame,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = thumbnailImage,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 10,
		})
		Primitives.Corner(image, 16)
		Primitives.Stroke(thumbFrame, "CardBorder", 1, 0)
	end

	if self.Body and self.Body ~= "" then
		local bodyLabel = Primitives.Create("TextLabel", {
			Name = "Body",
			Parent = content,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(self.Body),
			TextSize = 13,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 3,
			ZIndex = 9,
		})
		Theme:Bind(bodyLabel, "TextColor3", "TextSecondary")
	end

	local field = Primitives.Create("Frame", {
		Name = "KeyField",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 4,
		ZIndex = 9,
	})
	Primitives.Corner(field, 14)
	Theme:Bind(field, "BackgroundColor3", "Field")
	local fieldStroke = Primitives.Stroke(field, "FieldBorder", 1, 0)
	local fieldIcon = Icon.Create({
		Parent = field,
		Icon = "lucide:key-round",
		Size = 18,
		Color = "TextMuted",
	})
	fieldIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
	fieldIcon.Instance.Position = UDim2.new(0, 14, 0.5, 0)
	fieldIcon.Instance.ZIndex = 10
	local keyBox = Primitives.Create("TextBox", {
		Name = "KeyBox",
		Parent = field,
		Size = UDim2.new(1, -56, 1, 0),
		Position = UDim2.new(0, 42, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = self.Placeholder,
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 15,
		FontFace = Fonts.Get("Medium"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		ZIndex = 10,
	})
	Theme:Bind(keyBox, "TextColor3", "Text")
	Theme:Bind(keyBox, "PlaceholderColor3", "Placeholder")
	self.Field = field
	self.FieldStroke = fieldStroke
	self.KeyBox = keyBox

	local status = Primitives.Create("TextLabel", {
		Name = "Status",
		Parent = content,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		TextSize = 12,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Visible = false,
		LayoutOrder = 5,
		ZIndex = 9,
	})
	self.Status = status

	local getKeyValue = self.GetKey
	local optionsRow = Primitives.Create("Frame", {
		Name = "Options",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 6,
		ZIndex = 9,
	})
	Primitives.Create("UIListLayout", {
		Parent = optionsRow,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})
	local rememberHit = Primitives.Create("TextButton", {
		Name = "Remember",
		Parent = optionsRow,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 1, 0)
			or UDim2.new(1, getKeyValue ~= nil and -118 or 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 1,
		ZIndex = 10,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = rememberHit,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	local rememberBox = Primitives.Create("Frame", {
		Name = "Box",
		Parent = rememberHit,
		Size = UDim2.fromOffset(22, 22),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 11,
	})
	Primitives.Corner(rememberBox, 7)
	Primitives.Stroke(rememberBox, "SwitchBorder", 1, 0)
	local rememberCheck = Icon.Create({
		Parent = rememberBox,
		Icon = "lucide:check",
		Size = 13,
		Color = "TextOnAccent",
	})
	rememberCheck.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	rememberCheck.Instance.Position = UDim2.fromScale(0.5, 0.5)
	rememberCheck.Instance.ZIndex = 12
	local rememberLabel = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = rememberHit,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -30, 1, 0),
		Position = UDim2.new(0, 30, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = "Remember this key on this device",
		TextSize = 12,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 11,
	})
	Theme:Bind(rememberLabel, "TextColor3", "TextSecondary")
	self.RememberBox = rememberBox
	self.RememberCheck = rememberCheck
	self.RememberHit = rememberHit

	local getKeyButton = nil
	if getKeyValue ~= nil then
		getKeyButton = Primitives.Button({
			Parent = optionsRow,
			Title = props.GetKeyTitle or "Get Key",
			Icon = "lucide:external-link",
			Style = "Ghost",
			Height = 28,
			IconSize = 14,
			TextSize = 12,
			Radius = 9,
			PaddingX = 8,
			LayoutOrder = 2,
			OnClick = function()
				local value = getKeyValue
				if typeof(value) == "function" then
					local ok, result = pcall(value)
					value = ok and result or nil
				end
				if typeof(value) ~= "string" or value == "" then
					self:_SetStatus("No key link is configured.", "Danger")
					return
				end
				if Filesystem.SetClipboard(value) then
					Haptic.Click()
					self:_SetStatus("Key link copied to clipboard.", "Success")
				else
					self:_SetStatus("Clipboard unavailable. Key: " .. value, "Accent")
				end
			end,
		})
		getKeyButton.Instance.ZIndex = 10
	end
	self.GetKeyButton = getKeyButton

	local submitButton = Primitives.Button({
		Parent = content,
		Title = self.ButtonTitle,
		Icon = "lucide:lock-open",
		Style = "Primary",
		FullWidth = true,
		Height = 48,
		TextSize = 15,
		IconSize = 17,
		Radius = 14,
		LayoutOrder = 7,
		ZIndex = 9,
		OnClick = function()
			self:Submit()
		end,
	})
	self.SubmitButton = submitButton

	local footer = Primitives.Create("TextLabel", {
		Name = "Footer",
		Parent = content,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(self.Footer),
		TextSize = 11,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		LayoutOrder = 8,
		ZIndex = 9,
	})
	Theme:Bind(footer, "TextColor3", "TextMuted")

	local function ApplyRememberVisual()
		local on = self.RememberValue == true
		Theme:Bind(rememberBox, "BackgroundColor3", on and "Accent" or "SwitchOff")
		rememberCheck.Instance.Visible = on
	end
	self._ApplyRememberVisual = ApplyRememberVisual

	local function ApplyFieldStroke(token, thickness)
		local resolved = Theme:Get(token)
		Anim.Tween(fieldStroke, 0.16, {
			Color = resolved.Color,
			Transparency = resolved.Transparency,
			Thickness = thickness or 1,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
	self._ApplyFieldStroke = ApplyFieldStroke

	function self:_SetStatus(message, token)
		if message == nil or message == "" then
			status.Visible = false
			status.Text = ""
			return
		end
		Theme:Bind(status, "TextColor3", token or "TextSecondary")
		status.Text = tostring(message)
		status.Visible = true
	end

	function self:_Shake()
		local token = {}
		self._ShakeToken = token
		task.spawn(function()
			local offsets = { 10, -8, 6, -4, 2, 0 }
			for _, offset in offsets do
				if self._ShakeToken ~= token or self.Destroyed then
					return
				end
				Anim.Tween(card, 0.045, {
					Position = UDim2.new(0.5, offset, 0.5, 0),
				}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				task.wait(0.045)
			end
			if not self.Destroyed then
				card.Position = UDim2.fromScale(0.5, 0.5)
			end
		end)
	end

	function self:_ValidateKey(key)
		if typeof(self.Validate) == "function" then
			local ok, accepted, message = pcall(self.Validate, key)
			if not ok then
				return false, "Verification failed. Try again."
			end
			if accepted == true or accepted == key then
				return true, nil
			end
			return false, typeof(message) == "string" and message ~= "" and message or nil
		end
		if typeof(self.OnKey) == "function" then
			local ok, accepted, message = pcall(self.OnKey, key)
			if not ok then
				return false, "Verification failed. Try again."
			end
			if accepted == true then
				return true, nil
			end
			return false, typeof(message) == "string" and message ~= "" and message or nil
		end
		for _, valid in self.Keys do
			if key == tostring(valid) then
				return true, nil
			end
		end
		return false, nil
	end

	function self:_Cooldown()
		local token = {}
		self._CooldownToken = token
		task.spawn(function()
			while not self.Destroyed and self._CooldownToken == token and os.clock() < self.LockUntil do
				local remaining = math.max(1, math.ceil(self.LockUntil - os.clock()))
				self:_SetStatus("Too many attempts. Try again in " .. tostring(remaining) .. "s.", "Danger")
				self.SubmitButton:SetEnabled(false)
				self.SubmitButton:SetTitle("Locked")
				task.wait(0.35)
			end
			if not self.Destroyed and self._CooldownToken == token and not self.Unlocked then
				self.SubmitButton:SetEnabled(true)
				self.SubmitButton:SetTitle(self.ButtonTitle)
				self:_SetStatus("You can try again now.", "Accent")
				self:_ApplyFieldStroke("FieldBorder", 1)
			end
		end)
	end

	function self:_Fail(key, message)
		self.Checking = false
		self.SubmitButton:SetEnabled(true)
		self.SubmitButton:SetTitle(self.ButtonTitle)
		Haptic.Error()
		self:_Shake()
		ApplyFieldStroke("Danger", 1.6)
		self.Attempts += 1
		local remaining = math.max(0, self.MaxAttempts - self.Attempts)
		local defaultMsg = remaining > 0
				and string.format("Invalid key. %d attempt%s left.", remaining, remaining == 1 and "" or "s")
			or "Invalid key. Check the key and try again."
		self:_SetStatus(message or defaultMsg, "Danger")
		if typeof(self.OnFail) == "function" then
			Util.SafeCall("KeySystem.OnFail", self.OnFail, key, message)
		end
		if self.Attempts >= self.MaxAttempts then
			self.Attempts = 0
			self.LockUntil = os.clock() + self.Cooldown
			self:_Cooldown()
		end
	end

	function self:_PublishKey(key)
		self.Key = key
		if self.Library then
			self.Library.Key = key
			self.Library.KeySystemUnlocked = true
			if self.Library.KeyChanged then
				self.Library.KeyChanged:Fire(key)
			end
		end
	end

	function self:_Success(key)
		self.Checking = false
		self.Unlocked = true
		self.Closed = false
		self:_PublishKey(key)
		self.SubmitButton:SetEnabled(false)
		self.SubmitButton:SetTitle("Unlocked")
		self.SubmitButton:SetIcon("lucide:check")
		self.SubmitButton:SetStyle("Success")
		keyBox.TextEditable = false
		rememberHit.Active = false
		self:_SetStatus("Key accepted. Welcome!", "Success")
		ApplyFieldStroke("Success", 1.6)
		Haptic.Success()
		if self.RememberValue then
			Filesystem.Write(self.KeyPath, key)
		else
			Filesystem.Delete(self.KeyPath)
		end
		if typeof(self.OnSuccess) == "function" then
			Util.SafeCall("KeySystem.OnSuccess", self.OnSuccess, key)
		end
		self.UnlockedSignal:Fire(key)
		if not self.KeepOpenOnSuccess then
			task.delay(0.65, function()
				if not self.Destroyed and self.Unlocked then
					self:_HideScreen()
				end
			end)
		end
	end

	function self:_HideScreen()
		Anim.Tween(backdrop, 0.24, {
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		if self.BlurObject then
			pcall(function()
				Anim.Tween(self.BlurObject, 0.24, {
					Transparency = 1,
				})
			end)
		end
		Anim.Scale(cardScale, 0.92, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.25, function()
			if not self.Destroyed and self.Unlocked and self.ScreenGui then
				self.ScreenGui.Enabled = false
			end
		end)
	end

	function self:Submit()
		if self.Destroyed or self.Unlocked or self.Checking then
			return self
		end
		if os.clock() < self.LockUntil then
			self:_SetStatus(
				"Too many attempts. Try again in " .. tostring(math.ceil(self.LockUntil - os.clock())) .. "s.",
				"Danger"
			)
			return self
		end
		local key = Util.Trim(keyBox.Text)
		if key == "" then
			Haptic.Error()
			self:_Shake()
			self:_SetStatus("Enter a key first.", "Danger")
			ApplyFieldStroke("Danger", 1.6)
			return self
		end
		self.Checking = true
		self.SubmitButton:SetEnabled(false)
		self.SubmitButton:SetTitle("Checking...")
		self:_SetStatus("Verifying your key...", "Accent")
		ApplyFieldStroke("Accent", 1.6)
		task.spawn(function()
			local ok, message = self:_ValidateKey(key)
			if self.Destroyed then
				return
			end
			if ok then
				self:_Success(key)
			else
				self:_Fail(key, message)
			end
		end)
		return self
	end

	function self:_AnimateIn()
		if self.Destroyed or self.Unlocked then
			return
		end
		Anim.Tween(backdrop, 0.3, {
			BackgroundTransparency = dimTarget,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		if self.BlurObject then
			pcall(function()
				Anim.Tween(self.BlurObject, 0.35, {
					Transparency = 0,
				}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end)
		end
		Anim.Scale(cardScale, 1, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Haptic.Notify()
		task.delay(0.2, function()
			if not self.Destroyed and not self.Unlocked and self.ScreenGui and self.ScreenGui.Enabled then
				pcall(function()
					keyBox:CaptureFocus()
				end)
			end
		end)
	end

	function self:Open()
		if self.Destroyed or self.Unlocked then
			return self
		end
		self.Closed = false
		if self.ScreenGui then
			self.ScreenGui.Enabled = true
		end
		self:_AnimateIn()
		return self
	end

	function self:Close()
		if self.Destroyed or self.Closed then
			return self
		end
		self.Closed = true
		if self.ScreenGui then
			self.ScreenGui.Enabled = false
		end
		if not self.Unlocked then
			self.UnlockedSignal:Fire(nil)
		end
		if typeof(self.OnClose) == "function" then
			Util.SafeCall("KeySystem.OnClose", self.OnClose)
		end
		return self
	end

	function self:SetKey(key)
		keyBox.Text = tostring(key or "")
		return self
	end

	function self:Reset()
		self.Attempts = 0
		self.LockUntil = 0
		self.Checking = false
		if not self.Unlocked then
			self.SubmitButton:SetEnabled(true)
			self.SubmitButton:SetTitle(self.ButtonTitle)
			self:_SetStatus(nil)
			ApplyFieldStroke("FieldBorder", 1)
		end
		return self
	end

	function self:Wait()
		if self.Unlocked then
			return true
		end
		self.UnlockedSignal:Wait()
		return self.Unlocked
	end

	function self:Destroy()
		if self.Destroyed then
			return
		end
		self.Destroyed = true
		for _, tween in self._BlobTweens do
			pcall(function()
				tween:Cancel()
			end)
		end
		table.clear(self._BlobTweens)
		if not self.Unlocked then
			self.UnlockedSignal:Fire(nil)
		end
		self.UnlockedSignal:DisconnectAll()
		if self.ScreenGui then
			Theme:Cleanup(self.ScreenGui)
			self.ScreenGui:Destroy()
			self.ScreenGui = nil
		end
		self.Library:_RemoveKeySystem(self)
	end

	rememberHit.Activated:Connect(function()
		if self.Unlocked or self.Destroyed then
			return
		end
		self.RememberValue = not self.RememberValue
		Haptic.Click()
		ApplyRememberVisual()
	end)
	keyBox.Focused:Connect(function()
		ApplyFieldStroke("Accent", 1.6)
	end)
	keyBox.FocusLost:Connect(function(enterPressed)
		if self.Unlocked or self.Destroyed then
			return
		end
		if enterPressed then
			self:Submit()
		elseif not self.Checking then
			ApplyFieldStroke("FieldBorder", 1)
		end
	end)

	ApplyRememberVisual()
	ApplyFieldStroke("FieldBorder", 1)
	task.defer(function()
		self:_AnimateIn()
	end)

	if props.AutoRemember ~= false then
		local stored = Filesystem.Read(self.KeyPath)
		if typeof(stored) == "string" and Util.Trim(stored) ~= "" then
			task.spawn(function()
				local key = Util.Trim(stored)
				local ok = self:_ValidateKey(key)
				if self.Destroyed then
					return
				end
				if ok then
					self.RememberValue = true
					self.Unlocked = true
					self:_PublishKey(key)
					if self.ScreenGui then
						self.ScreenGui.Enabled = false
					end
					ApplyRememberVisual()
					if typeof(self.OnSuccess) == "function" then
						Util.SafeCall("KeySystem.OnSuccess", self.OnSuccess, key)
					end
					self.UnlockedSignal:Fire(key)
				else
					Filesystem.Delete(self.KeyPath)
					self.RememberValue = false
					ApplyRememberVisual()
				end
			end)
		end
	end
	return self
end

return KeySystem
end function __FLINT_BUNDLE.n():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.n if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.n=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Services = __FLINT_BUNDLE.c()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()

local Notification = {}
Notification.__index = Notification

local variants = {
	Info = { soft = "InfoSoft", color = "Info", icon = "lucide:info" },
	Success = { soft = "SuccessSoft", color = "Success", icon = "lucide:check-circle" },
	Warning = { soft = "WarningSoft", color = "Warning", icon = "lucide:triangle-alert" },
	Error = { soft = "DangerSoft", color = "Danger", icon = "lucide:x-circle" },
	Danger = { soft = "DangerSoft", color = "Danger", icon = "lucide:x-circle" },
	Accent = { soft = "AccentSoft", color = "Accent", icon = "lucide:sparkles" },
}

function Notification.new(library, options)
	options = options or {}
	local self = setmetatable({}, Notification)
	self.Library = library
	self.Live = {}
	self.NextId = 0
	self.MaxLive = options.MaxLive or 5
	local vp = Services.Viewport()
	local effectiveWidth = math.min(options.Width or 352, math.max(vp.X - 32, 260))
	self.Width = effectiveWidth
	self.Gap = options.Gap or 10
	self.TopOffset = options.TopOffset or 56

	local screenGui = Primitives.Create("ScreenGui", {
		Name = "FlintUI_Notifications",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = options.DisplayOrder or 5000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = true,
	})
	if library and library.TagScreenGui then
		library:TagScreenGui(screenGui)
	end
	Services.Protect(screenGui)
	screenGui.Parent = Services.Container
	self.ScreenGui = screenGui

	local container = Primitives.Create("Frame", {
		Name = "Stack",
		Parent = screenGui,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, self.TopOffset),
		Size = UDim2.new(0, self.Width, 1, -self.TopOffset - 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
	})
	Primitives.Create("UIListLayout", {
		Parent = container,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, self.Gap),
	})
	self.Container = container
	return self
end

function Notification:Push(props, _sourceWindow)
	props = props or {}
	local controller = self
	self.NextId += 1
	local id = self.NextId
	local variant = variants[props.Variant or props.Type or "Accent"] or variants.Accent
	local titleText = props.Title or props.Name or "Notification"
	local contentText = props.Content or props.Description or props.Subtitle
	local duration = props.Duration
	if duration == nil then
		duration = contentText and math.clamp(#tostring(contentText) * 0.055 + 3.5, 3.5, 8) or 4
	end
	duration = tonumber(duration) or 4
	local persistent = duration <= 0
	local canClose = props.CanClose ~= false

	local slot = Primitives.Create("Frame", {
		Name = "Notification_" .. tostring(id),
		Parent = self.Container,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = id,
	})
	local useCanvas = Capabilities.CanvasGroup
	local card = Primitives.Create(useCanvas and "CanvasGroup" or "Frame", {
		Name = "Card",
		Parent = slot,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		GroupTransparency = useCanvas and 1 or nil,
	})
	Primitives.Corner(card, 18)
	Theme:Bind(card, "BackgroundColor3", "Panel")
	Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.Shade(card, 0, 0.06, 90)
	local cardZ = card.ZIndex or 1
	Primitives.AddSheen(card, 18, 0.92, cardZ + 1)
	Primitives.TopHighlight(card, 28, 0.62, cardZ + 2)
	Primitives.AddBlurLayer(card, 18, "Medium", cardZ)
	local accentStrip = Primitives.Create("Frame", {
		Name = "AccentStrip",
		Parent = card,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0, 3, 1, -24),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	Primitives.Corner(accentStrip, 999)
	Theme:Bind(accentStrip, "BackgroundColor3", props.Color or variant.color)
	local cardScale = Primitives.Create("UIScale", {
		Parent = card,
		Scale = 0.94,
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Create("UIPadding", {
		Parent = content,
		PaddingTop = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, persistent and 14 or 17),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 4,
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local iconToken = props.Color or variant.color
	local softToken = props.Background or variant.soft
	if typeof(iconToken) == "Color3" then
		softToken = props.Background or iconToken
	end
	local badge = Primitives.Create("Frame", {
		Name = "IconBadge",
		Parent = header,
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 5,
	})
	Primitives.Corner(badge, 11)
	Theme:Bind(badge, "BackgroundColor3", softToken, 0)
	if typeof(iconToken) == "Color3" then
		Theme:Bind(badge, "BackgroundColor3", iconToken, 0.82)
	end
	local icon = Icon.Create({
		Parent = badge,
		Icon = props.Icon or variant.icon,
		Size = 18,
		Color = iconToken,
		Name = "Icon",
	})
	icon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	icon.Instance.ZIndex = 6

	local textBlock = Primitives.Create("Frame", {
		Name = "Text",
		Parent = header,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -74, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 5,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = textBlock,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Primitives.Create("UIListLayout", {
		Parent = textBlock,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 2),
	})
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = textBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(titleText),
		TextSize = 14,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 5,
	})
	Theme:Bind(title, "TextColor3", "Text")
	local description = nil
	if contentText and contentText ~= "" then
		description = Primitives.Create("TextLabel", {
			Name = "Content",
			Parent = textBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(contentText),
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 5,
		})
		Theme:Bind(description, "TextColor3", "TextSecondary")
	end

	local handle = {
		ID = id,
		Title = titleText,
		Content = contentText,
		Instance = slot,
		Card = card,
		Closed = false,
		Hovered = false,
		_Duration = duration,
		_Persistent = persistent,
		_ProgressTween = nil,
		_CloseConnection = nil,
	}
	if canClose then
		local closeButton = Primitives.IconButton({
			Parent = header,
			Icon = "lucide:x",
			Size = 24,
			IconSize = 13,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			Name = "Close",
			OnClick = function()
				handle:Hide()
			end,
		})
		closeButton.Instance.ZIndex = 6
	end

	if props.Actions and #props.Actions > 0 then
		local actionsFrame = Primitives.Create("Frame", {
			Name = "Actions",
			Parent = content,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			ZIndex = 4,
		})
		Primitives.Create("UIListLayout", {
			Parent = actionsFrame,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 6),
		})
		local count = #props.Actions
		for index, action in props.Actions do
			local button = Primitives.Button({
				Parent = actionsFrame,
				Title = action.Title or "Action",
				Icon = action.Icon,
				Style = action.Style or action.Variant or "Secondary",
				Size = UDim2.new(1 / count, -(6 * (count - 1)) / count, 0, 32),
				Height = 32,
				IconSize = 14,
				TextSize = 12,
				LayoutOrder = index,
				OnClick = function()
					if typeof(action.OnClick) == "function" then
						Util.SafeCall("Notification.Action", action.OnClick, handle)
					end
					if action.Close ~= false and action.KeepOpen ~= true then
						handle:Hide()
					end
				end,
			})
			button.Instance.ZIndex = 5
		end
	end

	if not persistent then
		local bar = Primitives.Create("Frame", {
			Name = "Duration",
			Parent = card,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 2.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 8,
		})
		Primitives.GradientFill(bar, iconToken, "Accent2", 0)
		local ok, tween = pcall(function()
			local info = TweenInfo.new(duration, Enum.EasingStyle.Linear)
			local created = Services.TweenService:Create(bar, info, {
				Size = UDim2.new(0, 0, 0, 2.5),
			})
			created:Play()
			return created
		end)
		if ok then
			handle._ProgressTween = tween
		end
	end

	function handle:_DestroySlot()
		if slot.Parent then
			Theme:Cleanup(slot)
			slot:Destroy()
		end
		local index = table.find(controller.Live, handle)
		if index then
			table.remove(controller.Live, index)
		end
	end

	function handle:Hide()
		if self.Closed then
			return
		end
		self.Closed = true
		if self._ProgressTween then
			pcall(function()
				self._ProgressTween:Cancel()
			end)
		end
		if useCanvas then
			Anim.Tween(card, 0.22, {
				GroupTransparency = 1,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		else
			Anim.Tween(card, 0.22, {
				BackgroundTransparency = 1,
			})
		end
		Anim.Scale(cardScale, 0.94, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.22, function()
			handle:_DestroySlot()
		end)
		return handle
	end
	function handle:Dismiss()
		return handle:Hide()
	end

	card.MouseEnter:Connect(function()
		handle.Hovered = true
		if handle._ProgressTween then
			pcall(function()
				handle._ProgressTween:Pause()
			end)
		end
	end)
	card.MouseLeave:Connect(function()
		handle.Hovered = false
		if handle._ProgressTween and not handle.Closed then
			pcall(function()
				handle._ProgressTween:Play()
			end)
		end
	end)

	table.insert(self.Live, handle)
	while #self.Live > self.MaxLive do
		local oldest = self.Live[1]
		if oldest == handle then
			break
		end
		oldest:Hide()
		table.remove(self.Live, 1)
	end

	if useCanvas then
		Anim.Tween(card, 0.34, {
			GroupTransparency = 0,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
	Anim.Scale(cardScale, 1, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	Haptic.Notify()

	if not persistent then
		task.spawn(function()
			local remaining = duration
			while remaining > 0 and not handle.Closed do
				local dt = task.wait(0.05)
				if not handle.Hovered then
					remaining -= dt
				end
			end
			if not handle.Closed then
				handle:Hide()
			end
		end)
	end
	return handle
end

function Notification:Toast(props, sourceWindow)
	props = props or {}
	local toast = table.clone(props)
	toast.Title = props.Title or "Toast"
	toast.Content = props.Content or props.Subtitle
	toast.Duration = props.Duration or 3
	return self:Push(toast, sourceWindow)
end

function Notification:Clear()
	for index = #self.Live, 1, -1 do
		local handle = self.Live[index]
		if handle and not handle.Closed then
			handle:Hide()
		end
	end
	table.clear(self.Live)
end

function Notification:Destroy()
	self:Clear()
	if self.ScreenGui then
		Theme:Cleanup(self.ScreenGui)
		self.ScreenGui:Destroy()
		self.ScreenGui = nil
	end
end

return Notification
end function __FLINT_BUNDLE.o():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.o if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.o=v end return v.c end end do local function __modImpl()
local Filesystem = __FLINT_BUNDLE.e()
local Services = __FLINT_BUNDLE.c()
local Util = __FLINT_BUNDLE.h()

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
end function __FLINT_BUNDLE.p():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.p if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.p=v end return v.c end end do local function __modImpl()
local Services = __FLINT_BUNDLE.c()
local Util = __FLINT_BUNDLE.h()

local Pointer = {}

function Pointer.Get(input)
	local userInput = Services.UserInputService
	if input and input.UserInputType == Enum.UserInputType.Touch then
		return Vector2.new(input.Position.X, input.Position.Y)
	end
	local ok, location = pcall(function()
		return userInput:GetMouseLocation()
	end)
	if ok and location then
		return Vector2.new(location.X, location.Y)
	end
	return Vector2.new(input and input.Position.X or 0, input and input.Position.Y or 0)
end

function Pointer.Matches(startInput, input)
	if not startInput or not input then
		return false
	end
	if startInput.UserInputType == Enum.UserInputType.Touch then
		return startInput == input
	end
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.MouseButton1
end

function Pointer.Releases(startInput, input)
	if not startInput or not input then
		return false
	end
	return startInput == input
		or (
			startInput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseButton1
		)
end

function Pointer.Bind(options)
	options = options or {}
	local target = options.Target
	local userInput = Services.UserInputService
	local activeInput = nil
	local connections = {}

	local function Disconnect()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		activeInput = nil
	end

	connections[#connections + 1] = target.InputBegan:Connect(function(input)
		if activeInput then
			return
		end
		if not Util.IsClickInput(input) then
			return
		end
		if options.CanStart and not options.CanStart(input) then
			return
		end
		activeInput = input
		local cursor = Pointer.Get(input)
		if options.Start then
			options.Start(input, cursor)
		end
	end)

	connections[#connections + 1] = userInput.InputChanged:Connect(function(input)
		if not activeInput or not Pointer.Matches(activeInput, input) then
			return
		end
		if options.Move then
			options.Move(Pointer.Get(input), input)
		end
	end)

	connections[#connections + 1] = userInput.InputEnded:Connect(function(input)
		if not activeInput or not Pointer.Releases(activeInput, input) then
			return
		end
		activeInput = nil
		if options.End then
			options.End(Pointer.Get(input), input)
		end
	end)

	connections[#connections + 1] = userInput.WindowFocusReleased:Connect(function()
		if activeInput then
			activeInput = nil
			if options.Cancel then
				options.Cancel()
			end
		end
	end)

	return {
		Disconnect = Disconnect,
		IsActive = function()
			return activeInput ~= nil
		end,
	}
end

return Pointer
end function __FLINT_BUNDLE.q():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.q if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.q=v end return v.c end end do local function __modImpl()
local Haptic = __FLINT_BUNDLE.d()
local Primitives = __FLINT_BUNDLE.m()
local Signal = __FLINT_BUNDLE.f()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()

local Base = {}
local inheritedMethods = {
	"SetEnabled",
	"Lock",
	"Unlock",
	"IsLocked",
	"Reset",
	"ApplyVisible",
	"SetVisible",
	"SetSectionHidden",
	"SetTitle",
	"SetDescription",
	"SetIcon",
	"SetTooltip",
	"Destroy",
}

function Base.Init(self, ctx, kind, props, defaultValue, fallbackTitle)
	for _, name in inheritedMethods do
		if self[name] == nil then
			self[name] = Base[name]
		end
	end
	props = props or {}
	self.Kind = kind
	self.Window = ctx.Window
	self.Tab = ctx.Tab
	self.Host = ctx.Host or ctx.Tab
	self._Parent = ctx.Parent
	self.Title = props.Title or props.Name or fallbackTitle or kind
	self.Description = props.Description or props.Content
	self.Icon = props.Icon
	self.TooltipText = props.Tooltip
	self.Enabled = props.Enabled ~= false and props.Locked ~= true and props.Locked ~= "true" and props.Disabled ~= true
	self.LockReason = typeof(props.Locked) == "string" and props.Locked or nil
	self._UserVisible = true
	self._SectionHidden = false
	self.OnChanged = Signal.new(kind .. "Changed")
	self.DefaultValue = defaultValue
	self.Value = defaultValue
	self.value = defaultValue
	self.Callback = props.OnChanged or props.Callback or props.OnChange or props.OnSwitch or props.OnToggle
	self.Flag = self.Window:_ResolveFlag(props, self.Title)
	return self
end

function Base.BuildCard(self, options)
	options = options or {}
	options.Parent = options.Parent or self._Parent
	options.Title = options.Title ~= nil and options.Title or self.Title
	options.Description = options.Description ~= nil and options.Description or self.Description
	options.Icon = options.Icon ~= nil and options.Icon or self.Icon
	local card = Primitives.Card(options)
	self.Card = card
	self.Instance = card.Instance
	self.HoverState = card.HoverState
	if self.TooltipText and self.Window and self.Window.AttachTooltip then
		self._TooltipBinding = self.Window:AttachTooltip(card.Instance, function()
			return self.TooltipText
		end)
	end
	return card
end

function Base.SetTooltip(self, text)
	self.TooltipText = text
	if
		text
		and text ~= ""
		and not self._TooltipBinding
		and self.Instance
		and self.Window
		and self.Window.AttachTooltip
	then
		self._TooltipBinding = self.Window:AttachTooltip(self.Instance, function()
			return self.TooltipText
		end)
	elseif (text == nil or text == "") and self._TooltipBinding then
		self._TooltipBinding.Disconnect()
		self._TooltipBinding = nil
	end
	return self
end

function Base.Notify(self, silent, ...)
	self.value = self.Value
	self.OnChanged:Fire(self.Value, ...)
	if not silent then
		if self.Callback then
			Util.SafeCall(self.Kind .. ".Callback", self.Callback, self.Value, ...)
		end
		if self.Window then
			self.Window:_Persist(self)
		end
	end
end

function Base.Dim(self, dim)
	if not self.Card then
		return
	end
	Primitives.SetDim(self.Card.Title, dim, 0)
	Primitives.SetDim(self.Card.Description, dim, Theme:Get("TextSecondary").Transparency)
	if self.Card.Icon then
		self.Card.Icon:SetColor(dim and "TextMuted" or (self.IconColor or "Accent"))
	end
end

function Base.SetEnabled(self, enabled, reason)
	enabled = enabled == true
	if self.Enabled == enabled and self.LockReason == reason then
		return self
	end
	self.Enabled = enabled
	self.Locked = not enabled
	self.LockReason = reason
	if self.HoverState then
		self.HoverState.disabled = not enabled
		if not enabled and self.HoverState.ApplyHover then
			self.HoverState.ApplyHover(false, true)
		end
	end
	if self.Instance then
		self.Instance.Active = enabled
	end
	Base.Dim(self, not enabled)
	if self.OnEnabledChanged then
		self:OnEnabledChanged(enabled)
	end
	return self
end

function Base.Lock(self, reason)
	return self:SetEnabled(false, reason or "Locked")
end

function Base.Unlock(self)
	return self:SetEnabled(true, nil)
end

function Base.IsLocked(self)
	return not self.Enabled
end

function Base.Reset(self)
	if self.Deserialize and typeof(self.DefaultValue) == "table" then
		self:Set(Util.DeepCopy(self.DefaultValue), true)
	else
		self:Set(self.DefaultValue, true)
	end
	return self
end

function Base.OnChangedConnect(self, callback)
	return self.OnChanged:Connect(callback)
end

function Base.ApplyVisible(self)
	if not self.Instance then
		return
	end
	self.Instance.Visible = self._UserVisible ~= false and not self._SectionHidden
end

function Base.SetVisible(self, visible)
	self._UserVisible = visible ~= false
	Base.ApplyVisible(self)
	return self
end

function Base.SetSectionHidden(self, hidden)
	self._SectionHidden = hidden == true
	Base.ApplyVisible(self)
end

function Base.SetTitle(self, title)
	self.Title = tostring(title)
	if self.Card and self.Card.Title then
		self.Card.Title.Text = self.Title
	end
	return self
end

function Base.SetDescription(self, description)
	self.Description = description
	local text = description ~= nil and tostring(description) or ""
	if self.Card and self.Card.Description then
		self.Card.Description.Text = text
		self.Card.Description.Visible = text ~= ""
	elseif self.Card and self.Card.TitleBlock and text ~= "" then
		local desc = Primitives.Create("TextLabel", {
			Name = "Description",
			Parent = self.Card.TitleBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = text,
			TextSize = 12,
			FontFace = __FLINT_BUNDLE.b()
.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 2,
		})
		Theme:Bind(desc, "TextColor3", "TextSecondary")
		self.Card.Description = desc
	end
	return self
end

function Base.SetIcon(self, icon)
	self.Icon = icon
	if self.Card and self.Card.Icon then
		self.Card.Icon:Set(icon)
	end
	return self
end

function Base.Destroy(self)
	self._Destroyed = true
	if self._TooltipBinding then
		self._TooltipBinding.Disconnect()
		self._TooltipBinding = nil
	end
	if self.OnChanged then
		self.OnChanged:DisconnectAll()
	end
	if self.Window and self.Flag and self.Window._Registry[self.Flag] == self then
		self.Window._Registry[self.Flag] = nil
	end
	if self.Instance then
		Theme:Cleanup(self.Instance)
		if self.Instance.Parent then
			self.Instance:Destroy()
		end
	end
end

function Base.Register(self)
	if self.Window then
		self.Window:_RegisterControl(self, self.Flag)
	end
	return self
end

function Base.Click()
	Haptic.Click()
end

return Base
end function __FLINT_BUNDLE.r():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.r if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.r=v end return v.c end end do local function __modImpl()local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Base = __FLINT_BUNDLE.r()

local Actions = {}

local buttonVariants = {
	Glass = {
		fill = "Card",
		hoverFill = "CardHover",
		stroke = "CardBorder",
		hoverStroke = "CardBorderHover",
		title = "Text",
		description = "TextSecondary",
		icon = "Accent",
		hoverIcon = "Accent",
		badge = "AccentSoft",
		badgeExtra = 0,
	},
	Primary = {
		fill = "Accent",
		hoverFill = "Accent2",
		stroke = "AccentBorder",
		hoverStroke = "TextOnAccent",
		hoverStrokeExtra = 0.35,
		title = "TextOnAccent",
		description = "TextOnAccent",
		descriptionExtra = 0.18,
		icon = "TextOnAccent",
		hoverIcon = "TextOnAccent",
		badge = "White",
		badgeExtra = 0.82,
	},
	Danger = {
		fill = "DangerSoft",
		hoverFill = "DangerSoft",
		stroke = "DangerBorder",
		hoverStroke = "Danger",
		title = "Danger",
		description = "Danger",
		descriptionExtra = 0.25,
		icon = "Danger",
		hoverIcon = "Danger",
		badge = "Danger",
		badgeExtra = 0.86,
	},
	Secondary = {
		fill = "Button",
		hoverFill = "ButtonHover",
		stroke = "ButtonBorder",
		hoverStroke = "CardBorderHover",
		title = "Text",
		description = "TextSecondary",
		icon = "TextSecondary",
		hoverIcon = "Text",
		badge = "AccentSoft",
		badgeExtra = 0,
	},
	Success = {
		fill = "SuccessSoft",
		hoverFill = "SuccessSoft",
		stroke = "SuccessBorder",
		hoverStroke = "Success",
		title = "Success",
		description = "Success",
		descriptionExtra = 0.25,
		icon = "Success",
		hoverIcon = "Success",
		badge = "Success",
		badgeExtra = 0.86,
	},
	Ghost = {
		fill = "White",
		fillExtra = 1,
		hoverFill = "Card",
		hoverFillExtra = 0,
		stroke = "White",
		strokeExtra = 1,
		hoverStroke = "CardBorder",
		title = "Text",
		description = "TextSecondary",
		icon = "TextSecondary",
		hoverIcon = "Text",
		badge = "AccentSoft",
		badgeExtra = 0,
	},
}

function Actions.Button(ctx, props)
	props = props or {}
	local window = ctx.Window
	local self = {
		Kind = "Button",
		Window = window,
		Tab = ctx.Tab,
		Title = props.Title or props.Name or "Button",
		Description = props.Description or props.Content,
		Icon = props.Icon,
		Enabled = props.Enabled ~= false and props.Locked ~= true and props.Disabled ~= true,
		Variant = props.Variant or props.Style or "Glass",
		Hovered = false,
		_UserVisible = true,
		_SectionHidden = false,
	}
	self.Locked = not self.Enabled
	self.LockReason = typeof(props.Locked) == "string" and props.Locked or nil
	self.OnClick = props.OnClick or props.Callback
	local style = buttonVariants[self.Variant] or buttonVariants.Glass

	local root = Primitives.Create("TextButton", {
		Name = "ButtonCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = self.Enabled,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	local stroke = Primitives.Stroke(root, style.stroke, 1, style.strokeExtra or 0)
	Primitives.Shade(root, 0, 0.08, 90)
	local scale = Primitives.Create("UIScale", {
		Parent = root,
		Scale = 1,
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 3),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local badge = nil
	local badgeIcon = nil
	if self.Icon then
		badge = Primitives.Create("Frame", {
			Name = "IconBadge",
			Parent = header,
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 2,
		})
		Primitives.Corner(badge, 10)
		badgeIcon = Icon.Create({
			Parent = badge,
			Icon = self.Icon,
			Size = 18,
			Color = style.icon,
			Name = "Icon",
		})
		badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
		badgeIcon.Instance.ZIndex = 3
	end
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -76, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = self.Title,
		TextSize = 15,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 2,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = title,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	local trailing = Icon.Create({
		Parent = header,
		Icon = props.TrailingIcon or "lucide:chevron-right",
		Size = 16,
		Color = style.icon,
		LayoutOrder = 3,
		Name = "Trailing",
	})
	trailing.Instance.ZIndex = 2
	local description = nil
	if self.Description and self.Description ~= "" then
		description = Primitives.Create("TextLabel", {
			Name = "Description",
			Parent = content,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = self.Description,
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 2,
		})
	end
	self.Instance = root
	self.Content = content
	self.TitleLabel = title
	self.DescriptionLabel = description
	self.Badge = badge
	self.IconHandle = badgeIcon
	self.Trailing = trailing
	self.Stroke = stroke
	self.Scale = scale

	local function ApplyState(instant)
		local hovered = self.Hovered and self.Enabled
		local fill = Theme:Get(hovered and style.hoverFill or style.fill)
		local fillExtra = hovered and (style.hoverFillExtra or 0) or (style.fillExtra or 0)
		if not self.Enabled then
			fillExtra += 0.25
		end
		local border = Theme:Get(hovered and style.hoverStroke or style.stroke)
		local borderExtra = hovered and (style.hoverStrokeExtra or 0) or (style.strokeExtra or 0)
		local titleColor = Theme:Get(style.title)
		local descColor = Theme:Get(style.description)
		local descTransparency =
			math.clamp(descColor.Transparency + (style.descriptionExtra or 0) + (self.Enabled and 0 or 0.35), 0, 1)
		local badgeColor = Theme:Get(style.badge)
		local badgeTransparency =
			math.clamp(badgeColor.Transparency + (style.badgeExtra or 0) + (self.Enabled and 0 or 0.25), 0, 1)
		local iconToken = hovered and style.hoverIcon or style.icon
		local function SetAll()
			root.BackgroundColor3 = fill.Color
			root.BackgroundTransparency = math.clamp(fill.Transparency + fillExtra, 0, 1)
			stroke.Color = border.Color
			stroke.Transparency = math.clamp(border.Transparency + borderExtra, 0, 1)
			title.TextColor3 = titleColor.Color
			title.TextTransparency = self.Enabled and titleColor.Transparency or 0.42
			if description then
				description.TextColor3 = descColor.Color
				description.TextTransparency = descTransparency
			end
			if badge then
				badge.BackgroundColor3 = badgeColor.Color
				badge.BackgroundTransparency = badgeTransparency
			end
		end
		if instant then
			SetAll()
		else
			Anim.Tween(root, 0.18, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + fillExtra, 0, 1),
			})
			Anim.Tween(stroke, 0.18, {
				Color = border.Color,
				Transparency = math.clamp(border.Transparency + borderExtra, 0, 1),
			})
			Anim.Tween(title, 0.18, {
				TextColor3 = titleColor.Color,
				TextTransparency = self.Enabled and titleColor.Transparency or 0.42,
			})
			if description then
				Anim.Tween(description, 0.18, {
					TextColor3 = descColor.Color,
					TextTransparency = descTransparency,
				})
			end
			if badge then
				Anim.Tween(badge, 0.18, {
					BackgroundColor3 = badgeColor.Color,
					BackgroundTransparency = badgeTransparency,
				})
			end
		end
		if badgeIcon then
			badgeIcon:SetColor(iconToken)
		end
		trailing:SetColor(iconToken)
	end
	self._ApplyState = ApplyState
	local themeConnection = Theme.OnChange:Connect(function()
		ApplyState(true)
	end)
	if window then
		window:_Track(themeConnection)
	end
	root.MouseEnter:Connect(function()
		if not self.Enabled then
			return
		end
		self.Hovered = true
		ApplyState(false)
		Anim.Scale(scale, 1.012, 0.18)
	end)
	root.MouseLeave:Connect(function()
		self.Hovered = false
		ApplyState(false)
		Anim.Scale(scale, 1, 0.18)
	end)
	root.InputBegan:Connect(function(input)
		if self.Enabled and Util.IsClickInput(input) then
			Anim.Scale(scale, 0.985, 0.08)
		end
	end)
	root.InputEnded:Connect(function(input)
		if Util.IsClickInput(input) then
			Anim.Scale(scale, self.Hovered and 1.012 or 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	root.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		Haptic.Click()
		if window and window._CloseDropdowns then
			window:_CloseDropdowns(nil)
		end
		if typeof(self.OnClick) == "function" then
			Util.SafeCall("Button.OnClick", self.OnClick, self)
		end
	end)

	function self:SetTitle(value)
		self.Title = tostring(value)
		title.Text = self.Title
		return self
	end

	function self:SetDescription(value)
		self.Description = value
		local text = value ~= nil and tostring(value) or ""
		if description then
			description.Text = text
			description.Visible = text ~= ""
		elseif text ~= "" then
			description = Primitives.Create("TextLabel", {
				Name = "Description",
				Parent = content,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = text,
				TextSize = 12,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = 2,
				ZIndex = 2,
			})
			self.DescriptionLabel = description
			ApplyState(true)
		end
		return self
	end

	function self:SetIcon(value)
		self.Icon = value
		if badgeIcon then
			badgeIcon:Set(value)
		elseif value ~= nil and value ~= "" then
			badge = Primitives.Create("Frame", {
				Name = "IconBadge",
				Parent = header,
				Size = UDim2.fromOffset(34, 34),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				LayoutOrder = 1,
				ZIndex = 2,
			})
			Primitives.Corner(badge, 10)
			badgeIcon = Icon.Create({
				Parent = badge,
				Icon = value,
				Size = 18,
				Color = style.icon,
				Name = "Icon",
			})
			badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
			badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
			badgeIcon.Instance.ZIndex = 3
			self.Badge = badge
			self.IconHandle = badgeIcon
			ApplyState(true)
		end
		return self
	end

	function self:SetEnabled(enabled, reason)
		enabled = enabled == true
		self.Enabled = enabled
		self.Locked = not enabled
		self.LockReason = reason
		root.Active = enabled
		if not enabled then
			self.Hovered = false
		end
		ApplyState(false)
		return self
	end

	function self:Lock(reason)
		return self:SetEnabled(false, reason or "Locked")
	end

	function self:Unlock()
		return self:SetEnabled(true, nil)
	end

	function self:IsLocked()
		return not self.Enabled
	end

	function self:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end

	function self:SetVisible(visible)
		self._UserVisible = visible ~= false
		self:ApplyVisible()
		return self
	end

	function self:SetSectionHidden(hidden)
		self._SectionHidden = hidden == true
		self:ApplyVisible()
		return self
	end

	function self:SetEnabledReason(reason)
		self.LockReason = reason
		return self
	end

	function self:Destroy()
		themeConnection:Disconnect()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end

	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	ApplyState(true)
	return self
end

function Actions.ButtonGroup(ctx, props)
	props = props or {}
	local window = ctx.Window
	local actions = props.Actions or props.Buttons or {}
	local direction = props.Direction or "Horizontal"
	local gap = props.Gap or 8
	local horizontal = direction ~= "Vertical" and direction ~= "vertical"
	local root = Primitives.Create("Frame", {
		Name = "ButtonGroup",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, gap),
	})
	local count = #actions
	local buttons = {}
	for index, action in actions do
		local height = action.Height or props.Height or 38
		local size
		if horizontal then
			size = UDim2.new(1 / count, -(gap * (count - 1)) / count, 0, height)
		else
			size = UDim2.new(1, 0, 0, height)
		end
		local handle = Primitives.Button({
			Parent = root,
			Title = action.Title or action.Name or "Button",
			Icon = action.Icon,
			Style = action.Style or action.Variant or props.Style or "Secondary",
			Size = size,
			Height = height,
			FullWidth = not horizontal,
			LayoutOrder = index,
			OnClick = function(buttonHandle)
				if typeof(action.OnClick) == "function" then
					Util.SafeCall("ButtonGroup.OnClick", action.OnClick, buttonHandle)
				end
			end,
		})
		buttons[#buttons + 1] = handle
	end
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	local groupHandle = {
		Kind = "ButtonGroup",
		Instance = root,
		Buttons = buttons,
		Window = window,
		_UserVisible = true,
		_SectionHidden = false,
	}
	function groupHandle:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end
	function groupHandle:SetEnabled(enabled)
		for _, button in buttons do
			button:SetEnabled(enabled)
		end
		return self
	end
	function groupHandle:Lock()
		return self:SetEnabled(false)
	end
	function groupHandle:Unlock()
		return self:SetEnabled(true)
	end
	function groupHandle:IsLocked()
		for _, button in buttons do
			if button.Enabled then
				return false
			end
		end
		return #buttons > 0
	end
	function groupHandle:SetVisible(visible)
		self._UserVisible = visible ~= false
		self:ApplyVisible()
		return self
	end
	function groupHandle:SetSectionHidden(hidden)
		self._SectionHidden = hidden == true
		self:ApplyVisible()
		return self
	end
	function groupHandle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	return groupHandle
end

function Actions.Custom(ctx, props)
	props = props or {}
	local window = ctx.Window
	local self = setmetatable({}, {
		__index = Base,
	})
	Base.Init(self, ctx, "Custom", props, props.Value, props.Title or "Custom")
	self.IconColor = props.IconColor or "Accent"
	self.Render = props.Render or props.render
	self.Update = props.Update or props.update
	self._Connections = {}
	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true
	local renderFrame = Primitives.Create("Frame", {
		Name = "CustomFrame",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, props.Height or 64),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = self.Enabled,
	})
	self.RenderFrame = renderFrame

	function self:Set(value, silent)
		local changed = value ~= self.Value
		self.Value = value
		self.value = value
		if typeof(self.Update) == "function" then
			Util.SafeCall("Custom.Update", self.Update, renderFrame, value, Theme)
		end
		if changed or not silent then
			Base.Notify(self, silent)
		end
		return self
	end

	function self:Connect(signal, callback)
		local connection = signal:Connect(callback)
		self._Connections[#self._Connections + 1] = connection
		return connection
	end

	function self:Serialize()
		local valueType = typeof(self.Value)
		if valueType == "string" or valueType == "number" or valueType == "boolean" then
			return self.Value
		end
		return nil
	end

	function self:Deserialize(value)
		return value
	end

	function self:OnEnabledChanged(enabled)
		renderFrame.Active = enabled
	end

	function self:Destroy()
		for _, connection in self._Connections do
			connection:Disconnect()
		end
		table.clear(self._Connections)
		if self._ThemeConnection then
			self._ThemeConnection:Disconnect()
		end
		Base.Destroy(self)
	end

	if typeof(self.Render) == "function" then
		Util.SafeCall("Custom.Render", self.Render, renderFrame, self, Theme)
	end
	if typeof(self.Update) == "function" then
		Util.SafeCall("Custom.Update", self.Update, renderFrame, self.Value, Theme)
	end
	self._ThemeConnection = Theme.OnChange:Connect(function()
		if typeof(self.Update) == "function" and not self._Destroyed then
			Util.SafeCall("Custom.Update", self.Update, renderFrame, self.Value, Theme)
		end
	end)
	if window then
		window:_Track(self._ThemeConnection)
	end
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Actions
end function __FLINT_BUNDLE.s():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.s if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.s=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()
local Base = __FLINT_BUNDLE.r()

local Checkbox = {}
Checkbox.__index = Checkbox

function Checkbox.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Checkbox)
	Base.Init(self, ctx, "Checkbox", props, props.Value == true, "Checkbox")
	self.IconColor = props.IconColor or "Accent"
	local card = Base.BuildCard(self, {
		Clickable = true,
		RightWidth = 30,
		RightHeight = 36,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
	})
	local box = Primitives.Create("Frame", {
		Name = "Checkbox",
		Parent = card.Right,
		Size = UDim2.fromOffset(24, 24),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Primitives.Corner(box, 8)
	local stroke = Primitives.Stroke(box, "SwitchBorder", 1, 0)
	local check = Icon.Create({
		Parent = box,
		Icon = props.CheckboxIcon or "lucide:check",
		Size = 14,
		Color = "TextOnAccent",
		Name = "Check",
	})
	check.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	check.Instance.Position = UDim2.fromScale(0.5, 0.5)
	check.Instance.ZIndex = 4
	local checkScale = Primitives.Create("UIScale", {
		Parent = check.Instance,
		Scale = 0.4,
	})
	self.Box = box
	self.Stroke = stroke
	self.Check = check
	self.CheckScale = checkScale

	function self:_ApplyState(animate)
		local on = self.Value == true
		local fill = Theme:Get(on and "Accent" or "SwitchOff")
		local border = Theme:Get(on and "AccentBorder" or "SwitchBorder")
		local extra = self.Enabled and 0 or 0.22
		if animate then
			Anim.Tween(box, 0.2, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			Anim.Tween(stroke, 0.2, {
				Color = border.Color,
				Transparency = math.clamp(border.Transparency + extra, 0, 1),
			})
			Anim.Scale(checkScale, on and 1 or 0.4, 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			box.BackgroundColor3 = fill.Color
			box.BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1)
			stroke.Color = border.Color
			stroke.Transparency = math.clamp(border.Transparency + extra, 0, 1)
			checkScale.Scale = on and 1 or 0.4
		end
		check.Instance.Visible = on
	end

	function self:Set(value, silent)
		value = value == true
		if self.Value == value then
			self:_ApplyState(false)
			return self
		end
		self.Value = value
		self:_ApplyState(true)
		Base.Notify(self, silent)
		return self
	end

	function self:Toggle()
		if not self.Enabled then
			return self
		end
		Haptic.Click()
		return self:Set(not self.Value)
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return value == true
	end

	function self:OnEnabledChanged(enabled)
		card.Instance.Active = enabled
		self:_ApplyState(false)
	end

	function self:Destroy()
		if self._ThemeConnection then
			self._ThemeConnection:Disconnect()
		end
		Base.Destroy(self)
	end

	self._ThemeConnection = Theme.OnChange:Connect(function()
		self:_ApplyState(false)
	end)
	if self.Window then
		self.Window:_Track(self._ThemeConnection)
	end
	self:_ApplyState(false)
	card.Instance.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		self:Toggle()
	end)
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Checkbox
end function __FLINT_BUNDLE.t():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.t if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.t=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Pointer = __FLINT_BUNDLE.q()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Base = __FLINT_BUNDLE.r()

local Colorpicker = {}
Colorpicker.__index = Colorpicker

local Presets = {
	Color3.fromHex("#0A84FF"),
	Color3.fromHex("#BF5AF2"),
	Color3.fromHex("#FF375F"),
	Color3.fromHex("#FF453A"),
	Color3.fromHex("#FF9F0A"),
	Color3.fromHex("#FFD60A"),
	Color3.fromHex("#30D158"),
	Color3.fromHex("#FFFFFF"),
}

local function BuildStripes(parent, radius, count, baseZIndex)
	local stripes = Primitives.Create("Frame", {
		Name = "Stripes",
		Parent = parent,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(185, 190, 201),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ZIndex = baseZIndex or 1,
	})
	Primitives.Corner(stripes, radius or 0)
	Primitives.Create("UIListLayout", {
		Parent = stripes,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
	})
	for index = 1, count do
		local dark = index % 2 == 0
		Primitives.Create("Frame", {
			Name = "Cell",
			Parent = stripes,
			Size = UDim2.new(1 / count, 0, 1, 0),
			BackgroundColor3 = dark and Color3.fromRGB(48, 52, 62) or Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = dark and 0.58 or 0.32,
			BorderSizePixel = 0,
			LayoutOrder = index,
			ZIndex = (baseZIndex or 1) + 1,
		})
	end
	return stripes
end

local function NormalizeInput(value, fallbackColor)
	if typeof(value) == "table" then
		local color = Util.ToColor3(value.Color or value) or fallbackColor
		local transparency = value.Transparency
		if transparency == nil then
			transparency = value.Alpha ~= nil and (1 - value.Alpha) or nil
		end
		return color, transparency
	end
	return Util.ToColor3(value) or fallbackColor, nil
end

function Colorpicker.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Colorpicker)
	local initialColor = Util.ToColor3(props.Color or props.Value or "#0A84FF") or Color3.fromHex("#0A84FF")
	local initialTransparency = props.Transparency
	if initialTransparency == nil then
		initialTransparency = props.Alpha ~= nil and (1 - props.Alpha) or 0
	end
	initialTransparency = Util.Clamp(tonumber(initialTransparency) or 0, 0, 1)
	Base.Init(self, ctx, "Colorpicker", props, initialColor, "Color")
	self.DefaultValue = {
		Color = initialColor,
		Transparency = initialTransparency,
	}
	self.IconColor = props.IconColor or "Accent"
	self.Transparency = initialTransparency
	self.Open = false
	self.IsTransparent = props.IsTransparent ~= false
	local h, s, v = initialColor:ToHSV()
	self.H = h
	self.S = s
	self.V = v

	local card = Base.BuildCard(self, {
		RightWidth = 50,
		RightHeight = 36,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Body = true,
		BodyVisible = false,
	})
	card.Body.Visible = true

	local swatch = Primitives.Create("TextButton", {
		Name = "Swatch",
		Parent = card.Right,
		Size = UDim2.fromOffset(42, 32),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 4,
	})
	Primitives.Corner(swatch, 10)
	Theme:Bind(swatch, "BackgroundColor3", "Field")
	local swatchStroke = Primitives.Stroke(swatch, "FieldBorder", 1, 0)
	BuildStripes(swatch, 10, 8, 4)
	local colorLayer = Primitives.Create("Frame", {
		Name = "ColorLayer",
		Parent = swatch,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = initialColor,
		BackgroundTransparency = initialTransparency,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	Primitives.Corner(colorLayer, 10)
	local swatchScale = Primitives.Create("UIScale", {
		Parent = swatch,
		Scale = 1,
	})
	self.Swatch = swatch
	self.SwatchStroke = swatchStroke
	self.ColorLayer = colorLayer
	self.SwatchScale = swatchScale

	local picker = Primitives.Create("Frame", {
		Name = "Picker",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
	})
	Primitives.Create("UIListLayout", {
		Parent = picker,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local pickerScale = Primitives.Create("UIScale", {
		Parent = picker,
		Scale = 1,
	})
	self.Picker = picker
	self.PickerScale = pickerScale

	local saturationArea = Primitives.Create("Frame", {
		Name = "SaturationValue",
		Parent = picker,
		Size = UDim2.new(1, 0, 0, 150),
		BackgroundColor3 = Color3.fromHSV(self.H, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 1,
		Active = true,
		ZIndex = 3,
	})
	Primitives.Corner(saturationArea, 12)
	local whiteOverlay = Primitives.Create("Frame", {
		Name = "WhiteOverlay",
		Parent = saturationArea,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 4,
	})
	Primitives.Corner(whiteOverlay, 12)
	Primitives.Create("UIGradient", {
		Parent = whiteOverlay,
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 0,
	})
	local blackOverlay = Primitives.Create("Frame", {
		Name = "BlackOverlay",
		Parent = saturationArea,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 5,
	})
	Primitives.Corner(blackOverlay, 12)
	Primitives.Create("UIGradient", {
		Parent = blackOverlay,
		Color = ColorSequence.new(Color3.new(0, 0, 0)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Rotation = 90,
	})
	local svCursor = Primitives.Create("Frame", {
		Name = "Cursor",
		Parent = saturationArea,
		Size = UDim2.fromOffset(16, 16),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(self.S, 1 - self.V),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	Primitives.Corner(svCursor, 999)
	local svCursorStroke = Primitives.Stroke(svCursor, "White", 2, 0)
	Primitives.Shadow(svCursor, "Shadow", 8, 0, 0, 0, 0.2)
	self.SaturationArea = saturationArea
	self.SVCursor = svCursor
	self.SVStroke = svCursorStroke

	local hueWrap = Primitives.Create("Frame", {
		Name = "Hue",
		Parent = picker,
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	})
	local hueBar = Primitives.Create("Frame", {
		Name = "HueBar",
		Parent = hueWrap,
		Size = UDim2.new(1, 0, 0, 14),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	})
	Primitives.Corner(hueBar, 999)
	Primitives.Create("UIGradient", {
		Parent = hueBar,
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
			ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
			ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
			ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
		}),
	})
	local hueCursor = Primitives.Create("Frame", {
		Name = "HueCursor",
		Parent = hueWrap,
		Size = UDim2.fromOffset(8, 20),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(self.H, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	Primitives.Corner(hueCursor, 999)
	Primitives.Stroke(hueCursor, "GlassEdge", 1, 0.65)
	Primitives.Shadow(hueCursor, "Shadow", 6, 0, 0, 0, 0.2)
	local hueHit = Primitives.Create("TextButton", {
		Name = "HueHit",
		Parent = hueWrap,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
	})
	self.HueWrap = hueWrap
	self.HueCursor = hueCursor
	self.HueHit = hueHit

	local alphaWrap = Primitives.Create("Frame", {
		Name = "Alpha",
		Parent = picker,
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Visible = self.IsTransparent,
	})
	local alphaBar = Primitives.Create("Frame", {
		Name = "AlphaBar",
		Parent = alphaWrap,
		Size = UDim2.new(1, 0, 0, 14),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	})
	Primitives.Corner(alphaBar, 999)
	BuildStripes(alphaBar, 999, 24, 2)
	local alphaTint = Primitives.Create("Frame", {
		Name = "Tint",
		Parent = alphaBar,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = initialColor,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	Primitives.Corner(alphaTint, 999)
	local alphaGradient = Primitives.Create("UIGradient", {
		Parent = alphaTint,
		Rotation = 0,
		Color = ColorSequence.new(initialColor),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})
	local alphaCursor = Primitives.Create("Frame", {
		Name = "AlphaCursor",
		Parent = alphaWrap,
		Size = UDim2.fromOffset(8, 20),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1 - self.Transparency, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 8,
	})
	Primitives.Corner(alphaCursor, 999)
	Primitives.Stroke(alphaCursor, "GlassEdge", 1, 0.65)
	Primitives.Shadow(alphaCursor, "Shadow", 6, 0, 0, 0, 0.2)
	local alphaHit = Primitives.Create("TextButton", {
		Name = "AlphaHit",
		Parent = alphaWrap,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 9,
	})
	self.AlphaWrap = alphaWrap
	self.AlphaTint = alphaTint
	self.AlphaGradient = alphaGradient
	self.AlphaCursor = alphaCursor
	self.AlphaHit = alphaHit

	local bottomRow = Primitives.Create("Frame", {
		Name = "BottomRow",
		Parent = picker,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 4,
	})
	Primitives.Create("UIListLayout", {
		Parent = bottomRow,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})
	local hexField = Primitives.Create("Frame", {
		Name = "HexField",
		Parent = bottomRow,
		Size = UDim2.fromOffset(108, 34),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	Primitives.Corner(hexField, 10)
	Theme:Bind(hexField, "BackgroundColor3", "Field")
	local hexStroke = Primitives.Stroke(hexField, "FieldBorder", 1, 0)
	local hexBox = Primitives.Create("TextBox", {
		Name = "HexBox",
		Parent = hexField,
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = Util.ToHex(initialColor),
		PlaceholderText = "#RRGGBB",
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 12,
		FontFace = Fonts.Get("SemiBold"),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		TextEditable = self.Enabled,
		ZIndex = 3,
	})
	Theme:Bind(hexBox, "TextColor3", "Text")
	Theme:Bind(hexBox, "PlaceholderColor3", "Placeholder")
	self.HexField = hexField
	self.HexStroke = hexStroke
	self.HexBox = hexBox

	local presetsFrame = Primitives.Create("Frame", {
		Name = "Presets",
		Parent = bottomRow,
		Size = UDim2.new(1, -116, 0, 34),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 2,
	})
	Primitives.Create("UIListLayout", {
		Parent = presetsFrame,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
	})
	local presetButtons = {}
	for index, preset in Presets do
		local presetButton = Primitives.Create("TextButton", {
			Name = "Preset",
			Parent = presetsFrame,
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = preset,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = index,
		})
		Primitives.Corner(presetButton, 999)
		Primitives.Stroke(presetButton, "GlassEdge", 1, 0.78)
		presetButton.Activated:Connect(function()
			if not self.Enabled then
				return
			end
			Haptic.Click()
			self:Set(preset, nil, false)
		end)
		presetButtons[#presetButtons + 1] = presetButton
	end

	local function SetHexStroke(token)
		local resolved = Theme:Get(token)
		Anim.Tween(hexStroke, 0.14, {
			Color = resolved.Color,
			Transparency = resolved.Transparency,
		})
	end

	function self:_CurrentColor()
		return Color3.fromHSV(self.H, self.S, self.V)
	end

	function self:_Refresh(updateHex)
		local color = self:_CurrentColor()
		saturationArea.BackgroundColor3 = Color3.fromHSV(self.H, 1, 1)
		svCursor.Position = UDim2.new(self.S, 0, 1 - self.V, 0)
		hueCursor.Position = UDim2.new(self.H, 0, 0.5, 0)
		alphaTint.BackgroundColor3 = color
		alphaGradient.Color = ColorSequence.new(color)
		alphaCursor.Position = UDim2.new(1 - self.Transparency, 0, 0.5, 0)
		colorLayer.BackgroundColor3 = color
		colorLayer.BackgroundTransparency = self.Transparency
		if updateHex ~= false then
			hexBox.Text = Util.ToHex(color)
		end
	end

	function self:_Commit(silent)
		local color = self:_CurrentColor()
		local changed = color ~= self.Value or self.Transparency ~= self._LastTransparency
		self.Value = color
		self.value = color
		self._LastTransparency = self.Transparency
		self:_Refresh(true)
		if changed or not silent then
			Base.Notify(self, silent, self.Transparency)
		end
	end

	function self:_SetSV(cursor)
		local position = saturationArea.AbsolutePosition
		local size = saturationArea.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			return
		end
		self.S = math.clamp((cursor.X - position.X) / size.X, 0, 1)
		self.V = math.clamp(1 - (cursor.Y - position.Y) / size.Y, 0, 1)
		self:_Commit(false)
	end

	function self:_SetHue(cursor)
		local position = hueWrap.AbsolutePosition
		local size = hueWrap.AbsoluteSize
		if size.X <= 0 then
			return
		end
		self.H = math.clamp((cursor.X - position.X) / size.X, 0, 1)
		self:_Commit(false)
	end

	function self:_SetAlpha(cursor)
		local position = alphaWrap.AbsolutePosition
		local size = alphaWrap.AbsoluteSize
		if size.X <= 0 then
			return
		end
		local alpha = math.clamp((cursor.X - position.X) / size.X, 0, 1)
		self.Transparency = 1 - alpha
		self:_Commit(false)
	end

	local function BindArea(target, handler)
		local drag = Pointer.Bind({
			Target = target,
			CanStart = function()
				return self.Enabled
			end,
			Start = function(_, cursor)
				handler(cursor)
			end,
			Move = function(cursor)
				handler(cursor)
			end,
			End = function()
				Haptic.Click()
				self:_Commit(true)
			end,
		})
		self._Drags = self._Drags or {}
		self._Drags[#self._Drags + 1] = drag
		if self.Window then
			self.Window:_Track({
				Disconnect = function()
					drag.Disconnect()
				end,
			})
		end
		return drag
	end

	BindArea(saturationArea, function(cursor)
		self:_SetSV(cursor)
	end)
	BindArea(hueHit, function(cursor)
		self:_SetHue(cursor)
	end)
	BindArea(alphaHit, function(cursor)
		self:_SetAlpha(cursor)
	end)

	local function SetOpen(self, open)
		open = open == true and self.Enabled
		if self.Open == open then
			return
		end
		self.Open = open
		if open then
			picker.Visible = true
			pickerScale.Scale = 0.96
			Anim.Scale(pickerScale, 1, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local accent = Theme:Get("AccentBorder")
			Anim.Tween(swatchStroke, 0.16, {
				Color = accent.Color,
				Transparency = accent.Transparency,
			})
			self:_Refresh(true)
		else
			picker.Visible = false
			local border = Theme:Get("FieldBorder")
			Anim.Tween(swatchStroke, 0.16, {
				Color = border.Color,
				Transparency = border.Transparency,
			})
		end
	end
	self.SetOpen = SetOpen

	swatch.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		Haptic.Click()
		SetOpen(self, not self.Open)
	end)
	swatch.MouseEnter:Connect(function()
		if self.Enabled then
			Anim.Scale(swatchScale, 1.05, 0.16)
		end
	end)
	swatch.MouseLeave:Connect(function()
		Anim.Scale(swatchScale, 1, 0.16)
	end)
	hexBox.Focused:Connect(function()
		SetHexStroke("FieldFocus")
	end)
	hexBox.FocusLost:Connect(function()
		if not self.Enabled then
			hexBox.Text = Util.ToHex(self.Value)
			SetHexStroke("FieldBorder")
			return
		end
		local color = Util.ToColor3(hexBox.Text)
		if color then
			Haptic.Click()
			self:Set(color, nil, false)
			SetHexStroke("FieldBorder")
		else
			Haptic.Error()
			hexBox.Text = Util.ToHex(self.Value)
			SetHexStroke("Danger")
			task.delay(0.6, function()
				if self.HexBox and self.HexBox.Parent then
					SetHexStroke("FieldBorder")
				end
			end)
		end
	end)

	function self:Set(value, transparency, silent)
		local color, tableTransparency = NormalizeInput(value, self.Value)
		if tableTransparency ~= nil then
			transparency = tableTransparency
		end
		if transparency ~= nil then
			self.Transparency = Util.Clamp(tonumber(transparency) or self.Transparency, 0, 1)
		end
		local h, s, v = color:ToHSV()
		if s == 0 then
			h = self.H
		end
		self.H, self.S, self.V = h, s, v
		local changed = color ~= self.Value or self.Transparency ~= self._LastTransparency
		self.Value = color
		self.value = color
		self._LastTransparency = self.Transparency
		self:_Refresh(true)
		if changed or not silent then
			Base.Notify(self, silent, self.Transparency)
		end
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Reset()
		self:Set(Util.DeepCopy(self.DefaultValue), nil, true)
		return self
	end

	function self:GetTransparency()
		return self.Transparency
	end

	function self:Serialize()
		return {
			Color = Util.ToHex(self.Value),
			Transparency = self.Transparency,
		}
	end

	function self:Deserialize(value)
		if typeof(value) == "table" then
			return {
				Color = Util.ToColor3(value.Color) or self.Value,
				Transparency = value.Transparency,
			}
		end
		return {
			Color = Util.ToColor3(value) or self.Value,
			Transparency = self.Transparency,
		}
	end

	function self:OnEnabledChanged(enabled)
		swatch.Active = enabled
		hexBox.TextEditable = enabled
		if not enabled then
			SetOpen(self, false)
		end
	end

	local themeConnection = Theme.OnChange:Connect(function()
		if self._Destroyed then
			return
		end
		local resolved = Theme:Get(self.Open and "AccentBorder" or "FieldBorder")
		swatchStroke.Color = resolved.Color
		swatchStroke.Transparency = resolved.Transparency
	end)
	if self.Window then
		self.Window:_Track(themeConnection)
	end

	function self:Destroy()
		if themeConnection then
			themeConnection:Disconnect()
			themeConnection = nil
		end
		if self._Drags then
			for _, drag in self._Drags do
				drag.Disconnect()
			end
			table.clear(self._Drags)
		end
		Base.Destroy(self)
	end

	self._LastTransparency = self.Transparency
	self:_Refresh(true)
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Colorpicker
end function __FLINT_BUNDLE.u():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.u if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.u=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()

local Layout = {}

local methodMap = {
	{ "Section", "Section" },
	{ "Paragraph", "Paragraph" },
	{ "Text", "Paragraph" },
	{ "Label", "Label" },
	{ "Divider", "Divider" },
	{ "Separator", "Divider" },
	{ "Space", "Space" },
	{ "Button", "Button" },
	{ "ButtonGroup", "ButtonGroup" },
	{ "Switch", "Toggle" },
	{ "Toggle", "Toggle" },
	{ "Checkbox", "Checkbox" },
	{ "Slider", "Slider" },
	{ "Dropdown", "Dropdown" },
	{ "MultiDropdown", "MultiDropdown" },
	{ "Input", "Input" },
	{ "Textbox", "Input" },
	{ "Colorpicker", "Colorpicker" },
	{ "ColorPicker", "Colorpicker" },
	{ "Keybind", "Keybind" },
	{ "Progress", "Progress" },
	{ "Code", "Code" },
	{ "Console", "Console" },
	{ "Image", "Image" },
	{ "Accordion", "Accordion" },
	{ "Group", "Group" },
	{ "Groupbox", "Groupbox" },
	{ "ScrollingFrame", "ScrollingFrame" },
	{ "ScrollFrame", "ScrollingFrame" },
	{ "HStack", "HStack" },
	{ "VStack", "VStack" },
	{ "Stat", "Stat" },
	{ "Badge", "Badge" },
	{ "Viewport", "Viewport" },
	{ "Custom", "Custom" },
	{ "Segmented", "Segmented" },
	{ "Chips", "Chips" },
	{ "Stepper", "Stepper" },
	{ "Callout", "Callout" },
	{ "KeyValue", "KeyValue" },
	{ "RangeSlider", "RangeSlider" },
	{ "Sparkline", "Sparkline" },
	{ "SearchBar", "SearchBar" },
	{ "ConfigManager", "ConfigManager" },
	{ "ThemeManager", "ThemeManager" },
}

function Layout.AttachMethods(container, skip)
	for _, pair in methodMap do
		local name, kind = pair[1], pair[2]
		local method = function(self, properties)
			return self:_Add(kind, properties or {})
		end
		if not (skip and skip[name]) then
			container[name] = method
		end
		container["Create" .. name] = method
	end
	return container
end

function Layout.Container(ctx, kind, props, config)
	props = props or {}
	config = config or {}
	local tab = ctx.Tab
	local window = ctx.Window
	local horizontal = config.Direction == "Horizontal"
	local gap = config.Gap or 8
	local background = config.Background == true

	local root = Primitives.Create("Frame", {
		Name = kind,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = background and 0 or 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	local stroke = nil
	if background then
		Primitives.Corner(root, props.Radius or 16)
		Theme:Bind(root, "BackgroundColor3", props.Fill or "Card")
		stroke = Primitives.Stroke(root, "CardBorder", 1, 0)
		Primitives.Shade(root, 0, 0.08, 90)
		Primitives.Create("UIPadding", {
			Parent = root,
			PaddingTop = UDim.new(0, props.PaddingY or 10),
			PaddingBottom = UDim.new(0, props.PaddingY or 10),
			PaddingLeft = UDim.new(0, props.PaddingX or 12),
			PaddingRight = UDim.new(0, props.PaddingX or 12),
		})
	end
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, gap),
	})

	local container = {
		Kind = kind,
		Instance = root,
		Parent = root,
		Window = window,
		Tab = tab,
		Elements = {},
		Direction = horizontal and "Horizontal" or "Vertical",
		Horizontal = horizontal,
		Background = background,
		Stroke = stroke,
		_Gap = gap,
		_NextOrder = 0,
		_UserVisible = true,
		_SectionHidden = false,
	}

	function container:_Reflow()
		if not horizontal then
			return
		end
		local count = #self.Elements
		if count == 0 then
			return
		end
		for _, element in self.Elements do
			if element.Instance then
				element.Instance.Size = UDim2.new(
					1 / count,
					-(self._Gap * (count - 1)) / count,
					element.Instance.Size.Y.Scale,
					element.Instance.Size.Y.Offset
				)
			end
		end
	end

	function container:_Add(elementKind, properties)
		properties = properties or {}
		properties.LayoutOrder = properties.LayoutOrder or self._NextOrder
		self._NextOrder += 10
		local element = tab:_AddTo(self, elementKind, properties)
		if element then
			self.Elements[#self.Elements + 1] = element
			if horizontal then
				if element.Instance then
					element.Instance.Size =
						UDim2.new(0, 0, element.Instance.Size.Y.Scale, element.Instance.Size.Y.Offset)
					if Capabilities.UIFlexItem and element.Instance:FindFirstChildOfClass("UIFlexItem") == nil then
						Primitives.Create("UIFlexItem", {
							Parent = element.Instance,
							FlexMode = Enum.UIFlexMode.Fill,
						})
					end
				end
				self:_Reflow()
			end
		end
		return element
	end

	function container:_RefreshVisibility()
		local collapsed = false
		for _, element in self.Elements do
			if element.Kind == "Section" then
				collapsed = element.Collapsed == true
				if element.SetSectionHidden then
					element:SetSectionHidden(false)
				end
			elseif element.SetSectionHidden then
				element:SetSectionHidden(collapsed)
			end
			if element._RefreshVisibility and element ~= self then
				element:_RefreshVisibility()
			end
		end
	end

	function container:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end

	function container:SetVisible(visible)
		self._UserVisible = visible ~= false
		self:ApplyVisible()
		return self
	end

	function container:SetSectionHidden(hidden)
		self._SectionHidden = hidden == true
		self:ApplyVisible()
		return self
	end

	function container:SetEnabled()
		return self
	end

	function container:Lock()
		return self
	end

	function container:Unlock()
		return self
	end

	function container:IsLocked()
		return false
	end

	function container:SetTitle(title)
		self.Title = tostring(title)
		if self.TitleLabel then
			self.TitleLabel.Text = self.Title
		end
		return self
	end

	function container:SetDescription(description)
		self.Description = description
		if self.DescriptionLabel then
			self.DescriptionLabel.Text = tostring(description or "")
			self.DescriptionLabel.Visible = description ~= nil and description ~= ""
		end
		return self
	end

	function container:Destroy()
		for _, element in self.Elements do
			if element.Destroy then
				element:Destroy()
			end
		end
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end

	Layout.AttachMethods(container)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return container
end

function Layout.Group(ctx, props)
	props = props or {}
	local direction = props.Direction or "Vertical"
	local horizontal = direction == "Horizontal"
		or direction == "horizontal"
		or direction == "row"
		or direction == "Row"
	local background = props.Background
	if background == nil then
		background = props.Fill ~= nil
	end
	return Layout.Container(ctx, "Group", props, {
		Direction = horizontal and "Horizontal" or "Vertical",
		Gap = props.Gap or props.Padding or 8,
		Background = background == true,
	})
end

function Layout.HStack(ctx, props)
	props = props or {}
	return Layout.Container(ctx, "HStack", props, {
		Direction = "Horizontal",
		Gap = props.Gap or props.Padding or 8,
		Background = props.Background == true,
	})
end

function Layout.VStack(ctx, props)
	props = props or {}
	return Layout.Container(ctx, "VStack", props, {
		Direction = "Vertical",
		Gap = props.Gap or props.Padding or 8,
		Background = props.Background == true,
	})
end

function Layout.Accordion(ctx, props)
	props = props or {}
	local window = ctx.Window
	local tab = ctx.Tab
	local initialOpened = props.Opened == true or props.DefaultOpen == true
	local root = Primitives.Create("Frame", {
		Name = "Accordion",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 0),
	})
	local header = Primitives.Create("TextButton", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 1,
		ZIndex = 3,
	})
	Primitives.Corner(header, 16)
	Theme:Bind(header, "BackgroundColor3", "Card")
	local headerStroke = Primitives.Stroke(header, "CardBorder", 1, 0)
	Primitives.Shade(header, 0, 0.08, 90)
	Primitives.Create("UIPadding", {
		Parent = header,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	})
	local headerContent = Primitives.Create("Frame", {
		Name = "Content",
		Parent = header,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	Primitives.Create("UIListLayout", {
		Parent = headerContent,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local iconWidth = 0
	if props.Icon then
		local badge = Primitives.Create("Frame", {
			Name = "IconBadge",
			Parent = headerContent,
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 5,
		})
		Primitives.Corner(badge, 10)
		Theme:Bind(badge, "BackgroundColor3", "AccentSoft")
		local icon = Icon.Create({
			Parent = badge,
			Icon = props.Icon,
			Size = 18,
			Color = props.IconColor or "Accent",
		})
		icon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Instance.Position = UDim2.fromScale(0.5, 0.5)
		icon.Instance.ZIndex = 6
		iconWidth = 34
	end
	local titleBlock = Primitives.Create("Frame", {
		Name = "TitleBlock",
		Parent = headerContent,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -(iconWidth + 26), 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 5,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = titleBlock,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Primitives.Create("UIListLayout", {
		Parent = titleBlock,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 2),
	})
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = titleBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(props.Title or props.Name or "Accordion"),
		TextSize = 15,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 5,
	})
	Theme:Bind(title, "TextColor3", "Text")
	local description = nil
	if props.Description and props.Description ~= "" then
		description = Primitives.Create("TextLabel", {
			Name = "Description",
			Parent = titleBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(props.Description),
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 5,
		})
		Theme:Bind(description, "TextColor3", "TextSecondary")
	end
	local chevron = Icon.Create({
		Parent = headerContent,
		Icon = "lucide:chevron-down",
		Size = 16,
		Color = "TextMuted",
		LayoutOrder = 3,
		Name = "Chevron",
	})
	chevron.Instance.ZIndex = 5
	chevron.Instance.Rotation = initialOpened and 180 or 0

	local clip = Primitives.Create("Frame", {
		Name = "Clip",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 2,
	})
	Primitives.Create("UIPadding", {
		Parent = clip,
		PaddingTop = UDim.new(0, 8),
	})
	local body = Primitives.Create("Frame", {
		Name = "Body",
		Parent = clip,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	local bodyLayout = Primitives.Create("UIListLayout", {
		Parent = body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})

	local container = Layout.Container(
		{
			Tab = tab,
			Window = window,
			Parent = body,
			Order = 0,
		},
		"Accordion",
		props,
		{
			Direction = "Vertical",
			Gap = 8,
			Background = false,
		}
	)
	container.Instance = root
	container.Parent = body
	container.Header = header
	container.TitleLabel = title
	container.DescriptionLabel = description
	container.Chevron = chevron
	container.Body = body
	container.Clip = clip
	container.Opened = initialOpened
	container.Value = initialOpened
	container.value = initialOpened
	container.DefaultValue = initialOpened
	container.OnChanged = __FLINT_BUNDLE.f()
.new("AccordionChanged")
	container.Callback = props.OnChanged or props.OnChange or props.Callback or props.OnToggle
	container.Flag = typeof(props.Flag) == "string" and props.Flag or nil

	local function ContentHeight()
		local height = bodyLayout.AbsoluteContentSize.Y
		return math.max(height + 8, 8)
	end

	local resizeConn = bodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if container.Opened and clip.Parent then
			clip.Size = UDim2.new(1, 0, 0, ContentHeight())
		end
	end)

	function container:_UpdateClip(animate)
		local target = self.Opened and ContentHeight() or 0
		if animate then
			Anim.Tween(clip, 0.28, {
				Size = UDim2.new(1, 0, 0, target),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			clip.Size = UDim2.new(1, 0, 0, target)
		end
	end

	function container:_OnChildAdded()
		if self.Opened then
			task.defer(function()
				if self.Opened and clip.Parent then
					self:_UpdateClip(false)
				end
			end)
		end
	end

	function container:SetOpened(opened, silent)
		opened = opened == true
		if self.Opened == opened then
			return self
		end
		self.Opened = opened
		self.Value = opened
		self.value = opened
		Anim.Tween(chevron.Instance, 0.26, {
			Rotation = opened and 180 or 0,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		self:_UpdateClip(true)
		self.OnChanged:Fire(opened)
		if not silent then
			Haptic.Click()
			if typeof(self.Callback) == "function" then
__FLINT_BUNDLE.h()
.SafeCall("Accordion.Callback", self.Callback, opened)
			end
			if window then
				window:_Persist(self)
			end
		end
		return self
	end

	function container:Open()
		return self:SetOpened(true)
	end

	function container:Close()
		return self:SetOpened(false)
	end

	function container:Toggle()
		return self:SetOpened(not self.Opened)
	end

	function container:Set(value, silent)
		return self:SetOpened(value == true, silent)
	end

	function container:Reset()
		return self:SetOpened(self.DefaultValue == true, true)
	end

	function container:Serialize()
		return self.Opened
	end

	function container:Deserialize(value)
		return value == true
	end

	header.MouseEnter:Connect(function()
		local fill = Theme:Get("CardHover")
		local border = Theme:Get("CardBorderHover")
		Anim.Tween(header, 0.16, {
			BackgroundColor3 = fill.Color,
			BackgroundTransparency = fill.Transparency,
		})
		Anim.Tween(headerStroke, 0.16, {
			Color = border.Color,
			Transparency = border.Transparency,
		})
	end)
	header.MouseLeave:Connect(function()
		local fill = Theme:Get("Card")
		local border = Theme:Get("CardBorder")
		Anim.Tween(header, 0.16, {
			BackgroundColor3 = fill.Color,
			BackgroundTransparency = fill.Transparency,
		})
		Anim.Tween(headerStroke, 0.16, {
			Color = border.Color,
			Transparency = border.Transparency,
		})
	end)
	header.Activated:Connect(function()
		container:Toggle()
	end)
	local originalAdd = container._Add
	function container:_Add(elementKind, properties)
		local element = originalAdd(self, elementKind, properties)
		if element then
			container:_OnChildAdded()
		end
		return element
	end
	local originalDestroy = container.Destroy
	function container:Destroy()
		if resizeConn then
			resizeConn:Disconnect()
			resizeConn = nil
		end
		self.OnChanged:DisconnectAll()
		originalDestroy(self)
	end
	Layout.AttachMethods(container, {
		Toggle = true,
	})
	container:_UpdateClip(false)
	if container.Flag then
		window:_RegisterControl(container, container.Flag)
	end
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return container
end

return Layout
end function __FLINT_BUNDLE.v():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.v if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.v=v end return v.c end end do local function __modImpl()local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Signal = __FLINT_BUNDLE.f()
local Theme = __FLINT_BUNDLE.j()
local Layout = __FLINT_BUNDLE.v()

local Containers = {}

function Containers.Groupbox(ctx, props)
	props = props or {}
	local window = ctx.Window
	local tab = ctx.Tab
	local collapsible = props.Collapsible == true or props.Collapsed == true
	local collapsed = props.Collapsed == true
	local titleText = props.Title or props.Name or "Groupbox"
	local gap = props.Gap or props.Padding or 8

	local root = Primitives.Create("Frame", {
		Name = "Groupbox_" .. tostring(titleText),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, props.Radius or 16)
	Theme:Bind(root, "BackgroundColor3", props.Fill or "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Shade(root, 0, 0.08, 90)
	Primitives.TopHighlight(root, 32, 0.62, 3)

	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 0),
	})

	local header = Primitives.Create(collapsible and "TextButton" or "Frame", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = collapsible and "" or nil,
		AutoButtonColor = false,
		Active = collapsible,
		LayoutOrder = 1,
		ZIndex = 3,
	})
	Primitives.Create("UIPadding", {
		Parent = header,
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})
	if props.Icon then
		local icon = Icon.Create({
			Parent = header,
			Icon = props.Icon,
			Size = 15,
			Color = props.IconColor or "Accent",
			LayoutOrder = 1,
		})
		icon.Instance.ZIndex = 4
	end
	local titleLabel = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 1, 0) or UDim2.new(1, -60, 1, 0),
		Text = tostring(titleText),
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
		ZIndex = 4,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = titleLabel,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Theme:Bind(titleLabel, "TextColor3", "Text")

	if props.Badge then
		Primitives.Pill({
			Parent = header,
			Text = tostring(props.Badge),
			Fill = "AccentSoft",
			Stroke = "AccentBorder",
			TextColor = "Accent",
			Height = 18,
			TextSize = 10,
			PaddingX = 7,
			LayoutOrder = 3,
			ZIndex = 4,
		})
	end

	local chevron = nil
	if collapsible then
		chevron = Icon.Create({
			Parent = header,
			Icon = "lucide:chevron-down",
			Size = 14,
			Color = "TextMuted",
			LayoutOrder = 4,
			Name = "Chevron",
		})
		chevron.Instance.Rotation = collapsed and 0 or 180
		chevron.Instance.ZIndex = 4
	end

	local separator = Primitives.Create("Frame", {
		Name = "Separator",
		Parent = root,
		Size = UDim2.new(1, -20, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Visible = not collapsed,
	})
	Theme:Bind(separator, "BackgroundColor3", "Separator")

	local body = Primitives.Create("Frame", {
		Name = "Body",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Visible = not collapsed,
	})
	Primitives.Create("UIPadding", {
		Parent = body,
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
	})
	Primitives.Create("UIListLayout", {
		Parent = body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, gap),
	})

	local container = Layout.Container(
		{
			Tab = tab,
			Window = window,
			Parent = nil,
			Order = 0,
		},
		"Groupbox",
		props,
		{
			Direction = "Vertical",
			Gap = gap,
			Background = false,
		}
	)
	local layoutRoot = container.Instance
	container.Instance = root
	container.Parent = body
	container.Header = header
	container.TitleLabel = titleLabel
	container.Body = body
	container.Title = tostring(titleText)
	container.Collapsible = collapsible
	container.Collapsed = collapsed
	container.OnChanged = Signal.new("GroupboxChanged")
	function container:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end
	function container:Destroy()
		for _, element in self.Elements do
			if element.Destroy then
				element:Destroy()
			end
		end
		Theme:Cleanup(root)
		if layoutRoot and layoutRoot.Destroy then
			layoutRoot:Destroy()
		end
		if root.Parent then
			root:Destroy()
		end
	end

	function container:SetCollapsed(state)
		state = state == true
		if self.Collapsed == state then
			return self
		end
		self.Collapsed = state
		body.Visible = not state
		separator.Visible = not state
		if chevron then
			Anim.Tween(chevron.Instance, 0.22, {
				Rotation = state and 0 or 180,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
		Haptic.Click()
		self.OnChanged:Fire(state)
		return self
	end
	function container:Open()
		return self:SetCollapsed(false)
	end
	function container:Close()
		return self:SetCollapsed(true)
	end
	function container:Toggle()
		return self:SetCollapsed(not self.Collapsed)
	end

	if collapsible then
		header.Activated:Connect(function()
			container:Toggle()
		end)
	end

	Layout.AttachMethods(container, { Toggle = collapsible and true or false })
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return container
end

function Containers.ScrollingFrame(ctx, props)
	props = props or {}
	local window = ctx.Window
	local tab = ctx.Tab
	local height = props.Height or 220
	local background = props.Background ~= false
	local gap = props.Gap or props.Padding or 8

	local wrapper = Primitives.Create("Frame", {
		Name = "ScrollingContainer",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = background and 0 or 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = ctx.Order,
	})
	if background then
		Primitives.Corner(wrapper, props.Radius or 16)
		Theme:Bind(wrapper, "BackgroundColor3", props.Fill or "Card")
		Primitives.Stroke(wrapper, "CardBorder", 1, 0)
	end

	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "Scroll",
		Parent = wrapper,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.Never,
	})
	Primitives.Create("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, props.PaddingY or 10),
		PaddingBottom = UDim.new(0, props.PaddingY or 10),
		PaddingLeft = UDim.new(0, props.PaddingX or 10),
		PaddingRight = UDim.new(0, (props.PaddingX or 10) + 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = scroll,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, gap),
	})

	local thumb = Primitives.Create("Frame", {
		Name = "ScrollThumb",
		Parent = wrapper,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -5, 0, 8),
		Size = UDim2.new(0, 4, 0, 36),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 12,
	})
	Primitives.Corner(thumb, 999)
	Theme:Bind(thumb, "BackgroundColor3", "ScrollThumb")

	local thumbToken = 0
	local function UpdateThumb(show)
		local winH = scroll.AbsoluteWindowSize.Y
		local canvasH = scroll.AbsoluteCanvasSize.Y
		if winH <= 0 or canvasH <= winH + 2 then
			thumb.Visible = false
			return
		end
		local maxScroll = math.max(canvasH - winH, 1)
		local ratio = math.clamp(scroll.CanvasPosition.Y / maxScroll, 0, 1)
		local track = math.max(winH - 16, 10)
		local thumbH = math.clamp((winH / canvasH) * track, 20, track)
		thumb.Visible = true
		thumb.Size = UDim2.new(0, 4, 0, thumbH)
		thumb.Position = UDim2.new(1, -5, 0, 8 + ratio * (track - thumbH))
		if show then
			thumbToken += 1
			local token = thumbToken
			thumb.BackgroundTransparency = 0.35
			task.delay(0.9, function()
				if thumbToken == token and thumb.Parent then
					Anim.Tween(thumb, 0.3, { BackgroundTransparency = 1 })
				end
			end)
		end
	end
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		UpdateThumb(true)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		UpdateThumb(false)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
		UpdateThumb(false)
	end)

	local container = Layout.Container(
		{
			Tab = tab,
			Window = window,
			Parent = nil,
			Order = 0,
		},
		"ScrollingFrame",
		props,
		{
			Direction = "Vertical",
			Gap = gap,
			Background = false,
		}
	)
	local layoutRoot = container.Instance
	container.Instance = wrapper
	container.Parent = scroll
	container.Scroll = scroll
	container.Height = height
	function container:ApplyVisible()
		wrapper.Visible = self._UserVisible ~= false and not self._SectionHidden
	end
	function container:Destroy()
		for _, element in self.Elements do
			if element.Destroy then
				element:Destroy()
			end
		end
		Theme:Cleanup(wrapper)
		if layoutRoot and layoutRoot.Destroy then
			layoutRoot:Destroy()
		end
		if wrapper.Parent then
			wrapper:Destroy()
		end
	end

	function container:SetHeight(newHeight)
		self.Height = tonumber(newHeight) or self.Height
		wrapper.Size = UDim2.new(1, 0, 0, self.Height)
		UpdateThumb(false)
		return self
	end
	function container:ScrollToTop()
		Anim.Tween(scroll, 0.25, { CanvasPosition = Vector2.new(0, 0) })
		return self
	end
	function container:ScrollToBottom()
		local maxY = math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y)
		Anim.Tween(scroll, 0.25, { CanvasPosition = Vector2.new(0, maxY) })
		return self
	end

	Layout.AttachMethods(container)
	if ctx.Parent then
		wrapper.Parent = ctx.Parent
	end
	return container
end

return Containers
end function __FLINT_BUNDLE.w():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.w if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.w=v end return v.c end end do local function __modImpl()local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Filesystem = __FLINT_BUNDLE.e()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Pointer = __FLINT_BUNDLE.q()
local Primitives = __FLINT_BUNDLE.m()
local Services = __FLINT_BUNDLE.c()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Base = __FLINT_BUNDLE.r()

local Display = {}

local function AttachVisibility(handle, root)
	handle._UserVisible = true
	handle._SectionHidden = false
	function handle.ApplyVisible()
		root.Visible = handle._UserVisible ~= false and not handle._SectionHidden
	end
	function handle.SetVisible(_, visible)
		handle._UserVisible = visible ~= false
		handle.ApplyVisible()
		return handle
	end
	function handle.SetSectionHidden(_, hidden)
		handle._SectionHidden = hidden == true
		handle.ApplyVisible()
		return handle
	end
	function handle.SetEnabled()
		return handle
	end
	function handle.Lock()
		return handle
	end
	function handle.Unlock()
		return handle
	end
	function handle.IsLocked()
		return false
	end
	return handle
end

function Display.Paragraph(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "Paragraph",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 3),
	})
	local handle = {
		Kind = "Paragraph",
		Instance = root,
		Window = ctx.Window,
	}
	local titleText = props.Title or props.Name
	local bodyText = props.Content or props.Text
	local title = nil
	if titleText then
		local row = Primitives.Create("Frame", {
			Name = "Heading",
			Parent = root,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		Primitives.Create("UIListLayout", {
			Parent = row,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 8),
		})
		local hasIcon = props.Icon ~= nil and props.Icon ~= ""
		if hasIcon then
			local icon = Icon.Create({
				Parent = row,
				Icon = props.Icon,
				Size = 17,
				Color = props.IconColor or "Accent",
				LayoutOrder = 1,
			})
			handle.Icon = icon
		end
		title = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = row,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, hasIcon and -25 or 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(titleText),
			TextSize = props.TextSize or 15,
			FontFace = Fonts.Get("SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = true,
			LayoutOrder = 2,
		})
		if Capabilities.UIFlexItem then
			Primitives.Create("UIFlexItem", {
				Parent = title,
				FlexMode = Enum.UIFlexMode.Fill,
			})
		end
		Theme:Bind(title, "TextColor3", props.TitleColor or "Text")
		handle.TitleLabel = title
	end
	local body = nil
	if bodyText then
		body = Primitives.Create("TextLabel", {
			Name = "Content",
			Parent = root,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(bodyText),
			TextSize = props.ContentSize or 13,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
		})
		Theme:Bind(body, "TextColor3", props.ContentColor or "TextSecondary")
		handle.BodyLabel = body
	end
	handle.Title = titleText
	handle.Content = bodyText
	function handle.Set(_, text)
		handle.Content = tostring(text or "")
		if handle.BodyLabel then
			handle.BodyLabel.Text = handle.Content
		else
			body = Primitives.Create("TextLabel", {
				Name = "Content",
				Parent = root,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = handle.Content,
				TextSize = 13,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = 2,
			})
			Theme:Bind(body, "TextColor3", "TextSecondary")
			handle.BodyLabel = body
		end
		return handle
	end
	function handle.SetTitle(_, text)
		handle.Title = tostring(text or "")
		if handle.TitleLabel then
			handle.TitleLabel.Text = handle.Title
		end
		return handle
	end
	function handle.SetContent(_, text)
		return handle:Set(text)
	end
	function handle.Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Label(ctx, props)
	props = props or {}
	local text = props.Text or props.Title or "Label"
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = props.Uppercase and string.upper(tostring(text)) or tostring(text),
		TextSize = props.TextSize or 12,
		FontFace = Fonts.Get(props.Weight or "SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = props.TextXAlignment or props.Align or Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = ctx.Order,
	})
	Theme:Bind(label, "TextColor3", props.TextColor or "TextSecondary")
	Primitives.Create("UIPadding", {
		Parent = label,
		PaddingTop = UDim.new(0, props.IsPadding and 4 or 1),
		PaddingBottom = UDim.new(0, props.IsPadding and 4 or 1),
		PaddingLeft = UDim.new(0, props.PaddingX or 4),
		PaddingRight = UDim.new(0, props.PaddingX or 4),
	})
	local handle = {
		Kind = "Label",
		Instance = label,
		LabelFrame = label,
		Window = ctx.Window,
		Text = tostring(text),
	}
	function handle.Set(_, value)
		handle.Text = tostring(value or "")
		label.Text = props.Uppercase and string.upper(handle.Text) or handle.Text
		return handle
	end
	function handle.Destroy()
		if label.Parent then
			label:Destroy()
		end
	end
	AttachVisibility(handle, label)
	if ctx.Parent then
		label.Parent = ctx.Parent
	end
	return handle
end

function Display.Divider(ctx, props)
	props = props or {}
	local vertical = props.Orientation == "Vertical" or props.Direction == "Vertical" or props.Vertical == true
	if vertical then
		local root = Primitives.Create("Frame", {
			Name = "VerticalDivider",
			Size = UDim2.new(0, props.Spacing or 9, 0, props.Height or 28),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = ctx.Order,
		})
		local line = Primitives.Create("Frame", {
			Name = "Line",
			Parent = root,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, 1, 1, -4),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
		})
		Theme:Bind(line, "BackgroundColor3", "Separator")
		local handle = {
			Kind = "Divider",
			Instance = root,
			Window = ctx.Window,
			Orientation = "Vertical",
		}
		function handle.SetHeight(_, h)
			root.Size = UDim2.new(0, props.Spacing or 9, 0, tonumber(h) or 28)
			return handle
		end
		function handle.Destroy()
			Theme:Cleanup(root)
			if root.Parent then
				root:Destroy()
			end
		end
		AttachVisibility(handle, root)
		if ctx.Parent then
			root.Parent = ctx.Parent
		end
		return handle
	end
	local root = Primitives.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, props.Spacing or 8),
		PaddingBottom = UDim.new(0, props.Spacing or 8),
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
	})
	local handle = {
		Kind = "Divider",
		Instance = root,
		Window = ctx.Window,
		Text = props.Text or "",
	}
	local function MakeLine(order)
		local line = Primitives.Create("Frame", {
			Name = "Line",
			Parent = root,
			Size = UDim2.new(0, 0, 0, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = order,
		})
		Theme:Bind(line, "BackgroundColor3", "Separator")
		if Capabilities.UIFlexItem then
			Primitives.Create("UIFlexItem", {
				Parent = line,
				FlexMode = Enum.UIFlexMode.Fill,
			})
		end
		return line
	end
	local function Build(text)
		for _, child in root:GetChildren() do
			if child:IsA("GuiObject") or child:IsA("UIListLayout") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		Primitives.Create("UIListLayout", {
			Parent = root,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 10),
		})
		text = text or ""
		if props.Line == false then
			return
		end
		if text == "" then
			local line = MakeLine(1)
			line.Size = UDim2.new(1, 0, 0, 1)
			if Capabilities.UIFlexItem then
				local flex = line:FindFirstChildOfClass("UIFlexItem")
				if flex then
					flex:Destroy()
				end
			end
			return
		end
		if Capabilities.UIFlexItem then
			MakeLine(1)
			local label = Primitives.Create("TextLabel", {
				Name = "Text",
				Parent = root,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 0, 16),
				AutomaticSize = Enum.AutomaticSize.X,
				Text = tostring(text),
				TextSize = 11,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				LayoutOrder = 2,
			})
			Theme:Bind(label, "TextColor3", "TextMuted")
			MakeLine(3)
		else
			local label = Primitives.Create("TextLabel", {
				Name = "Text",
				Parent = root,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 16),
				Text = tostring(text),
				TextSize = 11,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				LayoutOrder = 1,
			})
			Theme:Bind(label, "TextColor3", "TextMuted")
		end
	end
	function handle.Set(_, text)
		handle.Text = tostring(text or "")
		Build(handle.Text)
		return handle
	end
	function handle.Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	Build(handle.Text)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Space(ctx, props)
	props = props or {}
	local height = props.Height or 6
	local root = Primitives.Create("Frame", {
		Name = "Space",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	local handle = {
		Kind = "Space",
		Instance = root,
		Height = height,
		Window = ctx.Window,
	}
	function handle.SetHeight(_, value)
		handle.Height = tonumber(value) or handle.Height
		root.Size = UDim2.new(1, 0, 0, handle.Height)
		return handle
	end
	function handle.Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Image(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "ImageCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", props.Fill or "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Shade(root, 0, 0.08, 90)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	local imageLabel = Primitives.Create("ImageLabel", {
		Name = "Image",
		Parent = root,
		Size = UDim2.new(1, 0, 0, props.Height or 180),
		BackgroundColor3 = Color3.fromRGB(12, 14, 20),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Image = props.Image or props.Source or "",
		ScaleType = props.ScaleType or Enum.ScaleType.Crop,
		ClipsDescendants = true,
		LayoutOrder = 1,
	})
	Primitives.Corner(imageLabel, props.Radius or 12)
	local handle = {
		Kind = "Image",
		Instance = root,
		Image = imageLabel,
		Window = ctx.Window,
		ImageId = props.Image or props.Source or "",
		Height = props.Height or 180,
		AspectRatio = props.AspectRatio,
		Radius = props.Radius or 12,
	}
	local caption = nil
	if props.Caption and props.Caption ~= "" then
		caption = Primitives.Create("TextLabel", {
			Name = "Caption",
			Parent = root,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(props.Caption),
			TextSize = 12,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
		})
		Theme:Bind(caption, "TextColor3", "TextSecondary")
	end
	local function ApplySize()
		if handle.AspectRatio and handle.AspectRatio > 0 then
			local width = root.AbsoluteSize.X - 12
			if width <= 0 then
				width = 300
			end
			local height = math.max(48, math.round(width / handle.AspectRatio))
			imageLabel.Size = UDim2.new(1, 0, 0, height)
			handle.Height = height
		else
			imageLabel.Size = UDim2.new(1, 0, 0, handle.Height)
		end
	end
	local sizeConn = nil
	if props.AspectRatio then
		sizeConn = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(ApplySize)
	end
	local hitbox = nil
	if typeof(props.OnClick) == "function" then
		hitbox = Primitives.Create("TextButton", {
			Name = "ImageHit",
			Parent = imageLabel,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 5,
		})
		hitbox.Activated:Connect(function()
			Haptic.Click()
			Util.SafeCall("Image.OnClick", props.OnClick, handle)
		end)
	end
	function handle:Set(image)
		self.ImageId = image or ""
		imageLabel.Image = self.ImageId
		return self
	end
	function handle:SetHeight(height)
		self.AspectRatio = nil
		self.Height = tonumber(height) or self.Height
		imageLabel.Size = UDim2.new(1, 0, 0, self.Height)
		return self
	end
	function handle:SetAspectRatio(ratio)
		self.AspectRatio = tonumber(ratio)
		if self.AspectRatio and not sizeConn then
			sizeConn = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(ApplySize)
		end
		ApplySize()
		return self
	end
	function handle:Destroy()
		if sizeConn then
			sizeConn:Disconnect()
			sizeConn = nil
		end
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	ApplySize()
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Badge(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "Badge",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	})
	local pill = Primitives.Pill({
		Parent = root,
		Text = props.Title or props.Text or "Badge",
		Icon = props.Icon,
		Fill = props.Fill or "AccentSoft",
		Stroke = props.Stroke or "AccentBorder",
		TextColor = props.TextColor or "Accent",
		IconColor = props.IconColor or props.TextColor or "Accent",
		Height = props.Height or 24,
		LayoutOrder = 1,
	})
	local handle = {
		Kind = "Badge",
		Instance = root,
		Pill = pill,
		Window = ctx.Window,
	}
	function handle.SetText(_, text)
		pill:SetText(text)
		return handle
	end
	function handle.SetTitle(_, text)
		pill:SetText(text)
		return handle
	end
	function handle.SetColor(_, fill, stroke, text)
		pill:SetColor(fill, stroke, text)
		return handle
	end
	function handle.SetIcon(_, icon)
		pill:SetIcon(icon)
		return handle
	end
	function handle.Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Stat(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "Stat",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Shade(root, 0, 0.08, 90)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 4),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})
	if props.Icon then
		local badge = Primitives.Create("Frame", {
			Name = "IconBadge",
			Parent = header,
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		Primitives.Corner(badge, 9)
		Theme:Bind(badge, "BackgroundColor3", props.IconBackground or "AccentSoft")
		local icon = Icon.Create({
			Parent = badge,
			Icon = props.Icon,
			Size = 15,
			Color = props.IconColor or "Accent",
		})
		icon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	end
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -40, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(props.Title or props.Name or "Stat"),
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 2,
	})
	Theme:Bind(title, "TextColor3", "TextSecondary")
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = title,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	local description = nil
	if props.Description then
		description = Primitives.Create("TextLabel", {
			Name = "Description",
			Parent = root,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(props.Description),
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
		})
		Theme:Bind(description, "TextColor3", "TextSecondary")
	end
	local valueRow = Primitives.Create("Frame", {
		Name = "ValueRow",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
	})
	Primitives.Create("UIListLayout", {
		Parent = valueRow,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	local valueLabel = Primitives.Create("TextLabel", {
		Name = "Value",
		Parent = valueRow,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = props.ValueSize or 28,
		FontFace = Fonts.Get("Bold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		LayoutOrder = 1,
	})
	Theme:Bind(valueLabel, "TextColor3", props.ValueColor or "Text")
	local valueScale = Primitives.Create("UIScale", {
		Parent = valueLabel,
		Scale = 1,
	})
	local trendLabel = nil
	if props.Trend then
		trendLabel = Primitives.Create("TextLabel", {
			Name = "Trend",
			Parent = valueRow,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = tostring(props.Trend),
			TextSize = 12,
			FontFace = Fonts.Get("SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
		})
		Theme:Bind(trendLabel, "TextColor3", props.TrendColor or "Success")
	end
	local handle = {
		Kind = "Stat",
		Instance = root,
		Window = ctx.Window,
		Value = tonumber(props.Value) or 0,
		Prefix = props.Prefix or "",
		Suffix = props.Suffix or "",
		Format = props.Format,
		Decimals = props.Decimals,
	}
	function handle:_Format(value)
		if typeof(handle.Format) == "function" then
			local ok, formatted = pcall(handle.Format, value)
			if ok and typeof(formatted) == "string" then
				return formatted
			end
		end
		return handle.Prefix .. Util.FormatNumber(value, handle.Decimals) .. handle.Suffix
	end
	function handle.Set(_, value, animate)
		value = tonumber(value) or 0
		handle.Value = value
		valueLabel.Text = handle:_Format(value)
		if animate ~= false then
			valueScale.Scale = 0.94
			Anim.Tween(valueScale, 0.3, {
				Scale = 1,
			}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
		return handle
	end
	function handle.Get()
		return handle.Value
	end
	function handle.SetTitle(_, text)
		title.Text = tostring(text or "")
		return handle
	end
	function handle.SetDescription(_, text)
		if description then
			description.Text = tostring(text or "")
		elseif text ~= nil and text ~= "" then
			description = Primitives.Create("TextLabel", {
				Name = "Description",
				Parent = root,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = tostring(text),
				TextSize = 12,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = 2,
			})
			Theme:Bind(description, "TextColor3", "TextSecondary")
		end
		return handle
	end
	function handle.SetTrend(_, text, color)
		if trendLabel then
			trendLabel.Text = tostring(text or "")
			trendLabel.Visible = text ~= nil and text ~= ""
			if color then
				Theme:Bind(trendLabel, "TextColor3", color)
			end
		elseif text ~= nil and text ~= "" then
			trendLabel = Primitives.Create("TextLabel", {
				Name = "Trend",
				Parent = valueRow,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 0, 18),
				AutomaticSize = Enum.AutomaticSize.X,
				Text = tostring(text),
				TextSize = 12,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 2,
			})
			Theme:Bind(trendLabel, "TextColor3", color or "Success")
		end
		return handle
	end
	function handle.Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	valueLabel.Text = handle:_Format(handle.Value)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Progress(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local range = props.Range
	local minValue = props.Min
	local maxValue = props.Max
	if range then
		if minValue == nil then
			minValue = range[1] or range.Min
		end
		if maxValue == nil then
			maxValue = range[2] or range.Max
		end
	end
	local steps = Util.IsFinite(props.Steps) and math.floor(props.Steps) or nil
	if steps and steps < 2 then
		steps = nil
	end
	minValue = Util.IsFinite(minValue) and minValue or 0
	maxValue = Util.IsFinite(maxValue) and maxValue or (steps or 1)
	if maxValue < minValue then
		minValue, maxValue = maxValue, minValue
	end
	local initial = Util.Clamp(Util.IsFinite(props.Value) and props.Value or minValue, minValue, maxValue)
	Base.Init(self, ctx, "Progress", props, initial, "Progress")
	self.Min = minValue
	self.Max = maxValue
	self.Steps = steps
	self.Text = props.Text
	self.Format = props.Format
	self.ShowValue = props.ShowValue ~= false
	self.Indeterminate = props.Indeterminate == true
	self._SweepTween = nil

	local card = Base.BuildCard(self, {
		RightWidth = self.ShowValue and 82 or 0,
		RightHeight = 28,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Hover = false,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true
	local readout = Primitives.Create("TextLabel", {
		Name = "Readout",
		Parent = card.Right,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		Visible = self.ShowValue,
	})
	Theme:Bind(readout, "TextColor3", "Accent")
	self.Readout = readout
	local track = nil
	local fill = nil
	local stepFills = nil

	function self:_Ratio()
		local span = self.Max - self.Min
		if span <= 0 then
			return 1
		end
		return Util.Clamp((self.Value - self.Min) / span, 0, 1)
	end

	function self:_FilledSteps()
		if not self.Steps then
			return 0
		end
		return math.clamp(math.round(self:_Ratio() * self.Steps), 0, self.Steps)
	end

	function self:_Readout()
		if self.Text ~= nil then
			return tostring(self.Text)
		end
		if typeof(self.Format) == "function" then
			local ok, formatted = pcall(self.Format, self.Value, self.Min, self.Max)
			if ok and typeof(formatted) == "string" then
				return formatted
			end
		end
		if self.Steps then
			return string.format("%d/%d", self:_FilledSteps(), self.Steps)
		end
		if self.Indeterminate then
			return "..."
		end
		return string.format("%d%%", math.round(self:_Ratio() * 100))
	end

	local function BuildSteps()
		track = Primitives.Create("Frame", {
			Name = "Steps",
			Parent = card.Body,
			Size = UDim2.new(1, 0, 0, 8),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
		Primitives.Create("UIListLayout", {
			Parent = track,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 5),
		})
		stepFills = {}
		local count = self.Steps
		for index = 1, count do
			local segment = Primitives.Create("Frame", {
				Name = "Segment",
				Parent = track,
				Size = UDim2.new(1 / count, -(5 * (count - 1)) / count, 1, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				LayoutOrder = index,
			})
			Primitives.Corner(segment, 999)
			Theme:Bind(segment, "BackgroundColor3", "Track")
			local stepFill = Primitives.Create("Frame", {
				Name = "Fill",
				Parent = segment,
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 2,
			})
			Primitives.Corner(stepFill, 999)
			Primitives.GradientFill(stepFill, "Accent", "Accent2", 0)
			stepFills[index] = stepFill
		end
	end

	local function BuildTrack()
		track = Primitives.Create("Frame", {
			Name = "Track",
			Parent = card.Body,
			Size = UDim2.new(1, 0, 0, 8),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		})
		Primitives.Corner(track, 999)
		Theme:Bind(track, "BackgroundColor3", "Track")
		fill = Primitives.Create("Frame", {
			Name = "Fill",
			Parent = track,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		Primitives.Corner(fill, 999)
		Primitives.GradientFill(fill, "Accent", "Accent2", 0)
	end

	if self.Steps then
		BuildSteps()
	else
		BuildTrack()
	end

	function self:_StopSweep()
		if self._SweepTween then
			pcall(function()
				self._SweepTween:Cancel()
			end)
			self._SweepTween = nil
		end
	end

	function self:_StartSweep()
		if not fill then
			return
		end
		self:_StopSweep()
		fill.Size = UDim2.new(0.36, 0, 1, 0)
		fill.Position = UDim2.new(-0.36, 0, 0, 0)
		local ok, tween = pcall(function()
			local info = TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false)
			local created = Services.TweenService:Create(fill, info, {
				Position = UDim2.new(1, 0, 0, 0),
			})
			created:Play()
			return created
		end)
		if ok then
			self._SweepTween = tween
		end
	end

	function self:_ApplyVisual(animate)
		if self.Steps then
			local filled = self:_FilledSteps()
			for index, stepFill in stepFills do
				local on = index <= filled
				if animate then
					Anim.Tween(stepFill, 0.2, {
						BackgroundTransparency = on and 0 or 1,
					})
				else
					stepFill.BackgroundTransparency = on and 0 or 1
				end
			end
		elseif fill then
			if self.Indeterminate then
				self:_StartSweep()
			else
				self:_StopSweep()
				fill.Position = UDim2.new(0, 0, 0, 0)
				local target = UDim2.new(self:_Ratio(), 0, 1, 0)
				if animate then
					Anim.Tween(fill, 0.4, {
						Size = target,
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				else
					fill.Size = target
				end
			end
		end
		readout.Text = self:_Readout()
	end

	function self:Set(value, silent)
		value = Util.Clamp(tonumber(value) or self.Min, self.Min, self.Max)
		self.Value = value
		self.value = value
		self:_ApplyVisual(true)
		if not silent then
			self.OnChanged:Fire(value)
		end
		return self
	end

	function self:SetRange(minValue, maxValue)
		minValue = tonumber(minValue) or self.Min
		maxValue = tonumber(maxValue) or self.Max
		if maxValue < minValue then
			minValue, maxValue = maxValue, minValue
		end
		self.Min = minValue
		self.Max = maxValue
		self.Value = Util.Clamp(self.Value, self.Min, self.Max)
		self.value = self.Value
		self:_ApplyVisual(false)
		return self
	end

	function self:SetText(text)
		self.Text = text
		readout.Text = self:_Readout()
		return self
	end

	function self:SetIndeterminate(state)
		if self.Steps then
			return self
		end
		state = state == true
		if self.Indeterminate == state then
			return self
		end
		self.Indeterminate = state
		self:_ApplyVisual(false)
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:GetPercentage()
		return self:_Ratio()
	end

	function self:OnEnabledChanged()
		card.Instance.Active = self.Enabled
	end

	function self:Destroy()
		self:_StopSweep()
		Base.Destroy(self)
	end

	self:_ApplyVisual(false)
	Base.Dim(self, not self.Enabled)
	return self
end

function Display.Code(ctx, props)
	props = props or {}
	local window = ctx.Window
	local root = Primitives.Create("Frame", {
		Name = "Code",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "CodeBg")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 0),
	})
	local handle = {
		Kind = "Code",
		Instance = root,
		Window = window,
		Title = props.Title,
		Code = tostring(props.Code or ""),
		CodeSize = props.CodeSize or 13,
		CanCopy = props.CanCopy ~= false,
		MaxHeight = props.MaxHeight,
	}
	local header = nil
	local copyButton = nil
	if props.Title ~= nil or handle.CanCopy then
		header = Primitives.Create("Frame", {
			Name = "Header",
			Parent = root,
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		local title = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = header,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -56, 1, 0),
			Position = UDim2.new(0, 14, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Text = tostring(props.Title or "Code"),
			TextSize = 12,
			FontFace = Fonts.Get("SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		Theme:Bind(title, "TextColor3", "TextSecondary")
		handle.TitleLabel = title
		if handle.CanCopy then
			copyButton = Primitives.IconButton({
				Parent = header,
				Icon = "lucide:copy",
				Size = 26,
				IconSize = 14,
				Fill = "White",
				FillExtra = 1,
				Stroke = "White",
				StrokeExtra = 1,
				Color = "TextSecondary",
				HoverFill = "CardHover",
				HoverColor = "Text",
				Name = "Copy",
			})
			copyButton.Instance.AnchorPoint = Vector2.new(1, 0.5)
			copyButton.Instance.Position = UDim2.new(1, -8, 0.5, 0)
			handle.CopyButton = copyButton
		end
	end
	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "CodeScroll",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 80),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		ScrollingDirection = Enum.ScrollingDirection.XY,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.new(1, 1, 1),
		ScrollBarImageTransparency = 0.6,
		ClipsDescendants = true,
		LayoutOrder = 2,
	})
	Primitives.Create("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	local label = Primitives.Create("TextLabel", {
		Name = "CodeText",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = handle.Code,
		TextSize = handle.CodeSize,
		FontFace = Fonts.Code(),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = false,
		RichText = false,
	})
	Theme:Bind(label, "TextColor3", "CodeText")
	handle.Scroll = scroll
	handle.CodeLabel = label

	local function Measure()
		local lines = 1
		for _ in string.gmatch(handle.Code, "\n") do
			lines += 1
		end
		local lineHeight = math.floor(handle.CodeSize * 1.5)
		local contentHeight = lines * lineHeight + 26
		local maxHeight = math.max(handle.MaxHeight or 260, 52)
		scroll.Size = UDim2.new(1, 0, 0, math.clamp(contentHeight, 52, maxHeight))
	end

	function handle:SetCode(code)
		self.Code = tostring(code or "")
		label.Text = self.Code
		Measure()
		return self
	end

	function handle:Set(code)
		return self:SetCode(code)
	end

	function handle:SetTitle(title)
		self.Title = title
		if self.TitleLabel then
			self.TitleLabel.Text = tostring(title or "Code")
		end
		return self
	end

	function handle:Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	if copyButton then
		copyButton.OnClick = nil
		copyButton.Instance.Activated:Connect(function()
			if Filesystem.SetClipboard(handle.Code) then
				Haptic.Click()
				copyButton:SetIcon("lucide:check")
				copyButton:SetColor("Success", "Success")
				task.delay(1.3, function()
					if copyButton.Instance and copyButton.Instance.Parent then
						copyButton:SetIcon("lucide:copy")
						copyButton:SetColor("TextSecondary", "Text")
					end
				end)
			end
		end)
	end
	Measure()
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Console(ctx, props)
	props = props or {}
	local window = ctx.Window
	local lines = {}
	local maxLines = math.max(1, math.floor(props.MaxLines or 200))
	local follow = props.Follow ~= false
	local handle = {
		Kind = "Console",
		Instance = nil,
		Window = window,
		Title = props.Title or "Console",
		Description = props.Description,
		Height = props.Height or 130,
		Follow = follow,
		MaxLines = maxLines,
	}
	local root = Primitives.Create("Frame", {
		Name = "Console",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "CodeBg")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 0),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -96, 1, 0),
		Position = UDim2.new(0, 14, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = handle.Title,
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Theme:Bind(title, "TextColor3", "Text")
	local actions = Primitives.Create("Frame", {
		Name = "Actions",
		Parent = header,
		Size = UDim2.new(0, 80, 0, 28),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	Primitives.Create("UIListLayout", {
		Parent = actions,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 4),
	})
	local copyButton = Primitives.IconButton({
		Parent = actions,
		Icon = "lucide:copy",
		Size = 26,
		IconSize = 14,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextSecondary",
		HoverFill = "CardHover",
		HoverColor = "Text",
		LayoutOrder = 1,
		Name = "Copy",
	})
	local clearButton = Primitives.IconButton({
		Parent = actions,
		Icon = "lucide:trash",
		Size = 26,
		IconSize = 14,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextSecondary",
		HoverFill = "CardHover",
		HoverColor = "Text",
		LayoutOrder = 2,
		Name = "Clear",
	})
	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "ConsoleScroll",
		Parent = root,
		Size = UDim2.new(1, 0, 0, handle.Height),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		ScrollingDirection = Enum.ScrollingDirection.XY,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.new(1, 1, 1),
		ScrollBarImageTransparency = 0.6,
		ClipsDescendants = true,
		LayoutOrder = 2,
	})
	Primitives.Create("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	local label = Primitives.Create("TextLabel", {
		Name = "Output",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = 12,
		FontFace = Fonts.Code(),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = false,
	})
	Theme:Bind(label, "TextColor3", "CodeText")
	handle.Instance = root
	handle.Scroll = scroll
	handle.Label = label

	local function Render()
		label.Text = #lines > 0 and table.concat(lines, "\n") or " "
		if handle.Follow then
			task.defer(function()
				if scroll.Parent then
					local canvas = scroll.AbsoluteCanvasSize.Y
					local windowSize = scroll.AbsoluteWindowSize.Y
					scroll.CanvasPosition = Vector2.new(0, math.max(0, canvas - windowSize))
				end
			end)
		end
	end

	local function PushRaw(text)
		local normalized = string.gsub(tostring(text or ""), "\r\n", "\n")
		if normalized == "" then
			lines[#lines + 1] = ""
		else
			for line in string.gmatch(normalized .. "\n", "(.-)\n") do
				lines[#lines + 1] = line
			end
		end
		while #lines > handle.MaxLines do
			table.remove(lines, 1)
		end
	end

	function handle:Set(text)
		table.clear(lines)
		PushRaw(text)
		Render()
		return self
	end

	function handle:Append(line)
		PushRaw(line)
		Render()
		return self
	end

	function handle:Clear()
		table.clear(lines)
		Render()
		return self
	end

	function handle:Get()
		return table.concat(lines, "\n")
	end

	function handle:Copy()
		return Filesystem.SetClipboard(self:Get())
	end

	function handle:SetHeight(height)
		self.Height = tonumber(height) or self.Height
		scroll.Size = UDim2.new(1, 0, 0, self.Height)
		return self
	end

	function handle:SetTitle(text)
		self.Title = tostring(text or "")
		title.Text = self.Title
		return self
	end

	function handle:Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	copyButton.Instance.Activated:Connect(function()
		if handle:Copy() then
			Haptic.Click()
			copyButton:SetIcon("lucide:check")
			copyButton:SetColor("Success", "Success")
			task.delay(1.3, function()
				if copyButton.Instance and copyButton.Instance.Parent then
					copyButton:SetIcon("lucide:copy")
					copyButton:SetColor("TextSecondary", "Text")
				end
			end)
		end
	end)
	clearButton.Instance.Activated:Connect(function()
		Haptic.Click()
		handle:Clear()
	end)
	handle:Set(props.Text or "")
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Viewport(ctx, props)
	props = props or {}
	local window = ctx.Window
	local root = Primitives.Create("Frame", {
		Name = "ViewportCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	local viewport = Primitives.Create("ViewportFrame", {
		Name = "Viewport",
		Parent = root,
		Size = UDim2.new(1, 0, 0, props.Height or 170),
		BackgroundColor3 = Color3.fromRGB(10, 12, 20),
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		LayoutOrder = 1,
	})
	Primitives.Corner(viewport, 12)
	pcall(function()
		viewport.Ambient = Color3.fromRGB(170, 175, 195)
		viewport.LightColor = Color3.fromRGB(255, 250, 240)
		viewport.LightDirection = Vector3.new(-0.4, -0.8, -0.6)
	end)
	local camera = Instance.new("Camera")
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	local placeholder = Primitives.Create("TextLabel", {
		Name = "Placeholder",
		Parent = viewport,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Text = "No preview object",
		TextSize = 13,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = 0.45,
		ZIndex = 3,
	})
	local handle = {
		Kind = "Viewport",
		Instance = root,
		ViewportFrame = viewport,
		Camera = camera,
		Window = window,
		Height = props.Height or 170,
		Interactive = props.Interactive == true,
		Object = props.Object,
		Yaw = 0.65,
		Pitch = 0.32,
		Center = Vector3.new(0, 0, 0),
		Distance = 6,
	}
	local world = nil
	local function UpdateCamera()
		local direction = Vector3.new(
			math.sin(handle.Yaw) * math.cos(handle.Pitch),
			math.sin(handle.Pitch),
			math.cos(handle.Yaw) * math.cos(handle.Pitch)
		)
		camera.CFrame = CFrame.lookAt(handle.Center + direction * handle.Distance, handle.Center)
	end
	function handle:SetObject(object)
		self.Object = object
		if world then
			world:Destroy()
			world = nil
		end
		if not object then
			placeholder.Visible = true
			return self
		end
		local ok, created = pcall(function()
			local model = Instance.new("WorldModel")
			model.Parent = viewport
			local clone = object:Clone()
			clone.Parent = model
			return model, clone
		end)
		if not ok or not created then
			placeholder.Visible = true
			return self
		end
		world = created
		placeholder.Visible = false
		local okBox, cf, size = pcall(function()
			return world:GetBoundingBox()
		end)
		if okBox and cf and size then
			self.Center = cf.Position
			local radius = math.max(size.X, size.Y, size.Z, 0.5)
			self.Distance = radius * 2.1 + 2
		end
		UpdateCamera()
		return self
	end
	function handle:Focus()
		UpdateCamera()
		return self
	end
	function handle:SetHeight(height)
		self.Height = tonumber(height) or self.Height
		viewport.Size = UDim2.new(1, 0, 0, self.Height)
		return self
	end
	local drag
	function handle:Destroy()
		if drag then
			drag.Disconnect()
		end
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	drag = Pointer.Bind({
		Target = viewport,
		CanStart = function()
			return handle.Interactive
		end,
		Start = function(_, cursor)
			handle._LastCursor = cursor
		end,
		Move = function(cursor)
			if not handle._LastCursor then
				return
			end
			local delta = cursor - handle._LastCursor
			handle._LastCursor = cursor
			handle.Yaw -= delta.X * 0.012
			handle.Pitch = Util.Clamp(handle.Pitch + delta.Y * 0.012, -1.25, 1.25)
			UpdateCamera()
		end,
		End = function()
			handle._LastCursor = nil
		end,
	})
	if window then
		window:_Track({
			Disconnect = function()
				drag.Disconnect()
			end,
		})
	end
	handle:SetObject(props.Object)
	UpdateCamera()
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

return Display
end function __FLINT_BUNDLE.x():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.x if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.x=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Base = __FLINT_BUNDLE.r()

local Dropdown = {}
Dropdown.__index = Dropdown

local ROW_HEIGHT = 34
local ROW_GAP = 3
local LIST_PADDING = 4

local function NormalizeOptions(options)
	local result = {}
	if typeof(options) ~= "table" then
		return result
	end
	for _, option in options do
		if typeof(option) == "string" then
			result[#result + 1] = {
				Value = option,
				Title = option,
			}
		elseif typeof(option) == "table" then
			local value = option.Value
			if value == nil then
				value = option.Title or option.Name or option[1]
			end
			if value ~= nil then
				value = tostring(value)
				result[#result + 1] = {
					Value = value,
					Title = tostring(option.Title or option.Name or value),
					Icon = option.Icon,
					Description = option.Description,
				}
			end
		end
	end
	return result
end

local function CopySelection(value, multi)
	if multi then
		local result = {}
		local seen = {}
		if typeof(value) == "table" then
			for _, item in value do
				local text = tostring(item)
				if not seen[text] then
					seen[text] = true
					result[#result + 1] = text
				end
			end
		elseif value ~= nil and value ~= "" then
			result[1] = tostring(value)
		end
		return result
	end
	if typeof(value) == "table" then
		value = value[1]
	end
	if value == nil then
		return ""
	end
	return tostring(value)
end

function Dropdown.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Dropdown)
	local multi = props.Multi == true or props.MultiSelect == true or props.IsMulti == true
	local options = NormalizeOptions(props.Options or {})
	local initial = CopySelection(props.Selected ~= nil and props.Selected or props.Value, multi)
	Base.Init(self, ctx, "Dropdown", props, initial, "Dropdown")
	self.IconColor = props.IconColor or "Accent"
	self.Multi = multi
	self.AllowNone = props.AllowNone == true or multi
	self.Options = options
	self.Placeholder = props.Placeholder or "Select an option"
	self._IsOpen = false
	self.MaxVisible = math.max(1, math.floor(props.MaxVisible or 5))
	self.Searchable = props.Searchable == true
		or props.IsSearchBar == true
		or (#options > 6 and props.Searchable ~= false)
	self.SearchText = ""
	self._Rows = {}

	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true
	Primitives.Create("UIListLayout", {
		Parent = card.Body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})

	local trigger = Primitives.Create("TextButton", {
		Name = "Trigger",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 1,
		ZIndex = 3,
	})
	Primitives.Corner(trigger, 12)
	Theme:Bind(trigger, "BackgroundColor3", "Field")
	local triggerStroke = Primitives.Stroke(trigger, "FieldBorder", 1, 0)
	local selectedLabel = Primitives.Create("TextLabel", {
		Name = "Selected",
		Parent = trigger,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -52, 1, 0),
		Position = UDim2.new(0, 14, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = self.Placeholder,
		TextSize = 14,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	})
	Theme:Bind(selectedLabel, "TextColor3", "Placeholder")
	local chevron = Icon.Create({
		Parent = trigger,
		Icon = "lucide:chevron-down",
		Size = 16,
		Color = "TextMuted",
		Name = "Chevron",
	})
	chevron.Instance.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Instance.Position = UDim2.new(1, -14, 0.5, 0)
	chevron.Instance.ZIndex = 5
	self.Trigger = trigger
	self.TriggerStroke = triggerStroke
	self.SelectedLabel = selectedLabel
	self.Chevron = chevron

	local menu = Primitives.Create("Frame", {
		Name = "Menu",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		LayoutOrder = 2,
		ZIndex = 6,
	})
	Primitives.Corner(menu, 12)
	Theme:Bind(menu, "BackgroundColor3", "Menu")
	Primitives.Stroke(menu, "MenuBorder", 1, 0)
	local menuScale = Primitives.Create("UIScale", {
		Parent = menu,
		Scale = 1,
	})
	Primitives.Create("UIPadding", {
		Parent = menu,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = menu,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 6),
	})
	self.Menu = menu
	self.MenuScale = menuScale

	local searchWrap = nil
	local searchBox = nil
	local function EnsureSearch()
		if searchWrap then
			return
		end
		searchWrap = Primitives.Create("Frame", {
			Name = "Search",
			Parent = menu,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 7,
		})
		Primitives.Corner(searchWrap, 9)
		Theme:Bind(searchWrap, "BackgroundColor3", "Field")
		Primitives.Stroke(searchWrap, "FieldBorder", 1, 0)
		local searchIcon = Icon.Create({
			Parent = searchWrap,
			Icon = "lucide:search",
			Size = 14,
			Color = "TextMuted",
			Name = "SearchIcon",
		})
		searchIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
		searchIcon.Instance.Position = UDim2.new(0, 10, 0.5, 0)
		searchIcon.Instance.ZIndex = 8
		searchBox = Primitives.Create("TextBox", {
			Name = "SearchBox",
			Parent = searchWrap,
			Size = UDim2.new(1, -38, 1, 0),
			Position = UDim2.new(0, 30, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			PlaceholderText = "Search options...",
			PlaceholderColor3 = Color3.new(1, 1, 1),
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 12,
			FontFace = Fonts.Get("Medium"),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ClearTextOnFocus = false,
			ZIndex = 8,
		})
		Theme:Bind(searchBox, "TextColor3", "Text")
		Theme:Bind(searchBox, "PlaceholderColor3", "Placeholder")
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			self.SearchText = searchBox.Text
			if self._IsOpen then
				self:_RebuildRows(true)
			end
		end)
		self.SearchWrap = searchWrap
		self.SearchBox = searchBox
	end
	if self.Searchable then
		EnsureSearch()
	end
	self.SearchWrap = searchWrap
	self.SearchBox = searchBox

	local list = Primitives.Create("ScrollingFrame", {
		Name = "Options",
		Parent = menu,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT + LIST_PADDING),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.new(1, 1, 1),
		ScrollBarImageTransparency = 0.55,
		ClipsDescendants = true,
		LayoutOrder = 2,
		ZIndex = 7,
	})
	Primitives.Create("UIListLayout", {
		Parent = list,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, ROW_GAP),
	})
	Primitives.Create("UIPadding", {
		Parent = list,
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 4),
	})
	self.List = list

	local function IsSelected(value)
		if self.Multi then
			return table.find(self.Value, value) ~= nil
		end
		return self.Value == value
	end

	local function FindOption(value)
		for _, option in self.Options do
			if option.Value == value then
				return option
			end
		end
		return nil
	end

	function self:_FilteredOptions()
		local query = string.lower(Util.Trim(self.SearchText))
		if query == "" then
			return self.Options
		end
		local filtered = {}
		for _, option in self.Options do
			if
				string.find(string.lower(option.Title), query, 1, true)
				or string.find(string.lower(option.Value), query, 1, true)
			then
				filtered[#filtered + 1] = option
			end
		end
		return filtered
	end

	function self:_Layout(rowsCount, animate)
		local contentHeight = rowsCount > 0 and (rowsCount * ROW_HEIGHT + (rowsCount - 1) * ROW_GAP + LIST_PADDING)
			or ROW_HEIGHT
		local maxHeight = self.MaxVisible * ROW_HEIGHT + (self.MaxVisible - 1) * ROW_GAP + LIST_PADDING
		local listHeight = math.min(contentHeight, maxHeight)
		local searchHeight = self.Searchable and 40 or 0
		local totalHeight = 12 + searchHeight + listHeight
		if animate then
			Anim.Tween(menu, 0.18, {
				Size = UDim2.new(1, 0, 0, totalHeight),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			menu.Size = UDim2.new(1, 0, 0, totalHeight)
		end
		list.Size = UDim2.new(1, 0, 0, listHeight)
	end

	function self:_RefreshDisplay()
		local titles = {}
		if self.Multi then
			for _, value in self.Value do
				local option = FindOption(value)
				titles[#titles + 1] = option and option.Title or value
			end
		elseif self.Value ~= "" then
			local option = FindOption(self.Value)
			titles[1] = option and option.Title or self.Value
		end
		if #titles == 0 then
			selectedLabel.Text = self.Placeholder
			Theme:Bind(selectedLabel, "TextColor3", "Placeholder")
		elseif self.Multi and #titles > 2 then
			selectedLabel.Text = titles[1] .. ", " .. titles[2] .. " +" .. tostring(#titles - 2)
			Theme:Bind(selectedLabel, "TextColor3", "Text")
		else
			selectedLabel.Text = table.concat(titles, ", ")
			Theme:Bind(selectedLabel, "TextColor3", "Text")
		end
	end

	function self:_RebuildRows(animateHeight, preserveScroll)
		local prevScroll = preserveScroll and list.CanvasPosition or nil
		for _, child in list:GetChildren() do
			if child:IsA("GuiObject") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		table.clear(self._Rows)
		local filtered = self:_FilteredOptions()
		if #filtered == 0 then
			local empty = Primitives.Create("TextLabel", {
				Name = "Empty",
				Parent = list,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, -6, 0, ROW_HEIGHT),
				Text = "No options found",
				TextSize = 12,
				FontFace = Fonts.Get("Medium"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				LayoutOrder = 1,
			})
			Theme:Bind(empty, "TextColor3", "TextMuted")
			self:_Layout(0, animateHeight)
			return
		end
		for index, option in filtered do
			local selected = IsSelected(option.Value)
			local hasDesc = option.Description ~= nil and option.Description ~= ""
			local rowHeight = hasDesc and (ROW_HEIGHT + 12) or ROW_HEIGHT
			local row = Primitives.Create("TextButton", {
				Name = "Option_" .. option.Value,
				Parent = list,
				Size = UDim2.new(1, 0, 0, rowHeight),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = index,
				ZIndex = 8,
			})
			Primitives.Corner(row, 9)
			if selected then
				Theme:Bind(row, "BackgroundColor3", "AccentSoft")
			end
			local leftOffset = 10
			if option.Icon then
				local optionIcon = Icon.Create({
					Parent = row,
					Icon = option.Icon,
					Size = 16,
					Color = selected and "Accent" or "TextSecondary",
					Name = "Icon",
				})
				optionIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
				optionIcon.Instance.Position = UDim2.new(0, 10, 0.5, 0)
				optionIcon.Instance.ZIndex = 10
				leftOffset = 32
			end
			if hasDesc then
				local title = Primitives.Create("TextLabel", {
					Name = "Title",
					Parent = row,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, -leftOffset - 34, 0, 18),
					Position = UDim2.new(0, leftOffset, 0, 6),
					Text = option.Title,
					TextSize = 13,
					FontFace = Fonts.Get("Medium"),
					TextColor3 = Color3.new(1, 1, 1),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 10,
				})
				Theme:Bind(title, "TextColor3", selected and "Accent" or "Text")
				local desc = Primitives.Create("TextLabel", {
					Name = "Description",
					Parent = row,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, -leftOffset - 34, 0, 14),
					Position = UDim2.new(0, leftOffset, 0, 24),
					Text = tostring(option.Description),
					TextSize = 11,
					FontFace = Fonts.Get("Regular"),
					TextColor3 = Color3.new(1, 1, 1),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 10,
				})
				Theme:Bind(desc, "TextColor3", "TextMuted")
			else
				local title = Primitives.Create("TextLabel", {
					Name = "Title",
					Parent = row,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, -leftOffset - 34, 1, 0),
					Position = UDim2.new(0, leftOffset, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					Text = option.Title,
					TextSize = 13,
					FontFace = Fonts.Get("Medium"),
					TextColor3 = Color3.new(1, 1, 1),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 10,
				})
				Theme:Bind(title, "TextColor3", selected and "Accent" or "Text")
			end
			if selected then
				local check = Icon.Create({
					Parent = row,
					Icon = "lucide:check",
					Size = 15,
					Color = "Accent",
					Name = "Check",
				})
				check.Instance.AnchorPoint = Vector2.new(1, 0.5)
				check.Instance.Position = UDim2.new(1, -10, 0.5, 0)
				check.Instance.ZIndex = 10
			end
			row.MouseEnter:Connect(function()
				if selected then
					return
				end
				local fill = Theme:Get("CardHover")
				Anim.Tween(row, 0.12, {
					BackgroundColor3 = fill.Color,
					BackgroundTransparency = math.clamp(fill.Transparency + 0.02, 0, 1),
				})
			end)
			row.MouseLeave:Connect(function()
				if selected then
					return
				end
				local fill = Theme:Get("White")
				Anim.Tween(row, 0.12, {
					BackgroundColor3 = fill.Color,
					BackgroundTransparency = 1,
				})
			end)
			row.Activated:Connect(function()
				self:_Choose(option.Value)
			end)
			self._Rows[#self._Rows + 1] = row
		end
		self:_Layout(#filtered, animateHeight)
		if prevScroll then
			task.defer(function()
				if list.Parent then
					list.CanvasPosition = prevScroll
				end
			end)
		end
	end

	local function ApplyTriggerStroke(open)
		local token = open and "AccentBorder" or "FieldBorder"
		local resolved = Theme:Get(token)
		Anim.Tween(triggerStroke, 0.16, {
			Color = resolved.Color,
			Transparency = resolved.Transparency,
			Thickness = open and 1.5 or 1,
		})
	end

	function self:_OpenMenu()
		if not self.Enabled or self._IsOpen then
			return
		end
		if self.Window then
			self.Window:_CloseDropdowns(self)
		end
		self._IsOpen = true
		menu.Visible = true
		self.SearchText = ""
		if searchBox then
			searchBox.Text = ""
		end
		self:_RebuildRows(false)
		menuScale.Scale = 0.97
		Anim.Scale(menuScale, 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Anim.Tween(chevron.Instance, 0.2, {
			Rotation = 180,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		ApplyTriggerStroke(true)
		Haptic.Click()
	end

	function self:_CloseMenu()
		if not self._IsOpen then
			return
		end
		self._IsOpen = false
		menu.Visible = false
		self.SearchText = ""
		if searchBox then
			searchBox.Text = ""
		end
		Anim.Tween(chevron.Instance, 0.2, {
			Rotation = 0,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		ApplyTriggerStroke(false)
	end
	self.OpenMenu = self._OpenMenu
	self.CloseMenu = self._CloseMenu

	function self:_Choose(value)
		if not self.Enabled then
			return
		end
		Haptic.Click()
		if self.Multi then
			local nextValue = table.clone(self.Value)
			local index = table.find(nextValue, value)
			if index then
				table.remove(nextValue, index)
			else
				nextValue[#nextValue + 1] = value
			end
			self.Value = nextValue
			self.value = nextValue
			self:_RefreshDisplay()
			self:_RebuildRows(true, true)
			Base.Notify(self, false)
		else
			local nextValue = value
			if self.AllowNone and self.Value == value then
				nextValue = ""
			end
			self:_CloseMenu()
			if nextValue ~= self.Value then
				self.Value = nextValue
				self.value = nextValue
				self:_RefreshDisplay()
				Base.Notify(self, false)
			end
		end
	end

	function self:Open()
		self:_OpenMenu()
		return self
	end

	function self:Close()
		self:_CloseMenu()
		return self
	end

	function self:Set(value, silent)
		if self.Multi then
			local nextValue = CopySelection(value, true)
			local pruned = {}
			for _, item in nextValue do
				if FindOption(item) then
					pruned[#pruned + 1] = item
				end
			end
			local changed = #pruned ~= #self.Value
			if not changed then
				for index, item in pruned do
					if self.Value[index] ~= item then
						changed = true
						break
					end
				end
			end
			self.Value = pruned
			self.value = pruned
			self:_RefreshDisplay()
			if self._IsOpen then
				self:_RebuildRows(true)
			end
			if changed or not silent then
				Base.Notify(self, silent)
			end
		else
			local nextValue = CopySelection(value, false)
			if nextValue ~= "" and not FindOption(nextValue) then
				nextValue = ""
			end
			local changed = nextValue ~= self.Value
			self.Value = nextValue
			self.value = nextValue
			self:_RefreshDisplay()
			if self._IsOpen then
				self:_RebuildRows(true)
			end
			if changed or not silent then
				Base.Notify(self, silent)
			end
		end
		return self
	end

	function self:Select(value, silent)
		return self:Set(value, silent)
	end

	function self:Refresh(options)
		self.Options = NormalizeOptions(options)
		local shouldSearch = props.Searchable == true
			or props.IsSearchBar == true
			or (#self.Options > 6 and props.Searchable ~= false)
		if shouldSearch then
			EnsureSearch()
		end
		self.Searchable = shouldSearch and searchWrap ~= nil
		if searchWrap then
			searchWrap.Visible = self.Searchable
		end
		if self.Multi then
			local pruned = {}
			for _, value in self.Value do
				if FindOption(value) then
					pruned[#pruned + 1] = value
				end
			end
			self.Value = pruned
			self.value = pruned
		elseif self.Value ~= "" and not FindOption(self.Value) then
			self.Value = ""
			self.value = ""
		end
		self:_RefreshDisplay()
		if self._IsOpen then
			self:_RebuildRows(true)
		end
		return self
	end

	function self:Clear(silent)
		if self.Multi then
			return self:Set({}, silent)
		end
		return self:Set("", silent)
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		if self.Multi then
			return table.clone(self.Value)
		end
		return self.Value
	end

	function self:Deserialize(value)
		if self.Multi then
			return CopySelection(value, true)
		end
		return CopySelection(value, false)
	end

	function self:OnEnabledChanged(enabled)
		trigger.Active = enabled
		if not enabled then
			self:_CloseMenu()
		end
	end

	function self:Destroy()
		if self.Window and self.Window._Dropdowns then
			self.Window._Dropdowns[self] = nil
		end
		self:_CloseMenu()
		Base.Destroy(self)
	end

	trigger.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		if self._IsOpen then
			self:_CloseMenu()
		else
			self:_OpenMenu()
		end
	end)
	trigger.MouseEnter:Connect(function()
		if self.Enabled and not self._IsOpen then
			local accent = Theme:Get("AccentBorder")
			Anim.Tween(triggerStroke, 0.14, {
				Color = accent.Color,
				Transparency = math.clamp(accent.Transparency + 0.25, 0, 1),
			})
		end
	end)
	trigger.MouseLeave:Connect(function()
		if not self._IsOpen then
			ApplyTriggerStroke(false)
		end
	end)
	if self.Window and self.Window._Dropdowns then
		self.Window._Dropdowns[self] = true
	end
	self:_RefreshDisplay()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Dropdown
end function __FLINT_BUNDLE.y():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.y if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.y=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Filesystem = __FLINT_BUNDLE.e()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Pointer = __FLINT_BUNDLE.q()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Base = __FLINT_BUNDLE.r()

local Extras = {}

local calloutVariants = {
	Info = { soft = "InfoSoft", border = "InfoBorder", color = "Info", icon = "lucide:info" },
	Success = { soft = "SuccessSoft", border = "SuccessBorder", color = "Success", icon = "lucide:check-circle" },
	Warning = { soft = "WarningSoft", border = "WarningBorder", color = "Warning", icon = "lucide:triangle-alert" },
	Danger = { soft = "DangerSoft", border = "DangerBorder", color = "Danger", icon = "lucide:x-circle" },
	Error = { soft = "DangerSoft", border = "DangerBorder", color = "Danger", icon = "lucide:x-circle" },
	Accent = { soft = "AccentSoft", border = "AccentBorder", color = "Accent", icon = "lucide:sparkles" },
}

local function AttachVisibility(handle, root)
	handle._UserVisible = true
	handle._SectionHidden = false
	function handle.ApplyVisible()
		root.Visible = handle._UserVisible ~= false and not handle._SectionHidden
	end
	function handle.SetVisible(_, visible)
		handle._UserVisible = visible ~= false
		handle.ApplyVisible()
		return handle
	end
	function handle.SetSectionHidden(_, hidden)
		handle._SectionHidden = hidden == true
		handle.ApplyVisible()
		return handle
	end
	function handle.SetEnabled()
		return handle
	end
	function handle.Lock()
		return handle
	end
	function handle.Unlock()
		return handle
	end
	function handle.IsLocked()
		return false
	end
	return handle
end

local function NormalizeOptions(options)
	local result = {}
	if typeof(options) ~= "table" then
		return result
	end
	for _, option in options do
		if typeof(option) == "string" or typeof(option) == "number" then
			local str = tostring(option)
			result[#result + 1] = {
				Value = str,
				Title = str,
			}
		elseif typeof(option) == "table" then
			local value = option.Value
			if value == nil then
				value = option.Title or option.Name or option[1]
			end
			if value ~= nil then
				local str = tostring(value)
				result[#result + 1] = {
					Value = str,
					Title = tostring(option.Title or option.Name or str),
					Icon = option.Icon,
				}
			end
		end
	end
	return result
end

function Extras.Segmented(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local options = NormalizeOptions(props.Options or { "Option 1", "Option 2" })
	local initial = props.Selected ~= nil and tostring(props.Selected)
		or (props.Value ~= nil and tostring(props.Value))
		or (options[1] and options[1].Value or "")
	Base.Init(self, ctx, "Segmented", props, initial, "Segmented")
	self.Options = options
	self.IconColor = props.IconColor or "Accent"
	self._Buttons = {}

	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Hover = false,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true

	local bar = Primitives.Create("Frame", {
		Name = "SegmentedBar",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, props.Height or 36),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	})
	Primitives.Corner(bar, 11)
	Theme:Bind(bar, "BackgroundColor3", "Field")
	Primitives.Stroke(bar, "FieldBorder", 1, 0)
	Primitives.Create("UIPadding", {
		Parent = bar,
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 3),
		PaddingLeft = UDim.new(0, 3),
		PaddingRight = UDim.new(0, 3),
	})

	local track = Primitives.Create("Frame", {
		Name = "Track",
		Parent = bar,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	})

	local indicator = Primitives.Create("Frame", {
		Name = "Indicator",
		Parent = track,
		Size = UDim2.new(0.5, 0, 1, 0),
		Position = UDim2.fromScale(0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Corner(indicator, 8)
	Primitives.GradientFill(indicator, "Accent", "Accent2", 90)
	Primitives.Shadow(indicator, "Accent", 10, 2, 0, 0, 0.55)

	local buttonsRow = Primitives.Create("Frame", {
		Name = "Buttons",
		Parent = track,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	self.Bar = bar
	self.Indicator = indicator

	local function SelectedIndex()
		for index, option in self.Options do
			if option.Value == self.Value then
				return index
			end
		end
		return 0
	end

	local function ApplyVisual(animate)
		local count = #self.Options
		local selectedIdx = SelectedIndex()
		if count == 0 or selectedIdx == 0 then
			indicator.Visible = false
		else
			indicator.Visible = true
			local targetSize = UDim2.new(1 / count, 0, 1, 0)
			local targetPos = UDim2.new((selectedIdx - 1) / count, 0, 0, 0)
			if animate then
				Anim.Tween(indicator, 0.24, {
					Size = targetSize,
					Position = targetPos,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			else
				indicator.Size = targetSize
				indicator.Position = targetPos
			end
		end
		for index, entry in self._Buttons do
			local active = index == selectedIdx
			local colorToken = active and "TextOnAccent" or "TextSecondary"
			local resolved = Theme:Get(colorToken)
			if animate then
				Anim.Tween(entry.Label, 0.16, {
					TextColor3 = resolved.Color,
					TextTransparency = self.Enabled and resolved.Transparency or 0.45,
				})
			else
				entry.Label.TextColor3 = resolved.Color
				entry.Label.TextTransparency = self.Enabled and resolved.Transparency or 0.45
			end
			if entry.Icon then
				entry.Icon:SetColor(colorToken)
			end
		end
	end

	local function Rebuild()
		for _, child in buttonsRow:GetChildren() do
			if child:IsA("GuiObject") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		table.clear(self._Buttons)
		local count = #self.Options
		if count == 0 then
			ApplyVisual(false)
			return
		end
		for index, option in self.Options do
			local btn = Primitives.Create("TextButton", {
				Name = "Segment_" .. option.Value,
				Parent = buttonsRow,
				Size = UDim2.new(1 / count, 0, 1, 0),
				Position = UDim2.new((index - 1) / count, 0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = self.Enabled,
				ZIndex = 5,
			})
			local inner = Primitives.Create("Frame", {
				Name = "Inner",
				Parent = btn,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 5,
			})
			Primitives.Create("UIListLayout", {
				Parent = inner,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 5),
			})
			local iconHandle = nil
			if option.Icon then
				iconHandle = Icon.Create({
					Parent = inner,
					Icon = option.Icon,
					Size = 14,
					Color = "TextSecondary",
					LayoutOrder = 1,
				})
				iconHandle.Instance.ZIndex = 6
			end
			local label = Primitives.Create("TextLabel", {
				Name = "Label",
				Parent = inner,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Text = option.Title,
				TextSize = 12,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 2,
				ZIndex = 6,
			})
			btn.Activated:Connect(function()
				if not self.Enabled then
					return
				end
				Haptic.Click()
				self:Set(option.Value, false)
			end)
			self._Buttons[index] = {
				Button = btn,
				Label = label,
				Icon = iconHandle,
			}
		end
		ApplyVisual(false)
	end

	function self:Set(value, silent)
		local str = tostring(value or "")
		local valid = false
		for _, option in self.Options do
			if option.Value == str then
				valid = true
				break
			end
		end
		if not valid then
			return self
		end
		local changed = self.Value ~= str
		self.Value = str
		self.value = str
		ApplyVisual(true)
		if changed or not silent then
			Base.Notify(self, silent)
		end
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Refresh(newOptions)
		self.Options = NormalizeOptions(newOptions)
		local found = false
		for _, option in self.Options do
			if option.Value == self.Value then
				found = true
				break
			end
		end
		if not found then
			self.Value = self.Options[1] and self.Options[1].Value or ""
			self.value = self.Value
		end
		Rebuild()
		return self
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return tostring(value or "")
	end

	function self:OnEnabledChanged(enabled)
		for _, entry in self._Buttons do
			entry.Button.Active = enabled
		end
		ApplyVisual(false)
	end

	local themeConn = Theme.OnChange:Connect(function()
		if not self._Destroyed then
			ApplyVisual(false)
		end
	end)
	if self.Window then
		self.Window:_Track(themeConn)
	end

	function self:Destroy()
		if themeConn then
			themeConn:Disconnect()
			themeConn = nil
		end
		Base.Destroy(self)
	end

	Rebuild()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

function Extras.Chips(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local options = NormalizeOptions(props.Options or {})
	local multi = props.Multi ~= false
	local initial
	if multi then
		initial = {}
		local src = props.Selected or props.Value
		if typeof(src) == "table" then
			local seen = {}
			for _, item in src do
				local str = tostring(item)
				if not seen[str] then
					seen[str] = true
					initial[#initial + 1] = str
				end
			end
		elseif src ~= nil and src ~= "" then
			initial[1] = tostring(src)
		end
	else
		initial = props.Selected ~= nil and tostring(props.Selected)
			or (props.Value ~= nil and tostring(props.Value))
			or ""
	end
	Base.Init(self, ctx, "Chips", props, initial, "Chips")
	self.Options = options
	self.Multi = multi
	self.AllowNone = props.AllowNone ~= false or multi
	self.IconColor = props.IconColor or "Accent"
	self._ChipButtons = {}

	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Hover = false,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true

	local wrap = Primitives.Create("Frame", {
		Name = "ChipsWrap",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Primitives.Create("UIListLayout", {
		Parent = wrap,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		Wraps = true,
	})

	local function IsSelected(value)
		if self.Multi then
			return table.find(self.Value, value) ~= nil
		end
		return self.Value == value
	end

	local function ApplyChipState(entry, selected, animate)
		local fill = Theme:Get(selected and "AccentSoft" or "Field")
		local strokeColor = Theme:Get(selected and "AccentBorder" or "FieldBorder")
		local textColor = Theme:Get(selected and "Accent" or "TextSecondary")
		local extra = self.Enabled and 0 or 0.28
		if animate then
			Anim.Tween(entry.Button, 0.16, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1),
			})
			Anim.Tween(entry.Stroke, 0.16, {
				Color = strokeColor.Color,
				Transparency = math.clamp(strokeColor.Transparency + extra, 0, 1),
			})
			Anim.Tween(entry.Label, 0.16, {
				TextColor3 = textColor.Color,
				TextTransparency = math.clamp(textColor.Transparency + extra, 0, 1),
			})
		else
			entry.Button.BackgroundColor3 = fill.Color
			entry.Button.BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1)
			entry.Stroke.Color = strokeColor.Color
			entry.Stroke.Transparency = math.clamp(strokeColor.Transparency + extra, 0, 1)
			entry.Label.TextColor3 = textColor.Color
			entry.Label.TextTransparency = math.clamp(textColor.Transparency + extra, 0, 1)
		end
		if entry.Icon then
			entry.Icon:SetColor(selected and "Accent" or "TextMuted")
		end
	end

	local function RefreshStates(animate)
		for _, entry in self._ChipButtons do
			ApplyChipState(entry, IsSelected(entry.Value), animate)
		end
	end

	local function Rebuild()
		for _, child in wrap:GetChildren() do
			if child:IsA("GuiObject") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		table.clear(self._ChipButtons)
		for index, option in self.Options do
			local chip = Primitives.Create("TextButton", {
				Name = "Chip_" .. option.Value,
				Parent = wrap,
				Size = UDim2.new(0, 0, 0, 28),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = self.Enabled,
				LayoutOrder = index,
				ZIndex = 3,
			})
			Primitives.Corner(chip, 999)
			local stroke = Primitives.Stroke(chip, "FieldBorder", 1, 0)
			local scale = Primitives.Create("UIScale", {
				Parent = chip,
				Scale = 1,
			})
			Primitives.Create("UIPadding", {
				Parent = chip,
				PaddingLeft = UDim.new(0, 11),
				PaddingRight = UDim.new(0, 11),
			})
			Primitives.Create("UIListLayout", {
				Parent = chip,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 5),
			})
			local iconHandle = nil
			if option.Icon then
				iconHandle = Icon.Create({
					Parent = chip,
					Icon = option.Icon,
					Size = 13,
					Color = "TextMuted",
					LayoutOrder = 1,
				})
				iconHandle.Instance.ZIndex = 4
			end
			local label = Primitives.Create("TextLabel", {
				Name = "Label",
				Parent = chip,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Text = option.Title,
				TextSize = 12,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				LayoutOrder = 2,
				ZIndex = 4,
			})
			local entry = {
				Value = option.Value,
				Button = chip,
				Stroke = stroke,
				Label = label,
				Icon = iconHandle,
			}
			chip.MouseEnter:Connect(function()
				if self.Enabled then
					Anim.Scale(scale, 1.04, 0.14)
				end
			end)
			chip.MouseLeave:Connect(function()
				Anim.Scale(scale, 1, 0.14)
			end)
			chip.Activated:Connect(function()
				if not self.Enabled then
					return
				end
				Haptic.Click()
				if self.Multi then
					local nextValue = table.clone(self.Value)
					local idx = table.find(nextValue, option.Value)
					if idx then
						table.remove(nextValue, idx)
					else
						nextValue[#nextValue + 1] = option.Value
					end
					self:Set(nextValue, false)
				else
					local nextValue = option.Value
					if self.AllowNone and self.Value == option.Value then
						nextValue = ""
					end
					self:Set(nextValue, false)
				end
			end)
			self._ChipButtons[#self._ChipButtons + 1] = entry
		end
		RefreshStates(false)
	end

	function self:Set(value, silent)
		if self.Multi then
			local nextValue = {}
			local seen = {}
			if typeof(value) == "table" then
				for _, item in value do
					local str = tostring(item)
					if not seen[str] then
						seen[str] = true
						nextValue[#nextValue + 1] = str
					end
				end
			elseif value ~= nil and value ~= "" then
				nextValue[1] = tostring(value)
			end
			self.Value = nextValue
			self.value = nextValue
		else
			self.Value = value ~= nil and tostring(value) or ""
			self.value = self.Value
		end
		RefreshStates(true)
		if not silent then
			Base.Notify(self, false)
		end
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Refresh(newOptions)
		self.Options = NormalizeOptions(newOptions)
		Rebuild()
		return self
	end

	function self:Serialize()
		if self.Multi then
			return table.clone(self.Value)
		end
		return self.Value
	end

	function self:Deserialize(value)
		if self.Multi then
			return typeof(value) == "table" and table.clone(value) or {}
		end
		return tostring(value or "")
	end

	function self:OnEnabledChanged(enabled)
		for _, entry in self._ChipButtons do
			entry.Button.Active = enabled
		end
		RefreshStates(false)
	end

	local themeConn = Theme.OnChange:Connect(function()
		if not self._Destroyed then
			RefreshStates(false)
		end
	end)
	if self.Window then
		self.Window:_Track(themeConn)
	end

	function self:Destroy()
		if themeConn then
			themeConn:Disconnect()
			themeConn = nil
		end
		Base.Destroy(self)
	end

	Rebuild()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

function Extras.Stepper(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local minValue = Util.IsFinite(props.Min) and props.Min or 0
	local maxValue = Util.IsFinite(props.Max) and props.Max or 100
	if maxValue < minValue then
		minValue, maxValue = maxValue, minValue
	end
	local step = Util.IsFinite(props.Step) and props.Step > 0 and props.Step or 1
	local initial = Util.RoundToStep(Util.IsFinite(props.Value) and props.Value or minValue, minValue, maxValue, step)
	Base.Init(self, ctx, "Stepper", props, initial, "Stepper")
	self.Min = minValue
	self.Max = maxValue
	self.Step = step
	self.Suffix = props.Suffix or ""
	self.Decimals = props.Decimals
	self.IconColor = props.IconColor or "Accent"

	local card = Base.BuildCard(self, {
		RightWidth = 128,
		RightHeight = 32,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
	})
	local shell = Primitives.Create("Frame", {
		Name = "StepperControl",
		Parent = card.Right,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Corner(shell, 10)
	Theme:Bind(shell, "BackgroundColor3", "Field")
	Primitives.Stroke(shell, "FieldBorder", 1, 0)

	local minusBtn = Primitives.IconButton({
		Parent = shell,
		Icon = "lucide:minus",
		Size = 26,
		IconSize = 13,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextSecondary",
		HoverFill = "CardHover",
		HoverColor = "Text",
		Radius = 8,
		Name = "Decrement",
		ZIndex = 4,
	})
	minusBtn.Instance.AnchorPoint = Vector2.new(0, 0.5)
	minusBtn.Instance.Position = UDim2.new(0, 3, 0.5, 0)

	local plusBtn = Primitives.IconButton({
		Parent = shell,
		Icon = "lucide:plus",
		Size = 26,
		IconSize = 13,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextSecondary",
		HoverFill = "CardHover",
		HoverColor = "Text",
		Radius = 8,
		Name = "Increment",
		ZIndex = 4,
	})
	plusBtn.Instance.AnchorPoint = Vector2.new(1, 0.5)
	plusBtn.Instance.Position = UDim2.new(1, -3, 0.5, 0)

	local readout = Primitives.Create("TextBox", {
		Name = "Value",
		Parent = shell,
		Size = UDim2.new(1, -64, 1, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		TextEditable = self.Enabled,
		ZIndex = 4,
	})
	Theme:Bind(readout, "TextColor3", "Text")
	self.Readout = readout

	local function Refresh()
		readout.Text = Util.FormatNumber(self.Value, self.Decimals) .. self.Suffix
		minusBtn:SetEnabled(self.Enabled and self.Value > self.Min)
		plusBtn:SetEnabled(self.Enabled and self.Value < self.Max)
	end

	function self:Set(value, silent)
		local nextValue = Util.RoundToStep(tonumber(value) or self.Min, self.Min, self.Max, self.Step)
		local changed = nextValue ~= self.Value
		self.Value = nextValue
		self.value = nextValue
		Refresh()
		if changed or not silent then
			Base.Notify(self, silent)
		end
		return self
	end

	function self:Increment()
		return self:Set(self.Value + self.Step, false)
	end

	function self:Decrement()
		return self:Set(self.Value - self.Step, false)
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return Util.RoundToStep(tonumber(value) or self.DefaultValue, self.Min, self.Max, self.Step)
	end

	function self:OnEnabledChanged(enabled)
		readout.TextEditable = enabled
		Refresh()
	end

	minusBtn.Instance.Activated:Connect(function()
		if self.Enabled and self.Value > self.Min then
			Haptic.Click()
			self:Decrement()
		end
	end)
	plusBtn.Instance.Activated:Connect(function()
		if self.Enabled and self.Value < self.Max then
			Haptic.Click()
			self:Increment()
		end
	end)
	readout.FocusLost:Connect(function()
		if not self.Enabled then
			Refresh()
			return
		end
		local cleaned = string.gsub(readout.Text, "[^%d%.%-]", "")
		local num = tonumber(cleaned)
		if num then
			self:Set(num, false)
		else
			Refresh()
		end
	end)

	Refresh()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

function Extras.Callout(ctx, props)
	props = props or {}
	local variantKey = props.Variant or props.Type or "Info"
	local style = calloutVariants[variantKey] or calloutVariants.Info

	local root = Primitives.Create("Frame", {
		Name = "Callout",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 14)
	Theme:Bind(root, "BackgroundColor3", style.soft, 0.04)
	local stroke = Primitives.Stroke(root, style.border, 1, 0.1)

	local accentBar = Primitives.Create("Frame", {
		Name = "AccentBar",
		Parent = root,
		Size = UDim2.new(0, 3, 1, -16),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Corner(accentBar, 999)
	Theme:Bind(accentBar, "BackgroundColor3", style.color)

	local inner = Primitives.Create("Frame", {
		Name = "Inner",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Primitives.Create("UIPadding", {
		Parent = inner,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = inner,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})

	local row = Primitives.Create("Frame", {
		Name = "Header",
		Parent = inner,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 3,
	})
	Primitives.Create("UIListLayout", {
		Parent = row,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local iconHandle = Icon.Create({
		Parent = row,
		Icon = props.Icon or style.icon,
		Size = 18,
		Color = style.color,
		LayoutOrder = 1,
	})
	iconHandle.Instance.ZIndex = 4

	local textBlock = Primitives.Create("Frame", {
		Name = "Text",
		Parent = row,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0)
			or UDim2.new(1, props.Dismissable and -58 or -30, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 4,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = textBlock,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Primitives.Create("UIListLayout", {
		Parent = textBlock,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 2),
	})
	local titleLabel = nil
	if props.Title then
		titleLabel = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = textBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(props.Title),
			TextSize = 13,
			FontFace = Fonts.Get("SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 1,
			ZIndex = 4,
		})
		Theme:Bind(titleLabel, "TextColor3", "Text")
	end
	local contentLabel = Primitives.Create("TextLabel", {
		Name = "Content",
		Parent = textBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(props.Content or props.Text or ""),
		TextSize = 12,
		FontFace = Fonts.Get("Regular"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 4,
	})
	Theme:Bind(contentLabel, "TextColor3", "TextSecondary")

	local handle = {
		Kind = "Callout",
		Instance = root,
		Window = ctx.Window,
		Title = props.Title,
		Content = tostring(props.Content or props.Text or ""),
		Variant = variantKey,
	}

	if props.Dismissable then
		local closeBtn = Primitives.IconButton({
			Parent = row,
			Icon = "lucide:x",
			Size = 22,
			IconSize = 12,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			ZIndex = 4,
			OnClick = function()
				handle:SetVisible(false)
			end,
		})
		handle.CloseButton = closeBtn
	end

	if typeof(props.Action) == "table" then
		local btn = Primitives.Button({
			Parent = inner,
			Title = props.Action.Title or "Action",
			Icon = props.Action.Icon,
			Style = props.Action.Style or "Secondary",
			Height = 30,
			TextSize = 12,
			IconSize = 13,
			Radius = 9,
			LayoutOrder = 2,
			ZIndex = 4,
			OnClick = function()
				if typeof(props.Action.OnClick) == "function" then
					Util.SafeCall("Callout.Action", props.Action.OnClick, handle)
				end
			end,
		})
		handle.ActionButton = btn
	end

	function handle:Set(text)
		self.Content = tostring(text or "")
		contentLabel.Text = self.Content
		return self
	end
	function handle:SetTitle(title)
		self.Title = tostring(title or "")
		if titleLabel then
			titleLabel.Text = self.Title
		end
		return self
	end
	function handle:SetVariant(newVariant)
		local v = calloutVariants[newVariant] or calloutVariants.Info
		self.Variant = newVariant
		Theme:Bind(root, "BackgroundColor3", v.soft, 0.04)
		Theme:Bind(stroke, "Color", v.border, 0.1)
		Theme:Bind(accentBar, "BackgroundColor3", v.color)
		iconHandle:Set(props.Icon or v.icon, v.color)
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Extras.KeyValue(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "KeyValue",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 12)
	Theme:Bind(root, "BackgroundColor3", "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 12),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})
	if props.Icon then
		Icon.Create({
			Parent = root,
			Icon = props.Icon,
			Size = 15,
			Color = props.IconColor or "Accent",
			LayoutOrder = 1,
		})
	end
	local keyLabel = Primitives.Create("TextLabel", {
		Name = "Key",
		Parent = root,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 1, 0) or UDim2.new(0.5, -24, 1, 0),
		Text = tostring(props.Title or props.Key or "Key"),
		TextSize = 13,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 2,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = keyLabel,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Theme:Bind(keyLabel, "TextColor3", "TextSecondary")

	local currentValue = tostring(props.Value or "")
	local valueLabel = Primitives.Create("TextLabel", {
		Name = "Value",
		Parent = root,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = currentValue,
		TextSize = props.Code and 12 or 13,
		FontFace = props.Code and Fonts.Code() or Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 3,
	})
	Theme:Bind(valueLabel, "TextColor3", props.ValueColor or "Text")

	local copyButton = nil
	if props.Copyable then
		copyButton = Primitives.IconButton({
			Parent = root,
			Icon = "lucide:copy",
			Size = 24,
			IconSize = 13,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverColor = "Text",
			LayoutOrder = 4,
			Name = "Copy",
		})
		copyButton.Instance.Activated:Connect(function()
			if currentValue == "" then
				return
			end
			if Filesystem.SetClipboard(currentValue) then
				Haptic.Click()
				copyButton:SetIcon("lucide:check")
				copyButton:SetColor("Success", "Success")
				task.delay(1.2, function()
					if copyButton.Instance and copyButton.Instance.Parent then
						copyButton:SetIcon("lucide:copy")
						copyButton:SetColor("TextMuted", "Text")
					end
				end)
			end
		end)
	end

	local handle = {
		Kind = "KeyValue",
		Instance = root,
		Window = ctx.Window,
		Title = tostring(props.Title or props.Key or "Key"),
		Value = currentValue,
	}
	function handle:SetValue(value)
		currentValue = tostring(value or "")
		self.Value = currentValue
		valueLabel.Text = currentValue
		return self
	end
	function handle:Set(value)
		return self:SetValue(value)
	end
	function handle:SetTitle(title)
		self.Title = tostring(title or "")
		keyLabel.Text = self.Title
		return self
	end
	function handle:SetColor(token)
		Theme:Bind(valueLabel, "TextColor3", token or "Text")
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Extras.RangeSlider(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local minBound = props.Min
	local maxBound = props.Max
	if props.Range then
		if minBound == nil then
			minBound = props.Range[1] or props.Range.Min
		end
		if maxBound == nil then
			maxBound = props.Range[2] or props.Range.Max
		end
	end
	minBound = Util.IsFinite(minBound) and minBound or 0
	maxBound = Util.IsFinite(maxBound) and maxBound or 100
	if maxBound < minBound then
		minBound, maxBound = maxBound, minBound
	end
	local step = Util.IsFinite(props.Step) and props.Step > 0 and props.Step or Util.AutoStep(maxBound - minBound)
	local rawVal = props.Value
	local low = minBound
	local high = maxBound
	if typeof(rawVal) == "table" then
		low = rawVal.Min or rawVal[1] or minBound
		high = rawVal.Max or rawVal[2] or maxBound
	end
	low = Util.RoundToStep(low, minBound, maxBound, step)
	high = Util.RoundToStep(high, minBound, maxBound, step)
	if low > high then
		low, high = high, low
	end
	Base.Init(self, ctx, "RangeSlider", props, { Min = low, Max = high }, "Range")
	self.Min = minBound
	self.Max = maxBound
	self.Step = step
	self.Suffix = props.Suffix or ""
	self.Decimals = props.Decimals
	self.IconColor = props.IconColor or "Accent"
	self.DraggingThumb = nil

	local card = Base.BuildCard(self, {
		RightWidth = 112,
		RightHeight = 28,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Hover = false,
	})
	local readout = Primitives.Create("Frame", {
		Name = "Readout",
		Parent = card.Right,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
	})
	Primitives.Corner(readout, 999)
	Theme:Bind(readout, "BackgroundColor3", "AccentSoft")
	local valueLabel = Primitives.Create("TextLabel", {
		Name = "Value",
		Parent = readout,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 12,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
	Theme:Bind(valueLabel, "TextColor3", "Accent")

	local body = Primitives.Create("Frame", {
		Name = "RangeBody",
		Parent = card.Content,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	})
	local rail = Primitives.Create("Frame", {
		Name = "Rail",
		Parent = body,
		Size = UDim2.new(1, 0, 0, 6),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
	})
	Primitives.Corner(rail, 999)
	Theme:Bind(rail, "BackgroundColor3", "Track")

	local fill = Primitives.Create("Frame", {
		Name = "Fill",
		Parent = rail,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Primitives.Corner(fill, 999)
	Primitives.GradientFill(fill, "Accent", "Accent2", 0)

	local function MakeKnob(name)
		local knob = Primitives.Create("Frame", {
			Name = name,
			Parent = body,
			Size = UDim2.fromOffset(18, 18),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 4,
		})
		Primitives.Corner(knob, 999)
		Theme:Bind(knob, "BackgroundColor3", "Knob")
		Primitives.Stroke(knob, "AccentBorder", 2, 0)
		local s = Primitives.Create("UIScale", { Parent = knob, Scale = 1 })
		return knob, s
	end
	local lowKnob, lowScale = MakeKnob("LowKnob")
	local highKnob, highScale = MakeKnob("HighKnob")
	local hitbox = Primitives.Create("TextButton", {
		Name = "RangeHit",
		Parent = body,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	})
	self.Body = body
	self.Hitbox = hitbox

	local function Ratio(val)
		local span = self.Max - self.Min
		if span <= 0 then
			return 0
		end
		return math.clamp((val - self.Min) / span, 0, 1)
	end

	local function ApplyVisual(animate)
		local rLow = Ratio(self.Value.Min)
		local rHigh = Ratio(self.Value.Max)
		local fillPos = UDim2.new(rLow, 0, 0, 0)
		local fillSize = UDim2.new(math.max(rHigh - rLow, 0), 0, 1, 0)
		local pLow = UDim2.new(rLow, 0, 0.5, 0)
		local pHigh = UDim2.new(rHigh, 0, 0.5, 0)
		if animate then
			Anim.Tween(fill, 0.08, { Position = fillPos, Size = fillSize })
			Anim.Tween(lowKnob, 0.08, { Position = pLow })
			Anim.Tween(highKnob, 0.08, { Position = pHigh })
		else
			fill.Position = fillPos
			fill.Size = fillSize
			lowKnob.Position = pLow
			highKnob.Position = pHigh
		end
		valueLabel.Text = Util.FormatNumber(self.Value.Min, self.Decimals)
			.. self.Suffix
			.. " – "
			.. Util.FormatNumber(self.Value.Max, self.Decimals)
			.. self.Suffix
	end

	local function UpdateFromX(x, animate)
		local sizeX = body.AbsoluteSize.X
		if sizeX <= 0 then
			return
		end
		local ratio = math.clamp((x - body.AbsolutePosition.X) / sizeX, 0, 1)
		local val = Util.RoundToStep(self.Min + ratio * (self.Max - self.Min), self.Min, self.Max, self.Step)
		local nextMin, nextMax = self.Value.Min, self.Value.Max
		if self.DraggingThumb == "low" then
			nextMin = math.min(val, nextMax)
		else
			nextMax = math.max(val, nextMin)
		end
		if nextMin == self.Value.Min and nextMax == self.Value.Max then
			return
		end
		self.Value = { Min = nextMin, Max = nextMax }
		self.value = self.Value
		ApplyVisual(animate)
		Base.Notify(self, false, true)
	end

	local drag = Pointer.Bind({
		Target = hitbox,
		CanStart = function()
			return self.Enabled
		end,
		Start = function(_, cursor)
			local sizeX = body.AbsoluteSize.X
			local ratio = sizeX > 0 and math.clamp((cursor.X - body.AbsolutePosition.X) / sizeX, 0, 1) or 0
			local dLow = math.abs(ratio - Ratio(self.Value.Min))
			local dHigh = math.abs(ratio - Ratio(self.Value.Max))
			self.DraggingThumb = dLow <= dHigh and "low" or "high"
			Anim.Scale(self.DraggingThumb == "low" and lowScale or highScale, 1.18, 0.14)
			UpdateFromX(cursor.X, true)
		end,
		Move = function(cursor)
			if self.DraggingThumb then
				UpdateFromX(cursor.X, true)
			end
		end,
		End = function()
			if not self.DraggingThumb then
				return
			end
			Anim.Scale(lowScale, 1, 0.16)
			Anim.Scale(highScale, 1, 0.16)
			self.DraggingThumb = nil
			Haptic.Click()
			Base.Notify(self, false, false)
		end,
	})
	if self.Window then
		self.Window:_Track({
			Disconnect = function()
				drag.Disconnect()
			end,
		})
	end

	function self:Set(value, silent)
		local nLow, nHigh = self.Value.Min, self.Value.Max
		if typeof(value) == "table" then
			nLow = value.Min or value[1] or nLow
			nHigh = value.Max or value[2] or nHigh
		end
		nLow = Util.RoundToStep(nLow, self.Min, self.Max, self.Step)
		nHigh = Util.RoundToStep(nHigh, self.Min, self.Max, self.Step)
		if nLow > nHigh then
			nLow, nHigh = nHigh, nLow
		end
		self.Value = { Min = nLow, Max = nHigh }
		self.value = self.Value
		ApplyVisual(true)
		if not silent then
			Base.Notify(self, false, false)
		end
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return { Min = self.Value.Min, Max = self.Value.Max }
	end

	function self:Deserialize(value)
		if typeof(value) == "table" then
			return {
				Min = tonumber(value.Min or value[1]) or self.Min,
				Max = tonumber(value.Max or value[2]) or self.Max,
			}
		end
		return { Min = self.Min, Max = self.Max }
	end

	function self:OnEnabledChanged(enabled)
		hitbox.Active = enabled
	end

	function self:Destroy()
		drag.Disconnect()
		Base.Destroy(self)
	end

	ApplyVisual(false)
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

function Extras.Sparkline(ctx, props)
	props = props or {}
	local values = {}
	if typeof(props.Values) == "table" then
		for _, v in props.Values do
			values[#values + 1] = tonumber(v) or 0
		end
	end
	local maxPoints = math.max(2, math.floor(props.MaxPoints or 28))
	local suffix = props.Suffix or ""
	local decimals = props.Decimals
	local height = props.Height or 64

	local root = Primitives.Create("Frame", {
		Name = "Sparkline",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Shade(root, 0, 0.08, 90)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})

	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
	})
	if props.Icon then
		Icon.Create({
			Parent = header,
			Icon = props.Icon,
			Size = 15,
			Color = props.Color or "Accent",
			LayoutOrder = 1,
		})
	end
	local titleLabel = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 1, 0) or UDim2.new(1, -110, 1, 0),
		Text = tostring(props.Title or "Metric"),
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 2,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = titleLabel,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Theme:Bind(titleLabel, "TextColor3", "TextSecondary")

	local readout = Primitives.Create("TextLabel", {
		Name = "Readout",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "—",
		TextSize = 13,
		FontFace = Fonts.Get("Bold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Right,
		LayoutOrder = 3,
	})
	Theme:Bind(readout, "TextColor3", props.Color or "Accent")

	local chart = Primitives.Create("Frame", {
		Name = "Chart",
		Parent = root,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	})
	Primitives.Create("UIListLayout", {
		Parent = chart,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 3),
	})

	local colorToken = props.Color or "Accent"
	local handle = {
		Kind = "Sparkline",
		Instance = root,
		Window = ctx.Window,
		Values = values,
		MaxPoints = maxPoints,
		Suffix = suffix,
		Decimals = decimals,
		Title = tostring(props.Title or "Metric"),
	}

	local function Render()
		for _, child in chart:GetChildren() do
			if child:IsA("GuiObject") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		local count = #values
		if count == 0 then
			readout.Text = "—"
			return
		end
		local minV = values[1]
		local maxV = values[1]
		for i = 2, count do
			if values[i] < minV then
				minV = values[i]
			end
			if values[i] > maxV then
				maxV = values[i]
			end
		end
		if props.Min ~= nil then
			minV = math.min(minV, props.Min)
		end
		if props.Max ~= nil then
			maxV = math.max(maxV, props.Max)
		end
		local span = math.max(maxV - minV, 0.0001)
		local totalGap = 3 * (count - 1)
		for i, v in values do
			local ratio = math.clamp((v - minV) / span, 0.08, 1)
			local bar = Primitives.Create("Frame", {
				Name = "Bar_" .. tostring(i),
				Parent = chart,
				Size = UDim2.new(1 / count, -totalGap / count, ratio, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				LayoutOrder = i,
			})
			Primitives.Corner(bar, 3)
			local isLast = i == count
			if isLast then
				Primitives.GradientFill(bar, colorToken, "Accent2", 90)
			else
				Theme:Bind(bar, "BackgroundColor3", colorToken, 0.45)
			end
		end
		local latest = values[count]
		readout.Text = Util.FormatNumber(latest, decimals) .. suffix
	end

	function handle:Push(value)
		values[#values + 1] = tonumber(value) or 0
		while #values > self.MaxPoints do
			table.remove(values, 1)
		end
		Render()
		return self
	end
	function handle:SetValues(newValues)
		table.clear(values)
		if typeof(newValues) == "table" then
			for _, v in newValues do
				values[#values + 1] = tonumber(v) or 0
			end
		end
		while #values > self.MaxPoints do
			table.remove(values, 1)
		end
		Render()
		return self
	end
	function handle:Set(newValues)
		return self:SetValues(newValues)
	end
	function handle:Clear()
		table.clear(values)
		Render()
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end

	Render()
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

return Extras
end function __FLINT_BUNDLE.z():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.z if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.z=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Base = __FLINT_BUNDLE.r()

local Input = {}
Input.__index = Input

function Input.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Input)
	local initial = tostring(props.Value or props.CurrentValue or "")
	Base.Init(self, ctx, "Input", props, initial, "Input")
	self.IconColor = props.IconColor or "Accent"
	self.Numeric = props.Numeric == true or props.Number == true or props.Min ~= nil or props.Max ~= nil
	self.Min = props.Min
	self.Max = props.Max
	self.MaxLength = props.MaxLength
	self.Pattern = props.Pattern
	self.Validate = props.Validate
	self.Placeholder = props.Placeholder or ""
	self.MultiLine = props.MultiLine == true
	self.ClearOnFocus = props.ClearOnFocus == true
	self.Password = props.Password == true
	self.ShowPassword = false
	self.Focused = false
	self.HasError = false

	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Body = true,
		BodyVisible = false,
	})
	card.Body.Visible = true
	Primitives.Create("UIListLayout", {
		Parent = card.Body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	local fieldHeight = self.MultiLine and 84 or 42
	local field = Primitives.Create("Frame", {
		Name = "Field",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, fieldHeight),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ClipsDescendants = false,
	})
	Primitives.Corner(field, 12)
	Theme:Bind(field, "BackgroundColor3", "Field")
	local stroke = Primitives.Stroke(field, "FieldBorder", 1, 0)
	local fieldScale = Primitives.Create("UIScale", {
		Parent = field,
		Scale = 1,
	})
	local textOffset = 13
	if props.InputIcon then
		local leading = Icon.Create({
			Parent = field,
			Icon = props.InputIcon,
			Size = 16,
			Color = "TextMuted",
			Name = "LeadingIcon",
		})
		leading.Instance.AnchorPoint = Vector2.new(0, 0.5)
		leading.Instance.Position = UDim2.new(0, 13, 0.5, 0)
		leading.Instance.ZIndex = 3
		textOffset = 38
		self.LeadingIcon = leading
	end
	local rightReserve = 13
	if self.Password and not self.MultiLine then
		rightReserve = 38
	end
	local textBox = Primitives.Create("TextBox", {
		Name = "TextBox",
		Parent = field,
		Size = UDim2.new(1, -textOffset - rightReserve, 1, self.MultiLine and -16 or 0),
		Position = UDim2.new(0, textOffset, 0, self.MultiLine and 8 or 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = (self.Password and not self.ShowPassword) and string.rep("•", #initial) or initial,
		PlaceholderText = self.Placeholder,
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 14,
		FontFace = Fonts.Get("Medium"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = self.MultiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
		TextWrapped = self.MultiLine,
		MultiLine = self.MultiLine,
		ClearTextOnFocus = self.ClearOnFocus,
		TextEditable = self.Enabled,
		ClipsDescendants = true,
		ZIndex = 3,
	})
	Theme:Bind(textBox, "TextColor3", "Text")
	Theme:Bind(textBox, "PlaceholderColor3", "Placeholder")
	self.Field = field
	self.Stroke = stroke
	self.FieldScale = fieldScale
	self.TextBox = textBox

	local function DisplayText(raw)
		if self.Password and not self.ShowPassword and not self.Focused then
			return string.rep("•", utf8.len(raw) or #raw)
		end
		return raw
	end

	if self.Password and not self.MultiLine then
		local eyeButton = Primitives.IconButton({
			Parent = field,
			Icon = "lucide:eye-off",
			Size = 26,
			IconSize = 14,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverColor = "Text",
			Name = "TogglePassword",
			ZIndex = 5,
			OnClick = function(btn)
				self.ShowPassword = not self.ShowPassword
				btn:SetIcon(self.ShowPassword and "lucide:eye" or "lucide:eye-off")
				textBox.Text = DisplayText(self.Value)
			end,
		})
		eyeButton.Instance.AnchorPoint = Vector2.new(1, 0.5)
		eyeButton.Instance.Position = UDim2.new(1, -7, 0.5, 0)
		self.PasswordButton = eyeButton
	end

	local errorLabel = Primitives.Create("TextLabel", {
		Name = "Error",
		Parent = card.Body,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		TextSize = 12,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Visible = false,
		LayoutOrder = 2,
	})
	Theme:Bind(errorLabel, "TextColor3", "Danger")
	self.ErrorLabel = errorLabel

	local function ApplyStroke()
		local token = "FieldBorder"
		local thickness = 1
		local extra = 0
		if self.HasError then
			token = "Danger"
			thickness = 1.6
		elseif self.Focused then
			token = "FieldFocus"
			thickness = 1.6
		end
		if not self.Enabled then
			extra = 0.25
		end
		local resolved = Theme:Get(token)
		Anim.Tween(stroke, 0.16, {
			Color = resolved.Color,
			Transparency = math.clamp(resolved.Transparency + extra, 0, 1),
			Thickness = thickness,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end

	function self:_ShowError(message)
		if message == nil or message == "" then
			self.HasError = false
			errorLabel.Visible = false
			errorLabel.Text = ""
			ApplyStroke()
			return
		end
		self.HasError = true
		errorLabel.Text = tostring(message)
		errorLabel.Visible = true
		ApplyStroke()
	end

	function self:_Validate(text)
		text = tostring(text or "")
		if self.Numeric then
			local number = tonumber(Util.Trim(text))
			if not number or not Util.IsFinite(number) then
				return nil, "Enter a valid number."
			end
			if Util.IsFinite(self.Min) and number < self.Min then
				return nil, "Minimum value is " .. tostring(self.Min) .. "."
			end
			if Util.IsFinite(self.Max) and number > self.Max then
				return nil, "Maximum value is " .. tostring(self.Max) .. "."
			end
			text = Util.TrimNumber(number, 6)
		end
		if Util.IsFinite(self.MaxLength) and self.MaxLength > 0 then
			local length = utf8.len(text)
			if not length or length > self.MaxLength then
				return nil, "Maximum length is " .. tostring(self.MaxLength) .. " characters."
			end
		end
		if typeof(self.Pattern) == "string" and self.Pattern ~= "" then
			local ok, matched = pcall(string.match, text, self.Pattern)
			if not ok or not matched then
				return nil, "Invalid format."
			end
		end
		if typeof(self.Validate) == "function" then
			local ok, accepted, reason = pcall(self.Validate, text)
			if not ok then
				return nil, "Validation failed."
			end
			if accepted ~= true then
				return nil, typeof(reason) == "string" and reason ~= "" and reason or "Invalid value."
			end
		end
		return text, nil
	end

	function self:_FlashError()
		Haptic.Error()
		fieldScale.Scale = 0.975
		Anim.Tween(fieldScale, 0.3, {
			Scale = 1,
		}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end

	function self:_Commit(text, enterPressed)
		local valid, reason = self:_Validate(text)
		if not valid then
			self:_ShowError(reason)
			textBox.Text = DisplayText(self.Value)
			self:_FlashError()
			return false, reason
		end
		self:_ShowError(nil)
		local changed = valid ~= self.Value
		self.Value = valid
		self.value = valid
		textBox.Text = DisplayText(valid)
		if changed then
			Haptic.Click()
			Base.Notify(self, false, enterPressed == true)
		end
		return true, nil
	end

	function self:Set(value, silent)
		local valid, reason = self:_Validate(value)
		if not valid then
			if not silent then
				self:_ShowError(reason)
				self:_FlashError()
			end
			return false, reason
		end
		self:_ShowError(nil)
		local changed = valid ~= self.Value
		self.Value = valid
		self.value = valid
		textBox.Text = DisplayText(valid)
		if changed or not silent then
			Base.Notify(self, silent, false)
		end
		return true, nil
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return tostring(value or "")
	end

	function self:OnEnabledChanged(enabled)
		textBox.TextEditable = enabled
		textBox.Active = enabled
		ApplyStroke()
	end

	function self:Destroy()
		Base.Destroy(self)
	end

	textBox.Focused:Connect(function()
		if not self.Enabled then
			return
		end
		self.Focused = true
		if self.Password and not self.ShowPassword then
			textBox.Text = self.Value
		end
		ApplyStroke()
		if self.HasError then
			self:_ShowError(nil)
		end
	end)
	textBox.FocusLost:Connect(function(enterPressed)
		self.Focused = false
		if not self.Enabled then
			ApplyStroke()
			return
		end
		self:_Commit(textBox.Text, enterPressed == true)
		ApplyStroke()
	end)
	self:_ShowError(nil)
	ApplyStroke()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Input
end function __FLINT_BUNDLE.A():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.A if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.A=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Primitives = __FLINT_BUNDLE.m()
local Services = __FLINT_BUNDLE.c()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Base = __FLINT_BUNDLE.r()

local Keybind = {}
Keybind.__index = Keybind

function Keybind.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Keybind)
	local initial = Util.NormalizeKey(props.Value or props.KeyCode or props.Default or Enum.KeyCode.Unknown)
	Base.Init(self, ctx, "Keybind", props, initial, "Keybind")
	self.IconColor = props.IconColor or "Accent"
	self.Recording = false
	self.Hold = props.Hold == true
	self.HoldThreshold = Util.IsFinite(props.HoldThreshold) and props.HoldThreshold or 0.2
	self.IgnoreKeyCodes = props.IgnoreKeyCodes or {}
	self.AllowConflicts = props.AllowConflicts == true
	self.OnKeyCode = props.OnKeyCode or props.OnPress or props.Callback
	self.Callback = props.OnChanged

	local card = Base.BuildCard(self, {
		RightWidth = 126,
		RightHeight = 34,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
	})
	local control = Primitives.Create("TextButton", {
		Name = "KeybindButton",
		Parent = card.Right,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = self.Enabled,
		ZIndex = 4,
	})
	Primitives.Corner(control, 10)
	Theme:Bind(control, "BackgroundColor3", "Field")
	local stroke = Primitives.Stroke(control, "FieldBorder", 1, 0)
	local scale = Primitives.Create("UIScale", {
		Parent = control,
		Scale = 1,
	})
	local label = Primitives.Create("TextLabel", {
		Name = "KeyLabel",
		Parent = control,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Text = Util.KeyName(initial),
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
	})
	Theme:Bind(label, "TextColor3", "Text")
	self.Control = control
	self.Stroke = stroke
	self.Scale = scale
	self.Label = label

	local function ApplyIdle()
		local border = Theme:Get("FieldBorder")
		local text = Theme:Get("Text")
		Anim.Tween(stroke, 0.16, {
			Color = border.Color,
			Transparency = border.Transparency,
			Thickness = 1,
		})
		Anim.Tween(label, 0.16, {
			TextColor3 = text.Color,
			TextTransparency = text.Transparency,
		})
	end

	function self:_Flash(ok)
		local token = ok and "AccentBorder" or "Danger"
		local resolved = Theme:Get(token)
		Anim.Tween(stroke, 0.14, {
			Color = resolved.Color,
			Transparency = resolved.Transparency,
			Thickness = 1.8,
		})
		task.delay(0.32, function()
			if not self.Recording and self.Control and self.Control.Parent then
				ApplyIdle()
			end
		end)
	end

	function self:_StopRecording(restoreLabel)
		if not self.Recording then
			return
		end
		self.Recording = false
		local window = self.Window
		if window and window._RecordingKeybind == self then
			local current = self
			task.defer(function()
				if window._RecordingKeybind == current then
					window._RecordingKeybind = nil
				end
			end)
		end
		if restoreLabel ~= false then
			label.Text = Util.KeyName(self.Value)
		end
		if self.Enabled then
			ApplyIdle()
		end
	end

	function self:_StartRecording()
		local window = self.Window
		local current = window and window._RecordingKeybind
		if current and current ~= self and current._StopRecording then
			current:_StopRecording()
		end
		self.Recording = true
		if window then
			window._RecordingKeybind = self
		end
		label.Text = "Press a key..."
		local accent = Theme:Get("Accent")
		Anim.Tween(stroke, 0.16, {
			Color = accent.Color,
			Transparency = accent.Transparency,
			Thickness = 1.6,
		})
		Anim.Tween(label, 0.16, {
			TextColor3 = accent.Color,
			TextTransparency = accent.Transparency,
		})
		Haptic.Click()
	end

	function self:_Matches(input)
		local value = self.Value
		if typeof(value) ~= "EnumItem" or value == Enum.KeyCode.Unknown then
			return false
		end
		if value.EnumType == Enum.KeyCode then
			return input.KeyCode == value
		end
		if value.EnumType == Enum.UserInputType then
			return input.UserInputType == value
		end
		return false
	end

	function self:_Bind(key, silent)
		self.Value = key
		self.value = key
		label.Text = Util.KeyName(key)
		self:_StopRecording(false)
		Base.Notify(self, silent, key)
		Haptic.Click()
		self:_Flash(true)
		return self
	end

	function self:_Capture(input)
		if input.KeyCode == Enum.KeyCode.Escape then
			self:_StopRecording()
			return
		end
		if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
			self:_Bind(Enum.KeyCode.Unknown)
			return
		end
		local key = nil
		if
			input.UserInputType == Enum.UserInputType.MouseButton2
			or input.UserInputType == Enum.UserInputType.MouseButton3
		then
			key = input.UserInputType
		elseif input.KeyCode ~= Enum.KeyCode.Unknown then
			key = input.KeyCode
		end
		if not key then
			return
		end
		for _, ignored in self.IgnoreKeyCodes do
			if ignored == key then
				return
			end
		end
		local conflict = self.Window and self.Window:_FindKeybind(key, self)
		if conflict and not self.AllowConflicts then
			self:_StopRecording()
			self:_Flash(false)
			Haptic.Error()
			if self.Window then
				self.Window:Notify({
					Title = "Key already in use",
					Content = tostring(key.Name) .. " is bound to " .. tostring(conflict.Title) .. ".",
					Icon = "lucide:triangle-alert",
					Variant = "Warning",
					Duration = 3,
				})
			end
			return
		end
		self:_Bind(key)
	end

	function self:_CallPress(value)
		if typeof(self.OnKeyCode) == "function" then
			Util.SafeCall("Keybind.OnKeyCode", self.OnKeyCode, value)
		end
	end

	function self:_HandleHoldStart(input)
		if self._HoldToken then
			return
		end
		local token = {}
		self._HoldToken = token
		local keyCode = input.KeyCode
		local inputType = input.UserInputType
		task.delay(self.HoldThreshold, function()
			if self._Destroyed or self._HoldToken ~= token then
				return
			end
			self._Holding = true
			Haptic.Click()
			self:_CallPress(true)
		end)
		self._HoldKeyCode = keyCode
		self._HoldInputType = inputType
	end

	function self:_HandleHoldEnd(input)
		if not self._HoldToken then
			return
		end
		local matches = (self._HoldInputType == Enum.UserInputType.Keyboard and input.KeyCode == self._HoldKeyCode)
			or (self._HoldInputType ~= Enum.UserInputType.Keyboard and input.UserInputType == self._HoldInputType)
		if not matches then
			return
		end
		self._HoldToken = nil
		if self._Holding then
			self._Holding = false
			self:_CallPress(false)
		end
	end

	local userInput = Services.UserInputService
	local inputConnection = userInput.InputBegan:Connect(function(input, processed)
		if self.Recording then
			self:_Capture(input)
			return
		end
		if processed or not self.Enabled then
			return
		end
		local window = self.Window
		if window and window._RecordingKeybind then
			return
		end
		local focused = userInput:GetFocusedTextBox()
		if focused then
			return
		end
		if not self:_Matches(input) then
			return
		end
		if self.Hold then
			self:_HandleHoldStart(input)
		else
			Haptic.Click()
			self:_CallPress(self.Value)
		end
	end)
	local endConnection = userInput.InputEnded:Connect(function(input)
		if self.Hold then
			self:_HandleHoldEnd(input)
		end
	end)
	if self.Window then
		self.Window:_Track(inputConnection)
		self.Window:_Track(endConnection)
	end

	control.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		if self.Recording then
			self:_StopRecording()
		else
			self:_StartRecording()
		end
	end)
	control.MouseEnter:Connect(function()
		if self.Enabled and not self.Recording then
			Anim.Scale(scale, 1.03, 0.16)
		end
	end)
	control.MouseLeave:Connect(function()
		Anim.Scale(scale, 1, 0.16)
	end)

	function self:Set(key, silent)
		local normalized = Util.NormalizeKey(key)
		return self:_Bind(normalized, silent)
	end

	function self:Get()
		return self.Value
	end

	function self:IsRecording()
		return self.Recording
	end

	function self:Serialize()
		return self.Value.Name
	end

	function self:Deserialize(value)
		return Util.NormalizeKey(value)
	end

	function self:OnEnabledChanged(enabled)
		control.Active = enabled
		if not enabled then
			self:_StopRecording()
		end
	end

	function self:Destroy()
		self._HoldToken = nil
		self:_StopRecording(false)
		if inputConnection then
			inputConnection:Disconnect()
		end
		if endConnection then
			endConnection:Disconnect()
		end
		Base.Destroy(self)
	end

	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Keybind
end function __FLINT_BUNDLE.B():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.B if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.B=v end return v.c end end do local function __modImpl()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Containers = __FLINT_BUNDLE.w()

local Managers = {}

function Managers.SearchBar(ctx, props)
	props = props or {}
	local window = ctx.Window
	local host = ctx.Host or ctx.Tab
	local filterSiblings = props.Filter ~= false

	local root = Primitives.Create("Frame", {
		Name = "SearchBar",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 12)
	Theme:Bind(root, "BackgroundColor3", "Field")
	local stroke = Primitives.Stroke(root, "FieldBorder", 1, 0)

	local searchIcon = Icon.Create({
		Parent = root,
		Icon = props.Icon or "lucide:search",
		Size = 15,
		Color = "TextMuted",
		Name = "Icon",
	})
	searchIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Instance.Position = UDim2.new(0, 12, 0.5, 0)

	local textBox = Primitives.Create("TextBox", {
		Name = "SearchBox",
		Parent = root,
		Size = UDim2.new(1, -68, 1, 0),
		Position = UDim2.new(0, 34, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = props.Placeholder or "Filter elements...",
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 13,
		FontFace = Fonts.Get("Medium"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
	})
	Theme:Bind(textBox, "TextColor3", "Text")
	Theme:Bind(textBox, "PlaceholderColor3", "Placeholder")

	local clearBtn = Primitives.IconButton({
		Parent = root,
		Icon = "lucide:x",
		Size = 22,
		IconSize = 12,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextMuted",
		HoverFill = "CardHover",
		HoverColor = "Text",
		Name = "Clear",
	})
	clearBtn.Instance.AnchorPoint = Vector2.new(1, 0.5)
	clearBtn.Instance.Position = UDim2.new(1, -8, 0.5, 0)
	clearBtn.Instance.Visible = false

	local handle = {
		Kind = "SearchBar",
		Instance = root,
		TextBox = textBox,
		Window = window,
		Value = "",
		_UserVisible = true,
		_SectionHidden = false,
	}

	local function ApplyFilter(query)
		handle.Value = query
		clearBtn.Instance.Visible = query ~= ""
		local q = string.lower(Util.Trim(query))
		if filterSiblings and host and host.Elements then
			for _, element in host.Elements do
				if element ~= handle and element.Kind ~= "Section" and element.SetVisible then
					if q == "" then
						element:SetVisible(true)
					else
						local hay = string.lower(
							tostring(element.Title or "")
								.. " "
								.. tostring(element.Description or "")
								.. " "
								.. tostring(element.Kind or "")
						)
						element:SetVisible(string.find(hay, q, 1, true) ~= nil)
					end
				end
			end
		end
		local cb = props.OnChange or props.OnSearch or props.Callback
		if typeof(cb) == "function" then
			Util.SafeCall("SearchBar.OnChange", cb, query)
		end
	end

	textBox:GetPropertyChangedSignal("Text"):Connect(function()
		ApplyFilter(textBox.Text)
	end)
	textBox.Focused:Connect(function()
		Theme:Bind(stroke, "Color", "FieldFocus")
	end)
	textBox.FocusLost:Connect(function()
		Theme:Bind(stroke, "Color", "FieldBorder")
	end)
	clearBtn.Instance.Activated:Connect(function()
		Haptic.Click()
		textBox.Text = ""
		ApplyFilter("")
	end)

	function handle:Set(text)
		textBox.Text = tostring(text or "")
		return self
	end
	function handle:Get()
		return self.Value
	end
	function handle:Clear()
		return self:Set("")
	end
	function handle:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end
	function handle:SetVisible(v)
		self._UserVisible = v ~= false
		self:ApplyVisible()
		return self
	end
	function handle:SetSectionHidden(h)
		self._SectionHidden = h == true
		self:ApplyVisible()
		return self
	end
	function handle:SetEnabled(e)
		textBox.TextEditable = e ~= false
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Managers.ThemeManager(ctx, props)
	props = props or {}
	local group = Containers.Groupbox(ctx, {
		Title = props.Title or "Theme Manager",
		Icon = props.Icon or "lucide:palette",
		Badge = props.Badge,
		Collapsible = props.Collapsible,
		Collapsed = props.Collapsed,
	})
	group.Kind = "ThemeManager"

	local themeDropdown = group:CreateDropdown({
		Title = "Theme",
		Icon = "lucide:layers",
		Options = Theme:GetThemes(),
		Selected = Theme.Current,
		ForgetState = true,
		OnChange = function(value)
			if value and value ~= "" then
				Theme:SetTheme(value)
			end
		end,
	})

	local accentDropdown = group:CreateDropdown({
		Title = "Accent",
		Icon = "lucide:sparkles",
		Options = Theme:GetAccents(),
		Selected = Theme.AccentName or "Blue",
		ForgetState = true,
		OnChange = function(value)
			if value and value ~= "" then
				Theme:SetAccent(value)
			end
		end,
	})

	local hexInput = group:CreateInput({
		Title = "Custom Accent Hex",
		Placeholder = "#0A84FF",
		Value = "",
		Icon = "lucide:hash",
		ForgetState = true,
		OnChange = function(value)
			local trimmed = Util.Trim(value)
			if trimmed ~= "" then
				Theme:SetAccent(trimmed)
			end
		end,
	})

	group:CreateButton({
		Title = "Toggle Light / Dark",
		Icon = "lucide:sun-moon",
		Variant = "Secondary",
		OnClick = function()
			Theme:ToggleTheme()
		end,
	})

	local conn = Theme.OnChange:Connect(function(newTheme)
		if themeDropdown and themeDropdown.Set then
			themeDropdown:Set(newTheme, true)
		end
		if accentDropdown and accentDropdown.Set and Theme.AccentName then
			accentDropdown:Set(Theme.AccentName, true)
		end
	end)
	if ctx.Window then
		ctx.Window:_Track(conn)
	end

	local origDestroy = group.Destroy
	function group:Destroy()
		if conn then
			conn:Disconnect()
			conn = nil
		end
		origDestroy(self)
	end

	group.ThemeDropdown = themeDropdown
	group.AccentDropdown = accentDropdown
	group.HexInput = hexInput
	return group
end

function Managers.ConfigManager(ctx, props)
	props = props or {}
	local window = ctx.Window
	local group = Containers.Groupbox(ctx, {
		Title = props.Title or "Config Manager",
		Icon = props.Icon or "lucide:save",
		Badge = props.Badge,
		Collapsible = props.Collapsible,
		Collapsed = props.Collapsed,
	})
	group.Kind = "ConfigManager"

	local selectedProfile = ""
	local nameInput = group:CreateInput({
		Title = "Profile Name",
		Placeholder = "default",
		Value = "",
		Icon = "lucide:file-text",
		ForgetState = true,
	})

	local profilesDropdown = group:CreateDropdown({
		Title = "Saved Profiles",
		Icon = "lucide:folder",
		Options = window and window:ListConfigs() or {},
		Placeholder = "Select a profile",
		AllowNone = true,
		ForgetState = true,
		OnChange = function(value)
			selectedProfile = value or ""
		end,
	})

	local function RefreshProfiles()
		if window and profilesDropdown then
			profilesDropdown:Refresh(window:ListConfigs())
		end
	end

	local function ActiveName()
		local typed = Util.Trim(nameInput.Value or "")
		if typed ~= "" then
			return typed
		end
		if selectedProfile ~= "" then
			return selectedProfile
		end
		return nil
	end

	group:CreateButtonGroup({
		Actions = {
			{
				Title = "Save",
				Icon = "lucide:save",
				Style = "Primary",
				OnClick = function()
					if not window then
						return
					end
					local name = ActiveName()
					local ok, err = window:Save(name)
					RefreshProfiles()
					window:Notify({
						Title = ok and "Config Saved" or "Save Failed",
						Content = ok and ("Saved " .. (name or "default config") .. ".") or tostring(err),
						Variant = ok and "Success" or "Danger",
						Duration = 3,
					})
				end,
			},
			{
				Title = "Load",
				Icon = "lucide:download",
				Style = "Secondary",
				OnClick = function()
					if not window then
						return
					end
					local name = ActiveName()
					local ok, err = window:Load(name)
					window:Notify({
						Title = ok and "Config Loaded" or "Load Failed",
						Content = ok and ("Loaded " .. (name or "default config") .. ".") or tostring(err),
						Variant = ok and "Success" or "Warning",
						Duration = 3,
					})
				end,
			},
		},
	})

	group:CreateButtonGroup({
		Actions = {
			{
				Title = "Refresh",
				Icon = "lucide:refresh",
				Style = "Secondary",
				OnClick = function()
					RefreshProfiles()
				end,
			},
			{
				Title = "Delete",
				Icon = "lucide:trash",
				Style = "Danger",
				OnClick = function()
					if not window then
						return
					end
					local name = ActiveName()
					if not name then
						return
					end
					window:DeleteConfig(name)
					selectedProfile = ""
					RefreshProfiles()
					window:Notify({
						Title = "Config Deleted",
						Content = "Removed profile " .. name .. ".",
						Variant = "Info",
						Duration = 3,
					})
				end,
			},
			{
				Title = "Reset",
				Icon = "lucide:rotate-ccw",
				Style = "Ghost",
				OnClick = function()
					if window then
						window:Reset()
						window:Notify({
							Title = "Defaults Restored",
							Content = "All controls reset to default values.",
							Variant = "Info",
							Duration = 3,
						})
					end
				end,
			},
		},
	})

	if window and window.Config then
		group:CreateToggle({
			Title = "Auto Save",
			Icon = "lucide:zap",
			Value = window.Config.AutoSave == true,
			ForgetState = true,
			OnSwitch = function(enabled)
				window.Config.AutoSave = enabled
			end,
		})
	end

	group.NameInput = nameInput
	group.ProfilesDropdown = profilesDropdown
	group.Refresh = RefreshProfiles
	return group
end

return Managers
end function __FLINT_BUNDLE.C():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.C if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.C=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Signal = __FLINT_BUNDLE.f()
local Theme = __FLINT_BUNDLE.j()

local Section = {}
Section.__index = Section

function Section.new(ctx, props)
	props = props or {}
	local window = ctx.Window
	local tab = ctx.Tab
	local self = setmetatable({
		Kind = "Section",
		Title = props.Title or props.Name or "Section",
		Icon = props.Icon,
		Collapsible = props.Collapsible == true or props.Collapsed == true,
		Collapsed = props.Collapsed == true,
		DefaultValue = props.Collapsed == true,
		Window = window,
		Tab = tab,
		Host = ctx.Host or tab,
		OnChanged = Signal.new("SectionChanged"),
		_UserVisible = true,
		_SectionHidden = false,
	}, Section)
	self.Value = self.Collapsed
	self.value = self.Collapsed
	local initialCollapsed = self.Collapsed
	self.Flag = window:_ResolveFlag(props, self.Title, props.Flag, props.Save)

	local root = Primitives.Create("Frame", {
		Name = "Section_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	self.Instance = root

	local header = Primitives.Create(self.Collapsible and "TextButton" or "Frame", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = self.Collapsible,
	})
	self.Header = header
	Primitives.Create("UIPadding", {
		Parent = header,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	if self.Icon then
		local icon = Icon.Create({
			Parent = header,
			Icon = self.Icon,
			Size = 14,
			Color = "TextMuted",
			LayoutOrder = 1,
			Name = "SectionIcon",
		})
		self.IconHandle = icon
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = string.upper(self.Title),
		TextSize = 11,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
	})
	Theme:Bind(label, "TextColor3", "TextMuted")
	self.Label = label
	if self.Collapsible then
		if Capabilities.UIFlexItem then
			local spacer = Primitives.Create("Frame", {
				Name = "Spacer",
				Parent = header,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 1, 0),
				LayoutOrder = 3,
			})
			Primitives.Create("UIFlexItem", {
				Parent = spacer,
				FlexMode = Enum.UIFlexMode.Fill,
			})
		end
		local chevron = Icon.Create({
			Parent = header,
			Icon = "lucide:chevron-down",
			Size = 14,
			Color = "TextMuted",
			LayoutOrder = 4,
			Name = "Chevron",
		})
		chevron.Instance.Rotation = initialCollapsed and 0 or 180
		self.Chevron = chevron
		header.Activated:Connect(function()
			self:Toggle()
		end)
	end
	self:SetCollapsed(initialCollapsed, true, true)
	if self.Collapsible and self.Flag then
		window:_RegisterControl(self, self.Flag)
	end
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return self
end

function Section:SetCollapsed(collapsed, silent, skipRefresh)
	collapsed = collapsed == true
	if self.Collapsed == collapsed and skipRefresh ~= true then
		return self
	end
	self.Collapsed = collapsed
	self.Value = collapsed
	self.value = collapsed
	if self.Chevron then
		Anim.Tween(self.Chevron.Instance, 0.24, {
			Rotation = collapsed and 0 or 180,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
	if not skipRefresh then
		local host = self.Host or self.Tab
		if host and host._RefreshVisibility then
			host:_RefreshVisibility()
		end
	end
	if not silent then
		Haptic.Click()
		self.OnChanged:Fire(collapsed)
		self.Window:_Persist(self)
	end
	return self
end

function Section:Open()
	return self:SetCollapsed(false)
end

function Section:Close()
	return self:SetCollapsed(true)
end

function Section:Toggle()
	return self:SetCollapsed(not self.Collapsed)
end

function Section:IsCollapsed()
	return self.Collapsed
end

function Section:Set(value, silent)
	return self:SetCollapsed(value == true, silent)
end

function Section:Reset()
	return self:SetCollapsed(self.DefaultValue == true, true)
end

function Section:Serialize()
	return self.Collapsed
end

function Section:Deserialize(value)
	return value == true
end

function Section:SetEnabled(enabled)
	self.Collapsible = enabled == true
	return self
end

function Section:SetVisible(visible)
	self._UserVisible = visible ~= false
	self.Instance.Visible = self._UserVisible
	return self
end

function Section:SetSectionHidden(hidden)
	self._SectionHidden = hidden == true
	self.Instance.Visible = self._UserVisible and not self._SectionHidden
	return self
end

function Section:SetTitle(title)
	self.Title = tostring(title)
	self.Label.Text = string.upper(self.Title)
	return self
end

function Section:SetDescription() end
function Section:SetIcon(icon)
	self.Icon = icon
	if self.IconHandle then
		self.IconHandle:Set(icon)
	elseif icon ~= nil and icon ~= "" then
		self.IconHandle = Icon.Create({
			Parent = self.Header,
			Icon = icon,
			Size = 14,
			Color = "TextMuted",
			LayoutOrder = 1,
			Name = "SectionIcon",
		})
	end
	return self
end

function Section:Destroy()
	self._Destroyed = true
	self.OnChanged:DisconnectAll()
	if self.Window and self.Flag and self.Window._Registry[self.Flag] == self then
		self.Window._Registry[self.Flag] = nil
	end
	if self.Instance then
		Theme:Cleanup(self.Instance)
		if self.Instance.Parent then
			self.Instance:Destroy()
		end
	end
end

return Section
end function __FLINT_BUNDLE.D():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.D if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.D=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Haptic = __FLINT_BUNDLE.d()
local Pointer = __FLINT_BUNDLE.q()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Base = __FLINT_BUNDLE.r()

local Slider = {}
Slider.__index = Slider

local function ResolveRange(props)
	local minValue = props.Min
	local maxValue = props.Max
	if props.Range then
		if minValue == nil then
			minValue = props.Range[1] or props.Range.Min
		end
		if maxValue == nil then
			maxValue = props.Range[2] or props.Range.Max
		end
	end
	minValue = Util.IsFinite(minValue) and minValue or 0
	maxValue = Util.IsFinite(maxValue) and maxValue or 100
	if maxValue < minValue then
		minValue, maxValue = maxValue, minValue
	end
	return minValue, maxValue
end

function Slider.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Slider)
	local minValue, maxValue = ResolveRange(props)
	local span = maxValue - minValue
	local step = Util.IsFinite(props.Step) and props.Step > 0 and props.Step or Util.AutoStep(span)
	local initial = Util.RoundToStep(Util.IsFinite(props.Value) and props.Value or minValue, minValue, maxValue, step)
	Base.Init(self, ctx, "Slider", props, initial, "Slider")
	self.Min = minValue
	self.Max = maxValue
	self.Step = step
	self.Suffix = props.Suffix or ""
	self.Decimals = props.Decimals
	self.Format = props.Format
	self.IconColor = props.IconColor or "Accent"
	self.Dragging = false

	local card = Base.BuildCard(self, {
		RightWidth = 86,
		RightHeight = 28,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Hover = false,
	})
	local readout = Primitives.Create("Frame", {
		Name = "Readout",
		Parent = card.Right,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	Primitives.Corner(readout, 999)
	Theme:Bind(readout, "BackgroundColor3", "AccentSoft")
	local valueLabel = Primitives.Create("TextLabel", {
		Name = "Value",
		Parent = readout,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 13,
		FontFace = __FLINT_BUNDLE.b()
.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
	Theme:Bind(valueLabel, "TextColor3", "Accent")
	self.ValueLabel = valueLabel

	local body = Primitives.Create("Frame", {
		Name = "SliderBody",
		Parent = card.Content,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	})
	self.Body = body
	local rail = Primitives.Create("Frame", {
		Name = "Rail",
		Parent = body,
		Size = UDim2.new(1, 0, 0, 6),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
	})
	Primitives.Corner(rail, 999)
	Theme:Bind(rail, "BackgroundColor3", "Track")
	local fill = Primitives.Create("Frame", {
		Name = "Fill",
		Parent = rail,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 2,
	})
	Primitives.Corner(fill, 999)
	Primitives.GradientFill(fill, "Accent", "Accent2", 0)
	local knob = Primitives.Create("Frame", {
		Name = "Knob",
		Parent = body,
		Size = UDim2.fromOffset(20, 20),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	Primitives.Corner(knob, 999)
	Theme:Bind(knob, "BackgroundColor3", "Knob")
	local knobStroke = Primitives.Stroke(knob, "AccentBorder", 2, 0)
	Primitives.Shadow(knob, "Accent", 14, 0, 0, 0, 0.35)
	local knobScale = Primitives.Create("UIScale", {
		Parent = knob,
		Scale = 1,
	})
	self.Rail = rail
	self.Fill = fill
	self.Knob = knob
	self.KnobStroke = knobStroke
	self.KnobScale = knobScale
	local hitbox = Primitives.Create("TextButton", {
		Name = "SliderHit",
		Parent = body,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	})
	self.Hitbox = hitbox

	local function Ratio()
		local spanValue = self.Max - self.Min
		if spanValue <= 0 then
			return 0
		end
		return math.clamp((self.Value - self.Min) / spanValue, 0, 1)
	end

	function self:_ReadoutText()
		if typeof(self.Format) == "function" then
			local ok, formatted = pcall(self.Format, self.Value, self.Min, self.Max)
			if ok and typeof(formatted) == "string" then
				return formatted
			end
		end
		return Util.FormatNumber(self.Value, self.Decimals) .. self.Suffix
	end

	function self:_ApplyVisual(animate, fast)
		local ratio = Ratio()
		local targetSize = UDim2.new(ratio, 0, 1, 0)
		local targetPosition = UDim2.new(ratio, 0, 0.5, 0)
		if animate then
			local duration = fast and 0.05 or 0.16
			Anim.Tween(fill, duration, {
				Size = targetSize,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			Anim.Tween(knob, duration, {
				Position = targetPosition,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			fill.Size = targetSize
			knob.Position = targetPosition
		end
		valueLabel.Text = self:_ReadoutText()
	end

	function self:_ValueFromX(x, animate, fast)
		local trackPosition = body.AbsolutePosition
		local trackSize = body.AbsoluteSize
		if trackSize.X <= 0 then
			return false
		end
		local ratio = math.clamp((x - trackPosition.X) / trackSize.X, 0, 1)
		local raw = self.Min + ratio * (self.Max - self.Min)
		local nextValue = Util.RoundToStep(raw, self.Min, self.Max, self.Step)
		if nextValue == self.Value then
			self:_ApplyVisual(animate, fast)
			return false
		end
		self.Value = nextValue
		self.value = nextValue
		self:_ApplyVisual(animate, fast)
		Base.Notify(self, false, self.Dragging)
		return true
	end

	local drag
	drag = Pointer.Bind({
		Target = hitbox,
		CanStart = function()
			return self.Enabled
		end,
		Start = function(_, cursor)
			if not self.Enabled then
				return
			end
			self.Dragging = true
			Anim.Scale(knobScale, 1.18, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			Anim.Tween(knobStroke, 0.16, {
				Thickness = 2.5,
			})
			self:_ValueFromX(cursor.X, true, true)
		end,
		Move = function(cursor)
			if not self.Enabled or not self.Dragging then
				return
			end
			self:_ValueFromX(cursor.X, true, true)
		end,
		End = function()
			if not self.Dragging then
				return
			end
			self.Dragging = false
			Haptic.Click()
			Anim.Scale(knobScale, 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			Anim.Tween(knobStroke, 0.16, {
				Thickness = 2,
			})
			self:_ApplyVisual(true, false)
			Base.Notify(self, false, false)
		end,
		Cancel = function()
			if self.Dragging then
				self.Dragging = false
				Anim.Scale(knobScale, 1, 0.2)
			end
		end,
	})
	self._Drag = drag
	if self.Window then
		self.Window:_Track({
			Disconnect = function()
				drag.Disconnect()
			end,
		})
	end
	hitbox.MouseEnter:Connect(function()
		if self.Enabled and not self.Dragging then
			Anim.Scale(knobScale, 1.1, 0.16)
		end
	end)
	hitbox.MouseLeave:Connect(function()
		if not self.Dragging then
			Anim.Scale(knobScale, 1, 0.16)
		end
	end)

	function self:Set(value, silent, dragging)
		local nextValue = Util.RoundToStep(tonumber(value) or self.Min, self.Min, self.Max, self.Step)
		local changed = nextValue ~= self.Value
		self.Value = nextValue
		self.value = nextValue
		self:_ApplyVisual(true, false)
		if changed or not silent then
			Base.Notify(self, silent, dragging == true)
		end
		return self
	end

	function self:SetMin(value)
		value = tonumber(value)
		if not Util.IsFinite(value) then
			return self
		end
		self.Min = math.min(value, self.Max - self.Step)
		self.Value = Util.RoundToStep(self.Value, self.Min, self.Max, self.Step)
		self.value = self.Value
		self:_ApplyVisual(false, false)
		return self
	end

	function self:SetMax(value)
		value = tonumber(value)
		if not Util.IsFinite(value) then
			return self
		end
		self.Max = math.max(value, self.Min + self.Step)
		self.Value = Util.RoundToStep(self.Value, self.Min, self.Max, self.Step)
		self.value = self.Value
		self:_ApplyVisual(false, false)
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return Util.RoundToStep(tonumber(value) or self.DefaultValue, self.Min, self.Max, self.Step)
	end

	function self:OnEnabledChanged(enabled)
		hitbox.Active = enabled
		hitbox.Visible = enabled
		self:_ApplyVisual(false, false)
	end

	function self:Destroy()
		if self._Drag then
			self._Drag.Disconnect()
		end
		Base.Destroy(self)
	end

	self:_ApplyVisual(false, false)
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Slider
end function __FLINT_BUNDLE.E():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.E if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.E=v end return v.c end end do local function __modImpl()local Anim = __FLINT_BUNDLE.k()
local Haptic = __FLINT_BUNDLE.d()
local Primitives = __FLINT_BUNDLE.m()
local Theme = __FLINT_BUNDLE.j()
local Base = __FLINT_BUNDLE.r()

local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Toggle)
	Base.Init(self, ctx, "Toggle", props, props.Value == true, "Toggle")
	self.IconColor = props.IconColor or "Accent"
	local card = Base.BuildCard(self, {
		Clickable = true,
		RightWidth = 52,
		RightHeight = 36,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
	})
	local track = Primitives.Create("Frame", {
		Name = "Switch",
		Parent = card.Right,
		Size = UDim2.fromOffset(46, 26),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
	})
	Primitives.Corner(track, 999)
	local trackStroke = Primitives.Stroke(track, "SwitchBorder", 1, 0)
	local knob = Primitives.Create("Frame", {
		Name = "Knob",
		Parent = track,
		Size = UDim2.fromOffset(22, 22),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Corner(knob, 999)
	Primitives.Stroke(knob, "GlassEdge", 1, 0.78)
	local knobScale = Primitives.Create("UIScale", {
		Parent = knob,
		Scale = 1,
	})
	self.Track = track
	self.TrackStroke = trackStroke
	self.Knob = knob
	self.KnobScale = knobScale

	function self:_ApplyState(animate)
		local on = self.Value == true
		local fill = Theme:Get(on and "Accent" or "SwitchOff")
		local border = Theme:Get(on and "AccentBorder" or "SwitchBorder")
		local extra = self.Enabled and 0 or 0.22
		local targetPosition = on and UDim2.new(1, -24, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		if animate then
			Anim.Tween(track, 0.22, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			Anim.Tween(trackStroke, 0.22, {
				Color = border.Color,
				Transparency = math.clamp(border.Transparency + extra, 0, 1),
			})
			Anim.Tween(knob, 0.24, {
				Position = targetPosition,
			}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			track.BackgroundColor3 = fill.Color
			track.BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1)
			trackStroke.Color = border.Color
			trackStroke.Transparency = math.clamp(border.Transparency + extra, 0, 1)
			knob.Position = targetPosition
		end
	end

	function self:Set(value, silent)
		value = value == true
		if self.Value == value then
			self:_ApplyState(false)
			return self
		end
		self.Value = value
		self:_ApplyState(true)
		Base.Notify(self, silent)
		return self
	end

	function self:Toggle()
		if not self.Enabled then
			return self
		end
		Haptic.Click()
		return self:Set(not self.Value)
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return value == true
	end

	function self:OnEnabledChanged(enabled)
		card.Instance.Active = enabled
		self:_ApplyState(false)
	end

	function self:Destroy()
		if self._ThemeConnection then
			self._ThemeConnection:Disconnect()
		end
		Base.Destroy(self)
	end

	self._ThemeConnection = Theme.OnChange:Connect(function()
		self:_ApplyState(false)
	end)
	if self.Window then
		self.Window:_Track(self._ThemeConnection)
	end
	self:_ApplyState(false)
	card.Instance.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		self:Toggle()
	end)
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Toggle
end function __FLINT_BUNDLE.F():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.F if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.F=v end return v.c end end do local function __modImpl()
local Actions = __FLINT_BUNDLE.s()
local Checkbox = __FLINT_BUNDLE.t()
local Colorpicker = __FLINT_BUNDLE.u()
local Containers = __FLINT_BUNDLE.w()
local Display = __FLINT_BUNDLE.x()
local Dropdown = __FLINT_BUNDLE.y()
local Extras = __FLINT_BUNDLE.z()
local Input = __FLINT_BUNDLE.A()
local Keybind = __FLINT_BUNDLE.B()
local Layout = __FLINT_BUNDLE.v()
local Managers = __FLINT_BUNDLE.C()
local Section = __FLINT_BUNDLE.D()
local Slider = __FLINT_BUNDLE.E()
local Toggle = __FLINT_BUNDLE.F()

local function MultiDropdown(ctx, props)
	local p = props and table.clone(props) or {}
	p.Multi = true
	return Dropdown.new(ctx, p)
end

return {
	Section = Section.new,
	Paragraph = Display.Paragraph,
	Label = Display.Label,
	Divider = Display.Divider,
	Separator = Display.Divider,
	Space = Display.Space,
	Badge = Display.Badge,
	Stat = Display.Stat,
	Progress = Display.Progress,
	Code = Display.Code,
	Console = Display.Console,
	Image = Display.Image,
	Viewport = Display.Viewport,
	Button = Actions.Button,
	ButtonGroup = Actions.ButtonGroup,
	Custom = Actions.Custom,
	Toggle = Toggle.new,
	Checkbox = Checkbox.new,
	Slider = Slider.new,
	Input = Input.new,
	Textbox = Input.new,
	Colorpicker = Colorpicker.new,
	Keybind = Keybind.new,
	Dropdown = Dropdown.new,
	MultiDropdown = MultiDropdown,
	Accordion = Layout.Accordion,
	Group = Layout.Group,
	Groupbox = Containers.Groupbox,
	ScrollingFrame = Containers.ScrollingFrame,
	HStack = Layout.HStack,
	VStack = Layout.VStack,
	Segmented = Extras.Segmented,
	Chips = Extras.Chips,
	Stepper = Extras.Stepper,
	Callout = Extras.Callout,
	KeyValue = Extras.KeyValue,
	RangeSlider = Extras.RangeSlider,
	Sparkline = Extras.Sparkline,
	SearchBar = Managers.SearchBar,
	ConfigManager = Managers.ConfigManager,
	ThemeManager = Managers.ThemeManager,
}
end function __FLINT_BUNDLE.G():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.G if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.G=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Primitives = __FLINT_BUNDLE.m()
local Signal = __FLINT_BUNDLE.f()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Elements = __FLINT_BUNDLE.G()

local Tab = {}
Tab.__index = Tab

local methodMap = {
	{ "Section", "Section" },
	{ "Paragraph", "Paragraph" },
	{ "Text", "Paragraph" },
	{ "Label", "Label" },
	{ "Divider", "Divider" },
	{ "Separator", "Divider" },
	{ "Space", "Space" },
	{ "Badge", "Badge" },
	{ "Stat", "Stat" },
	{ "Progress", "Progress" },
	{ "Code", "Code" },
	{ "Console", "Console" },
	{ "Image", "Image" },
	{ "Viewport", "Viewport" },
	{ "Button", "Button" },
	{ "ButtonGroup", "ButtonGroup" },
	{ "Custom", "Custom" },
	{ "Switch", "Toggle" },
	{ "Toggle", "Toggle" },
	{ "Checkbox", "Checkbox" },
	{ "Slider", "Slider" },
	{ "Input", "Input" },
	{ "Textbox", "Input" },
	{ "Colorpicker", "Colorpicker" },
	{ "ColorPicker", "Colorpicker" },
	{ "Keybind", "Keybind" },
	{ "Dropdown", "Dropdown" },
	{ "MultiDropdown", "MultiDropdown" },
	{ "Accordion", "Accordion" },
	{ "Group", "Group" },
	{ "Groupbox", "Groupbox" },
	{ "ScrollingFrame", "ScrollingFrame" },
	{ "ScrollFrame", "ScrollingFrame" },
	{ "HStack", "HStack" },
	{ "VStack", "VStack" },
	{ "Segmented", "Segmented" },
	{ "Chips", "Chips" },
	{ "Stepper", "Stepper" },
	{ "Callout", "Callout" },
	{ "KeyValue", "KeyValue" },
	{ "RangeSlider", "RangeSlider" },
	{ "Sparkline", "Sparkline" },
	{ "SearchBar", "SearchBar" },
	{ "ConfigManager", "ConfigManager" },
	{ "ThemeManager", "ThemeManager" },
}

local function ResolveKind(kind)
	if kind == "Switch" then
		return "Toggle"
	elseif kind == "Text" then
		return "Paragraph"
	elseif kind == "ColorPicker" then
		return "Colorpicker"
	end
	return kind
end

function Tab.new(window, props)
	props = props or {}
	local self = setmetatable({}, Tab)
	self.Window = window
	self.Index = props.Index or Util.GenerateGUID()
	self.Title = props.Title or props.Name or "Tab"
	self.Description = props.Description or props.Subtitle
	self.Icon = props.Icon
	self.Selected = false
	self.Locked = false
	self.LockReason = nil
	self.Elements = {}
	self._NextOrder = 0
	self._Hovered = false
	self.OnSelect = Signal.new("TabSelect")
	self.Compact = window.Compact == true

	if props.Locked ~= nil and props.Locked ~= false then
		self.Locked = true
		self.LockReason = typeof(props.Locked) == "string" and props.Locked or "This tab is locked."
	end

	local item = Primitives.Create("Frame", {
		Name = "Tab_" .. self.Title,
		Parent = window.TabScroll,
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder or window:_NextTabOrder(),
		Visible = props.Hidden ~= true,
	})
	self.Item = item
	local selectedPill = Primitives.Create("Frame", {
		Name = "SelectedPill",
		Parent = item,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	})
	Primitives.Corner(selectedPill, 12)
	Theme:Bind(selectedPill, "BackgroundColor3", "AccentSoft")
	local selectedStroke = Primitives.Stroke(selectedPill, "AccentBorder", 1, 0)
	selectedStroke.Transparency = 1
	local activeBar = Primitives.Create("Frame", {
		Name = "ActiveBar",
		Parent = selectedPill,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.new(0, 3, 0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	Primitives.Corner(activeBar, 999)
	Theme:Bind(activeBar, "BackgroundColor3", "Accent")
	self.ActiveBar = activeBar
	local hoverPill = Primitives.Create("Frame", {
		Name = "HoverPill",
		Parent = item,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	})
	Primitives.Corner(hoverPill, 12)
	Theme:Bind(hoverPill, "BackgroundColor3", "SidebarPill")
	local hoverStroke = Primitives.Stroke(hoverPill, "SidebarPillBorder", 1, 0)
	hoverStroke.Transparency = 1
	self.SelectedPill = selectedPill
	self.SelectedStroke = selectedStroke
	self.HoverPill = hoverPill
	self.HoverStroke = hoverStroke

	self.IconHandle = nil
	self.InitialLabel = nil
	if self.Compact then
		if self.Icon then
			self.IconHandle = Icon.Create({
				Parent = item,
				Icon = self.Icon,
				Size = 19,
				Color = "TextMuted",
				Name = "Icon",
			})
			self.IconHandle.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
			self.IconHandle.Instance.Position = UDim2.fromScale(0.5, 0.5)
			self.IconHandle.Instance.ZIndex = 3
		else
			self.InitialLabel = Primitives.Create("TextLabel", {
				Name = "Initial",
				Parent = item,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Text = string.upper(string.sub(self.Title, 1, 1)),
				TextSize = 15,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 3,
			})
			Theme:Bind(self.InitialLabel, "TextColor3", "TextSecondary")
		end
	else
		if self.Icon then
			self.IconHandle = Icon.Create({
				Parent = item,
				Icon = self.Icon,
				Size = 18,
				Color = "TextMuted",
				Name = "Icon",
			})
			self.IconHandle.Instance.AnchorPoint = Vector2.new(0, 0.5)
			self.IconHandle.Instance.Position = UDim2.new(0, 12, 0.5, 0)
			self.IconHandle.Instance.ZIndex = 3
		end
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = item,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -52, 1, 0),
		Position = UDim2.new(0, self.Icon and 40 or 14, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = self.Title,
		TextSize = 13,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = not self.Compact,
		ZIndex = 3,
	})
	Theme:Bind(label, "TextColor3", "TextSecondary")
	self.TitleLabel = label

	self.BadgePill = nil
	local badgeText = props.Badge or props.Tag
	if badgeText ~= nil and not self.Compact then
		self:_CreateBadge(badgeText)
	end

	local hitbox = Primitives.Create("TextButton", {
		Name = "Hitbox",
		Parent = item,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 10,
	})
	self.Hitbox = hitbox
	hitbox.MouseEnter:Connect(function()
		self._Hovered = true
		self:_ApplyState(false)
	end)
	hitbox.MouseLeave:Connect(function()
		self._Hovered = false
		self:_ApplyState(false)
	end)
	hitbox.Activated:Connect(function()
		if self.Locked then
			if window and window.Notify then
				window:Notify({
					Title = "Tab locked",
					Content = self.LockReason or "This tab is not available.",
					Icon = "lucide:lock",
					Variant = "Warning",
					Duration = 3,
				})
			end
			return
		end
		Haptic.Click()
		window:SelectTab(self)
	end)

	local page = Primitives.Create("Frame", {
		Name = "Page_" .. self.Title,
		Parent = window.Pages,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
	})
	self.Page = page
	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "Scroll",
		Parent = page,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.Never,
	})
	Primitives.Create("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, 16),
		PaddingBottom = UDim.new(0, 38),
		PaddingLeft = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 18),
	})
	Primitives.Create("UIListLayout", {
		Parent = scroll,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
	})
	self.Scroll = scroll
	local thumb = Primitives.Create("Frame", {
		Name = "ScrollThumb",
		Parent = page,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -7, 0, 14),
		Size = UDim2.new(0, 4, 0, 40),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.95,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 30,
	})
	Primitives.Corner(thumb, 999)
	Theme:Bind(thumb, "BackgroundColor3", "ScrollThumb")
	self.Thumb = thumb
	self._ThumbToken = 0

	local function UpdateThumb(show)
		local windowHeight = scroll.AbsoluteWindowSize.Y
		local canvasHeight = scroll.AbsoluteCanvasSize.Y
		if windowHeight <= 0 or canvasHeight <= windowHeight + 2 then
			thumb.Visible = false
			return
		end
		local maxScroll = math.max(canvasHeight - windowHeight, 1)
		local ratio = math.clamp(scroll.CanvasPosition.Y / maxScroll, 0, 1)
		local track = math.max(windowHeight - 28, 10)
		local thumbHeight = math.clamp((windowHeight / canvasHeight) * track, 22, track)
		thumb.Visible = true
		thumb.Size = UDim2.new(0, 4, 0, thumbHeight)
		thumb.Position = UDim2.new(1, -7, 0, 14 + ratio * (track - thumbHeight))
		if show then
			self._ThumbToken += 1
			local token = self._ThumbToken
			thumb.BackgroundTransparency = 0.35
			task.delay(0.9, function()
				if self._ThumbToken == token and thumb.Parent then
					Anim.Tween(thumb, 0.3, {
						BackgroundTransparency = 1,
					})
				end
			end)
		end
	end
	self._UpdateThumb = UpdateThumb
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		UpdateThumb(true)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		UpdateThumb(false)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
		UpdateThumb(false)
	end)

	if self.Title and self.Title ~= "" then
		local header = Primitives.Create("Frame", {
			Name = "Header",
			Parent = scroll,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 0,
		})
		Primitives.Create("UIListLayout", {
			Parent = header,
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 3),
		})
		local headerTitle = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = header,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = self.Title,
			TextSize = 24,
			FontFace = Fonts.Get("Bold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 1,
		})
		Theme:Bind(headerTitle, "TextColor3", "Text")
		self.HeaderTitle = headerTitle
		if self.Description then
			local headerDesc = Primitives.Create("TextLabel", {
				Name = "Description",
				Parent = header,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = tostring(self.Description),
				TextSize = 13,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = 2,
			})
			Theme:Bind(headerDesc, "TextColor3", "TextSecondary")
			self.HeaderDescription = headerDesc
		end
		local spacer = Primitives.Create("Frame", {
			Name = "Spacer",
			Parent = scroll,
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		self.HeaderSpacer = spacer
	end

	self._ThemeConnection = Theme.OnChange:Connect(function()
		self:_ApplyState(true)
	end)
	if window then
		window:_Track(self._ThemeConnection)
	end

	for _, pair in methodMap do
		local name, kind = pair[1], pair[2]
		local method = function(tabSelf, properties)
			return tabSelf:_AddTo(tabSelf, kind, properties or {})
		end
		self[name] = method
		self["Create" .. name] = method
	end
	self:_ApplyState(false)
	return self
end

function Tab:_SyncTitleLayout()
	if self.Compact or not self.TitleLabel then
		return
	end
	local left = self.IconHandle and 40 or 14
	local right = self.BadgePill and 46 or 12
	self.TitleLabel.Position = UDim2.new(0, left, 0.5, 0)
	self.TitleLabel.Size = UDim2.new(1, -(left + right), 1, 0)
end

function Tab:_CreateBadge(text)
	if self.Compact then
		return nil
	end
	if self.BadgePill then
		self.BadgePill:SetText(text)
		return self.BadgePill
	end
	local badge = Primitives.Pill({
		Parent = self.Item,
		Text = tostring(text),
		Fill = "AccentSoft",
		Stroke = "AccentBorder",
		TextColor = "Accent",
		Height = 18,
		TextSize = 10,
		PaddingX = 7,
		ZIndex = 4,
	})
	badge.Instance.AnchorPoint = Vector2.new(1, 0.5)
	badge.Instance.Position = UDim2.new(1, -10, 0.5, 0)
	self.BadgePill = badge
	self:_SyncTitleLayout()
	return badge
end

function Tab:_ApplyState(instant)
	local selected = self.Selected and not self.Locked
	local hovered = self._Hovered and not self.Locked
	local selectedFill = Theme:Get("AccentSoft")
	local selectedBorder = Theme:Get("AccentBorder")
	local hoverFill = Theme:Get("SidebarPill")
	local hoverBorder = Theme:Get("SidebarPillBorder")
	local pillTransparency = selected and selectedFill.Transparency or 1
	local strokeTransparency = selected and selectedBorder.Transparency or 1
	local hoverTransparency = (hovered and not selected) and hoverFill.Transparency or 1
	local hoverStrokeTransparency = (hovered and not selected) and hoverBorder.Transparency or 1
	local labelToken = selected and "Text" or (hovered and "Text" or "TextSecondary")
	local iconToken = selected and "Accent" or (hovered and "Text" or "TextMuted")
	if self.Locked then
		labelToken = "TextMuted"
		iconToken = "TextMuted"
	end
	local labelResolved = Theme:Get(labelToken)
	local labelTransparency = math.clamp(labelResolved.Transparency + (self.Locked and 0.25 or 0), 0, 1)
	local function Apply()
		self.SelectedPill.BackgroundTransparency = pillTransparency
		self.SelectedStroke.Transparency = strokeTransparency
		if self.ActiveBar then
			self.ActiveBar.BackgroundTransparency = selected and 0 or 1
			self.ActiveBar.Size = UDim2.new(0, 3, 0, selected and 18 or 0)
		end
		self.HoverPill.BackgroundTransparency = hoverTransparency
		self.HoverStroke.Transparency = hoverStrokeTransparency
		self.TitleLabel.TextColor3 = labelResolved.Color
		self.TitleLabel.TextTransparency = labelTransparency
	end
	if instant then
		Apply()
	else
		Anim.Tween(self.SelectedPill, 0.2, {
			BackgroundTransparency = pillTransparency,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		Anim.Tween(self.SelectedStroke, 0.2, {
			Transparency = strokeTransparency,
		})
		if self.ActiveBar then
			Anim.Tween(self.ActiveBar, 0.24, {
				BackgroundTransparency = selected and 0 or 1,
				Size = UDim2.new(0, 3, 0, selected and 18 or 0),
			}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
		Anim.Tween(self.HoverPill, 0.16, {
			BackgroundTransparency = hoverTransparency,
		})
		Anim.Tween(self.HoverStroke, 0.16, {
			Transparency = hoverStrokeTransparency,
		})
		Anim.Tween(self.TitleLabel, 0.16, {
			TextColor3 = labelResolved.Color,
			TextTransparency = labelTransparency,
		})
	end
	if self.IconHandle then
		self.IconHandle:SetColor(iconToken)
	end
	if self.InitialLabel then
		Theme:Bind(self.InitialLabel, "TextColor3", labelToken)
	end
end

function Tab:_SetSelected(selected, noAnimation)
	selected = selected == true
	if self.Selected == selected then
		if selected and self.Page then
			self.Page.Visible = true
		end
		return
	end
	self.Selected = selected
	if not self.Page then
		return
	end
	self.Page.Visible = selected
	self:_ApplyState(noAnimation == true)
	if selected then
		if noAnimation then
			self.Page.Position = UDim2.fromScale(0, 0)
		else
			self.Page.Position = UDim2.new(0, 0, 0, 8)
			Anim.Tween(self.Page, 0.28, {
				Position = UDim2.new(0, 0, 0, 0),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
		task.defer(function()
			if self.Scroll and self._UpdateThumb then
				self._UpdateThumb(false)
			end
		end)
	end
	self.OnSelect:Fire(selected)
end

function Tab:Select(noAnimation)
	if self.Locked or not self.Page then
		return self
	end
	self.Window:SelectTab(self, noAnimation == true)
	return self
end

function Tab:Deselect(noAnimation)
	self:_SetSelected(false, noAnimation == true)
	return self
end

function Tab:IsSelected()
	return self.Selected
end

function Tab:SetTitle(title)
	self.Title = tostring(title or "Tab")
	self.TitleLabel.Text = self.Title
	if self.HeaderTitle then
		self.HeaderTitle.Text = self.Title
	end
	if self.InitialLabel then
		self.InitialLabel.Text = string.upper(string.sub(self.Title, 1, 1))
	end
	self.Item.Name = "Tab_" .. self.Title
	return self
end

function Tab:SetDescription(description)
	self.Description = description
	if self.HeaderDescription then
		self.HeaderDescription.Text = tostring(description or "")
		self.HeaderDescription.Visible = description ~= nil and description ~= ""
	end
	return self
end

function Tab:SetIcon(icon)
	self.Icon = icon
	if self.IconHandle then
		self.IconHandle:Set(icon)
	elseif icon and not self.Compact then
		self.IconHandle = Icon.Create({
			Parent = self.Item,
			Icon = icon,
			Size = 18,
			Color = "TextMuted",
			Name = "Icon",
		})
		self.IconHandle.Instance.AnchorPoint = Vector2.new(0, 0.5)
		self.IconHandle.Instance.Position = UDim2.new(0, 12, 0.5, 0)
		self.IconHandle.Instance.ZIndex = 3
		self:_SyncTitleLayout()
	end
	self:_ApplyState(true)
	return self
end

function Tab:SetBadge(text)
	if text == nil or text == "" then
		if self.BadgePill then
			self.BadgePill:Destroy()
			self.BadgePill = nil
			self:_SyncTitleLayout()
		end
		return self
	end
	self:_CreateBadge(text)
	return self
end

function Tab:SetEnabled(enabled)
	if enabled then
		return self:Unlock()
	end
	return self:Lock(self.LockReason)
end

function Tab:Lock(reason)
	self.Locked = true
	self.LockReason = reason or self.LockReason or "This tab is locked."
	if self.Selected then
		self.Window:_SelectFallbackTab(self)
	end
	self:_ApplyState(false)
	return self
end

function Tab:Unlock()
	self.Locked = false
	self.LockReason = nil
	self:_ApplyState(false)
	return self
end

function Tab:IsLocked()
	return self.Locked
end

function Tab:SetVisible(visible)
	self.Item.Visible = visible ~= false
	return self
end

function Tab:_RefreshVisibility()
	local collapsed = false
	for _, element in self.Elements do
		if element.Kind == "Section" then
			collapsed = element.Collapsed == true
			if element.SetSectionHidden then
				element:SetSectionHidden(false)
			end
		elseif element.SetSectionHidden then
			element:SetSectionHidden(collapsed)
		end
		if element._RefreshVisibility and element ~= self then
			element:_RefreshVisibility()
		end
	end
end

function Tab:_AddTo(host, kind, props)
	props = props or {}
	local resolvedKind = ResolveKind(kind)
	local constructor = Elements[resolvedKind]
	if not constructor then
		warn("[FlintUI] Unknown element kind: " .. tostring(kind))
		return nil
	end
	local isRoot = host == self
	local order
	if isRoot then
		order = props.LayoutOrder or (self._NextOrder + 10)
		self._NextOrder = order
	else
		order = props.LayoutOrder or 0
	end
	local parentFrame = isRoot and self.Scroll or host.Parent
	local ctx = {
		Tab = self,
		Window = self.Window,
		Parent = parentFrame,
		Host = host,
		Order = order,
		IsNested = not isRoot,
	}
	local element = constructor(ctx, props)
	if not element then
		return nil
	end
	if isRoot then
		self.Elements[#self.Elements + 1] = element
		self:_RefreshVisibility()
	elseif host._RefreshVisibility then
		host:_RefreshVisibility()
	end
	self.Window.AllElements[#self.Window.AllElements + 1] = {
		Element = element,
		Tab = self,
		Title = element.Title or resolvedKind,
		Content = element.Description or "",
		Kind = resolvedKind,
	}
	return element
end

function Tab:ScrollToElement(element)
	if not element or not element.Instance then
		return self
	end
	local targetY = 0
	local ok, pos = pcall(function()
		return element.Instance.AbsolutePosition.Y - self.Scroll.AbsolutePosition.Y + self.Scroll.CanvasPosition.Y
	end)
	if ok and pos then
		targetY = math.max(0, pos - 70)
	end
	Anim.Tween(self.Scroll, 0.35, {
		CanvasPosition = Vector2.new(self.Scroll.CanvasPosition.X, targetY),
	}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	return self
end

function Tab:GetElements()
	return table.clone(self.Elements)
end

function Tab:Clear()
	for i = #self.Elements, 1, -1 do
		local element = self.Elements[i]
		if element and element.Destroy then
			element:Destroy()
		end
	end
	table.clear(self.Elements)
	if self.Window and self.Window.AllElements then
		for i = #self.Window.AllElements, 1, -1 do
			if self.Window.AllElements[i].Tab == self then
				table.remove(self.Window.AllElements, i)
			end
		end
	end
	self._NextOrder = 0
	return self
end

function Tab:CreateSubTab(props)
	props = props or {}
	local tab = self
	if not self._SubTabs then
		self._SubTabs = {}
		self._SelectedSubTab = nil
		local bar = Primitives.Create("Frame", {
			Name = "SubTabBar",
			Parent = self.Scroll,
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 2,
		})
		Primitives.Corner(bar, 12)
		Theme:Bind(bar, "BackgroundColor3", "Field")
		Primitives.Stroke(bar, "FieldBorder", 1, 0)
		Primitives.Create("UIPadding", {
			Parent = bar,
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
			PaddingLeft = UDim.new(0, 3),
			PaddingRight = UDim.new(0, 3),
		})
		local track = Primitives.Create("Frame", {
			Name = "Track",
			Parent = bar,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
		local indicator = Primitives.Create("Frame", {
			Name = "Indicator",
			Parent = track,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.fromScale(0, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		Primitives.Corner(indicator, 9)
		Primitives.GradientFill(indicator, "Accent", "Accent2", 90)
		Primitives.Shadow(indicator, "Accent", 10, 2, 0, 0, 0.55)
		local buttonsRow = Primitives.Create("Frame", {
			Name = "Buttons",
			Parent = track,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
		})
		local pagesHolder = Primitives.Create("Frame", {
			Name = "SubTabPages",
			Parent = self.Scroll,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 3,
		})
		self._SubTabBar = bar
		self._SubTabButtonsRow = buttonsRow
		self._SubTabIndicator = indicator
		self._SubTabPages = pagesHolder
	end

	local titleText = tostring(props.Title or props.Name or ("SubTab " .. tostring(#self._SubTabs + 1)))
	local page = Primitives.Create("Frame", {
		Name = "SubPage_" .. titleText,
		Parent = self._SubTabPages,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
	})
	Primitives.Create("UIListLayout", {
		Parent = page,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})

	local button = Primitives.Create("TextButton", {
		Name = "SubTabBtn_" .. titleText,
		Parent = self._SubTabButtonsRow,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
	})
	local inner = Primitives.Create("Frame", {
		Name = "Inner",
		Parent = button,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	Primitives.Create("UIListLayout", {
		Parent = inner,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 5),
	})
	local iconHandle = nil
	if props.Icon then
		iconHandle = Icon.Create({
			Parent = inner,
			Icon = props.Icon,
			Size = 14,
			Color = "TextSecondary",
			LayoutOrder = 1,
		})
		iconHandle.Instance.ZIndex = 5
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = inner,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = titleText,
		TextSize = 12,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		LayoutOrder = 2,
		ZIndex = 5,
	})
	Theme:Bind(label, "TextColor3", "TextSecondary")

	local subTab = {
		Kind = "SubTab",
		Title = titleText,
		Icon = props.Icon,
		Tab = tab,
		Window = tab.Window,
		Parent = page,
		Page = page,
		ButtonFrame = button,
		TitleLabel = label,
		IconView = iconHandle,
		Elements = {},
		Selected = false,
		OnSelect = Signal.new("SubTabSelect"),
		_NextOrder = 0,
	}

	function subTab:_Add(elementKind, properties)
		properties = properties or {}
		properties.LayoutOrder = properties.LayoutOrder or self._NextOrder
		self._NextOrder += 10
		local element = tab:_AddTo(self, elementKind, properties)
		if element then
			self.Elements[#self.Elements + 1] = element
		end
		return element
	end

	function subTab:_RefreshVisibility()
		local collapsed = false
		for _, element in self.Elements do
			if element.Kind == "Section" then
				collapsed = element.Collapsed == true
				if element.SetSectionHidden then
					element:SetSectionHidden(false)
				end
			elseif element.SetSectionHidden then
				element:SetSectionHidden(collapsed)
			end
			if element._RefreshVisibility and element ~= self then
				element:_RefreshVisibility()
			end
		end
	end

	for _, pair in methodMap do
		local name, kind = pair[1], pair[2]
		local method = function(s, properties)
			return s:_Add(kind, properties or {})
		end
		subTab[name] = method
		subTab["Create" .. name] = method
	end

	local function LayoutSubTabs(animate)
		local count = #tab._SubTabs
		if count == 0 then
			return
		end
		local selectedIdx = 1
		for idx, st in tab._SubTabs do
			st.ButtonFrame.Size = UDim2.new(1 / count, 0, 1, 0)
			st.ButtonFrame.Position = UDim2.new((idx - 1) / count, 0, 0, 0)
			local isSel = st == tab._SelectedSubTab
			if isSel then
				selectedIdx = idx
			end
			local token = isSel and "TextOnAccent" or "TextSecondary"
			Theme:Bind(st.TitleLabel, "TextColor3", token)
			if st.IconView then
				st.IconView:SetColor(token)
			end
		end
		local targetSize = UDim2.new(1 / count, 0, 1, 0)
		local targetPos = UDim2.new((selectedIdx - 1) / count, 0, 0, 0)
		if animate then
			Anim.Tween(tab._SubTabIndicator, 0.22, {
				Size = targetSize,
				Position = targetPos,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			tab._SubTabIndicator.Size = targetSize
			tab._SubTabIndicator.Position = targetPos
		end
	end

	function subTab:Select(noAnimation)
		if tab._SelectedSubTab == self then
			return self
		end
		for _, other in tab._SubTabs do
			other.Selected = other == self
			other.Page.Visible = other == self
		end
		tab._SelectedSubTab = self
		LayoutSubTabs(not noAnimation)
		if not noAnimation then
			Haptic.Click()
		end
		self.OnSelect:Fire(true)
		return self
	end

	button.Activated:Connect(function()
		subTab:Select(false)
	end)

	function subTab:Destroy()
		for _, element in self.Elements do
			if element.Destroy then
				element:Destroy()
			end
		end
		table.clear(self.Elements)
		self.OnSelect:DisconnectAll()
		if self.Page then
			Theme:Cleanup(self.Page)
			if self.Page.Parent then
				self.Page:Destroy()
			end
			self.Page = nil
		end
	end

	tab._SubTabs[#tab._SubTabs + 1] = subTab
	if not tab._SelectedSubTab then
		subTab:Select(true)
	else
		LayoutSubTabs(false)
	end
	return subTab
end

function Tab:SubTab(props)
	return self:CreateSubTab(props)
end

function Tab:Destroy()
	if self._ThemeConnection then
		self._ThemeConnection:Disconnect()
		self._ThemeConnection = nil
	end
	self.OnSelect:DisconnectAll()
	for _, element in self.Elements do
		if element.Destroy then
			element:Destroy()
		end
	end
	table.clear(self.Elements)
	if self._SubTabs then
		for _, subTab in self._SubTabs do
			if subTab.Destroy then
				subTab:Destroy()
			end
		end
		table.clear(self._SubTabs)
		self._SubTabs = nil
		self._SelectedSubTab = nil
	end
	if self.Item then
		Theme:Cleanup(self.Item)
		self.Item:Destroy()
		self.Item = nil
	end
	if self.Page then
		Theme:Cleanup(self.Page)
		self.Page:Destroy()
		self.Page = nil
	end
end

function Tab:Remove()
	self.Window:_RemoveTab(self)
end

return Tab
end function __FLINT_BUNDLE.H():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.H if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.H=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Fonts = __FLINT_BUNDLE.b()
local Primitives = __FLINT_BUNDLE.m()
local Services = __FLINT_BUNDLE.c()
local Theme = __FLINT_BUNDLE.j()

local Tooltip = {}
Tooltip.__index = Tooltip

function Tooltip.new(screenGui)
	local self = setmetatable({
		ScreenGui = screenGui,
		Frame = nil,
		Label = nil,
		Scale = nil,
		_Token = 0,
		_ActiveTarget = nil,
		_Visible = false,
	}, Tooltip)

	local frame = Primitives.Create("Frame", {
		Name = "FlintUI_Tooltip",
		Parent = screenGui,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 9500,
	})
	Primitives.Corner(frame, 10)
	Theme:Bind(frame, "BackgroundColor3", "Tooltip")
	Primitives.Stroke(frame, "CardBorder", 1, 0)
	Primitives.TopHighlight(frame, 20, 0.5, 9501)
	Primitives.Shadow(frame, "Shadow", 20, 8, -4, -4, 0.25)
	Primitives.Create("UIPadding", {
		Parent = frame,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	})
	Primitives.Create("UISizeConstraint", {
		Parent = frame,
		MaxSize = Vector2.new(260, 140),
	})
	local scale = Primitives.Create("UIScale", {
		Parent = frame,
		Scale = 0.94,
	})
	local label = Primitives.Create("TextLabel", {
		Name = "Text",
		Parent = frame,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = 12,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
		ZIndex = 9502,
	})
	Theme:Bind(label, "TextColor3", "TooltipText")

	self.Frame = frame
	self.Label = label
	self.Scale = scale
	return self
end

function Tooltip:Show(target, text)
	if not self.Frame or not text or text == "" then
		return
	end
	self._Token += 1
	local token = self._Token
	self._ActiveTarget = target
	self.Label.Text = tostring(text)

	task.delay(0.28, function()
		if self._Token ~= token or self._ActiveTarget ~= target or not self.Frame or not self.Frame.Parent then
			return
		end
		local vp = Services.Viewport()
		local mouseOk, mouse = pcall(function()
			return Services.UserInputService:GetMouseLocation()
		end)
		local posX = (mouseOk and mouse and mouse.X or 200) + 14
		local posY = (mouseOk and mouse and mouse.Y or 200) + 18
		if posX + 260 > vp.X - 12 then
			posX = math.max(12, vp.X - 272)
		end
		if posY + 60 > vp.Y - 12 then
			posY = math.max(12, posY - 64)
		end
		self.Frame.Position = UDim2.fromOffset(posX, posY)
		self.Frame.Visible = true
		self._Visible = true
		self.Scale.Scale = 0.94
		Anim.Scale(self.Scale, 1, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
end

function Tooltip:Hide(target)
	if target ~= nil and self._ActiveTarget ~= target then
		return
	end
	self._Token += 1
	self._ActiveTarget = nil
	self._Visible = false
	if self.Frame then
		self.Frame.Visible = false
	end
end

function Tooltip:Attach(target, textProvider)
	if not target then
		return nil
	end
	local enterConn = target.MouseEnter:Connect(function()
		local text = typeof(textProvider) == "function" and textProvider() or textProvider
		if text and text ~= "" then
			self:Show(target, text)
		end
	end)
	local leaveConn = target.MouseLeave:Connect(function()
		self:Hide(target)
	end)
	return {
		Disconnect = function()
			enterConn:Disconnect()
			leaveConn:Disconnect()
			self:Hide(target)
		end,
	}
end

function Tooltip:Destroy()
	self:Hide()
	if self.Frame then
		Theme:Cleanup(self.Frame)
		if self.Frame.Parent then
			self.Frame:Destroy()
		end
		self.Frame = nil
	end
end

return Tooltip
end function __FLINT_BUNDLE.I():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.I if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.I=v end return v.c end end do local function __modImpl()
local Anim = __FLINT_BUNDLE.k()
local Capabilities = __FLINT_BUNDLE.a()
local Config = __FLINT_BUNDLE.p()
local Filesystem = __FLINT_BUNDLE.e()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icon = __FLINT_BUNDLE.l()
local Pointer = __FLINT_BUNDLE.q()
local Services = __FLINT_BUNDLE.c()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Primitives = __FLINT_BUNDLE.m()
local Tab = __FLINT_BUNDLE.H()
local Tooltip = __FLINT_BUNDLE.I()

local Window = {}
Window.__index = Window

local kindIcons = {
	Section = "lucide:list",
	Paragraph = "lucide:align-left",
	Label = "lucide:type",
	Divider = "lucide:minus",
	Space = "lucide:move-vertical",
	Badge = "lucide:tag",
	Stat = "lucide:bar-chart-3",
	Progress = "lucide:loader",
	Code = "lucide:code",
	Console = "lucide:terminal",
	Image = "lucide:image",
	Viewport = "lucide:box",
	Button = "lucide:mouse-pointer-click",
	ButtonGroup = "lucide:layout-grid",
	Custom = "lucide:puzzle",
	Toggle = "lucide:toggle-left",
	Checkbox = "lucide:square-check",
	Slider = "lucide:sliders-horizontal",
	Input = "lucide:text-cursor-input",
	Colorpicker = "lucide:palette",
	Keybind = "lucide:keyboard",
	Dropdown = "lucide:chevron-down",
	Accordion = "lucide:chevrons-up-down",
	Group = "lucide:layout-grid",
	HStack = "lucide:columns-2",
	VStack = "lucide:rows-2",
	Segmented = "lucide:sliders-horizontal",
	Chips = "lucide:tag",
	Stepper = "lucide:plus",
	Callout = "lucide:info",
	KeyValue = "lucide:list",
	RangeSlider = "lucide:sliders-horizontal",
	Sparkline = "lucide:activity",
	Groupbox = "lucide:box",
	ScrollingFrame = "lucide:list",
	SearchBar = "lucide:search",
	ConfigManager = "lucide:save",
	ThemeManager = "lucide:palette",
	MultiDropdown = "lucide:chevron-down",
	Textbox = "lucide:text-cursor-input",
	Separator = "lucide:minus",
	Tab = "lucide:app-window",
}

local function Pick(source, primary, secondary, fallback)
	if source[primary] ~= nil then
		return source[primary]
	end
	if secondary and source[secondary] ~= nil then
		return source[secondary]
	end
	return fallback
end

local function ResolveKeyConfig(library, props)
	local config = props.KeySystem
	if config == nil then
		config = library.DefaultKeySystem
	end
	if config == true then
		config = library.DefaultKeySystem
	end
	if typeof(config) ~= "table" then
		return nil
	end
	return config
end

function Window.new(library, props)
	props = props or {}
	local self = setmetatable({}, Window)
	self.Library = library
	self.Index = Util.GenerateGUID()
	self.UniqueId = props.Id or props.UniqueId
	self.Title = tostring(Pick(props, "Title", "name", "FlintUI"))
	self.Subtitle = Pick(props, "Subtitle", "subtitle", "Script Hub")
	self.Author = props.Author
	self.Icon = Pick(props, "Icon", "icon", "lucide:sparkles")
	self.IconColor = props.IconColor or "Accent"
	self.Tabs = {}
	self.AllElements = {}
	self._Registry = {}
	self._Dropdowns = {}
	self._Connections = {}
	self._DialogStack = {}
	self._Dialogs = {}
	self._DialogZ = 100
	self._NextSidebarOrder = 0
	self._SaveToken = 0
	self._Dirty = false
	self._ConfigApplied = false
	self._LoadingConfig = false
	self._LoadedConfig = nil
	self.Opened = false
	self.Destroyed = false
	self.Maximized = false
	self._SearchOpen = false
	self._RecordingKeybind = nil
	self.SelectedTab = nil
	self.ReducedMotion = props.ReducedMotion == true
	self.Draggable = props.Draggable ~= false
	self.Resizable = props.Resizable ~= false
	self.DockEnabled = props.Dock ~= false
	self.DockVisible = false
	self.Key = props.Key or library.Key
	self._KeyConfig = ResolveKeyConfig(library, props)
	self._GatePending = false
	self._OwnedKeySystem = nil

	local viewport = Services.Viewport()
	local compactProp = Pick(props, "Compact", "SidebarOnlyIcon", false)
	local responsive = props.Responsive ~= false
	self.Compact = compactProp == true or (responsive and viewport.X < 760)
	self.SidebarWidth = self.Compact and 72 or (props.SidebarWidth or 196)
	self.Radius = props.Radius or 24
	self.MinSize = props.MinSize or Vector2.new(self.Compact and 480 or 560, self.Compact and 380 or 400)
	self.MaxSize = props.MaxSize or Vector2.new(1500, 1000)
	local defaultSize = self.Compact and Vector2.new(600, 480) or Vector2.new(720, 500)
	self.Size = props.Size or defaultSize
	self.MinSize = Vector2.new(math.min(self.MinSize.X, self.Size.X), math.min(self.MinSize.Y, self.Size.Y))

	self.ProfileWidth = props.ProfileWidth or 224
	self.ProfileGap = props.ProfileGap or 12
	local userProps = Pick(props, "User", "Profile", nil)
	local userEnabled = true
	local anonymous = false
	local userOnClick = nil
	if userProps == false then
		userEnabled = false
	elseif typeof(userProps) == "table" then
		userEnabled = userProps.Enabled ~= false
		anonymous = userProps.Anonymous == true
		userOnClick = userProps.OnClick
	end
	if not Services.LocalPlayer then
		userEnabled = false
	end
	if self.Compact or Pick(props, "ProfilePanel", "profilePanel", true) == false then
		userEnabled = false
	end
	self.ProfileEnabled = userEnabled
	self.ProfileLeft = userEnabled and (self.ProfileWidth + self.ProfileGap) or 0
	self._ProfileAnonymous = anonymous
	self._ProfileOnClick = userOnClick

	local scaleOverride = props.Scale
	self._ScaleOverride = scaleOverride
	function self:_ComputeScale()
		if Util.IsFinite(scaleOverride) then
			return Util.Clamp(scaleOverride, 0.35, 1.3)
		end
		local vp = Services.Viewport()
		local fitX = (vp.X - 24) / (self.Size.X + self.ProfileLeft)
		local fitY = (vp.Y - 24) / self.Size.Y
		return Util.Clamp(math.min(fitX, fitY, 1.08), 0.4, 1.08)
	end
	self.Scale = self:_ComputeScale()
	self.Offset = Vector2.new(self.ProfileLeft * self.Scale / 2, 0)

	if props.Theme then
		Theme:SetTheme(props.Theme)
	end
	local accent = props.Accent or props.AccentColor
	if accent then
		Theme:SetAccent(accent)
	end
	if props.Haptics ~= nil then
		Haptic.SetEnabled(props.Haptics == true)
	end

	local screenGui = Primitives.Create("ScreenGui", {
		Name = "FlintUI_" .. string.sub(self.Index, 1, 8),
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 2000 + #library.Windows * 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = true,
	})
	if library and library.TagScreenGui then
		library:TagScreenGui(screenGui)
	end
	Services.Protect(screenGui)
	screenGui.Parent = props.Parent or Services.Container
	self.ScreenGui = screenGui
	self.Tooltip = Tooltip.new(screenGui)
	Haptic.SetContainer(screenGui)

	local holder = Primitives.Create("Frame", {
		Name = "Holder",
		Parent = screenGui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, self.Offset.X, 0.5, self.Offset.Y),
		Size = UDim2.fromOffset(self.Size.X * self.Scale, self.Size.Y * self.Scale),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = false,
		ZIndex = 10,
	})
	self.Holder = holder
	local stage = Primitives.Create("Frame", {
		Name = "Stage",
		Parent = holder,
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		Position = UDim2.fromScale(0, 0),
		AnchorPoint = Vector2.new(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
	})
	local stageScale = Primitives.Create("UIScale", {
		Parent = stage,
		Scale = self.Scale,
	})
	self.Stage = stage
	self.StageScale = stageScale

	local blurBackdrop = nil
	local blurObject = nil
	if Capabilities.UIBlur and props.GlassBlur ~= false and props.Blur ~= false then
		blurBackdrop = Primitives.Create("Frame", {
			Name = "BlurBackdrop",
			Parent = stage,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 0,
			Active = false,
		})
		Primitives.Corner(blurBackdrop, self.Radius)
		local ok, blur = pcall(Instance.new, "UIBlur")
		if ok and blur then
			local configured = pcall(function()
				blur.Strength = "Heavy"
				blur.Color = Color3.new(1, 1, 1)
				blur.Transparency = 1
				blur.Parent = blurBackdrop
			end)
			if configured then
				blurObject = blur
			end
		end
	end
	self.BlurBackdrop = blurBackdrop
	self.BlurObject = blurObject

	local shell = Primitives.Create(Capabilities.CanvasGroup and "CanvasGroup" or "Frame", {
		Name = "Shell",
		Parent = stage,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
		GroupTransparency = Capabilities.CanvasGroup and 1 or nil,
	})
	local shellScale = Primitives.Create("UIScale", {
		Parent = shell,
		Scale = 0.95,
	})
	self.Shell = shell
	self.ShellScale = shellScale

	local shadowFallback = nil
	if not Capabilities.UIShadow then
		shadowFallback = Primitives.Create("Frame", {
			Name = "ShadowFallback",
			Parent = shell,
			Position = UDim2.new(0, 0, 0, 10),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.72,
			BorderSizePixel = 0,
			ZIndex = 1,
			Active = false,
		})
		Primitives.Corner(shadowFallback, self.Radius)
	end
	self.ShadowFallback = shadowFallback

	local base = Primitives.Create("Frame", {
		Name = "Base",
		Parent = shell,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 2,
	})
	Primitives.Corner(base, self.Radius)
	Primitives.GradientFill(base, "BackdropTop", "BackdropBottom", 125, "Backdrop")
	Primitives.Shadow(base, "Shadow", 58, 22, -20, -16, 0.12)
	self.Base = base

	local function AddBaseGlow(name, token, rotation, keypoints)
		local glow = Primitives.Create("Frame", {
			Name = name,
			Parent = base,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 1,
		})
		Primitives.Corner(glow, self.Radius)
		local gradient = Primitives.Create("UIGradient", {
			Parent = glow,
		})
		Theme:BindGlow(gradient, token, rotation, keypoints)
		return glow
	end
	self._BlobTweens = {}
	AddBaseGlow("GlowAccent", "Accent", 35, {
		{ 0, 0.80 },
		{ 0.42, 0.94 },
		{ 1, 1 },
	})
	AddBaseGlow("GlowAccent2", "Accent2", 215, {
		{ 0, 0.88 },
		{ 0.40, 0.97 },
		{ 1, 1 },
	})
	Primitives.AddSheen(base, self.Radius, 0.92, 2)
	Primitives.TopHighlight(base, 64, 0.52, 3)

	local rim = Primitives.Create("Frame", {
		Name = "Rim",
		Parent = shell,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 80,
	})
	Primitives.Corner(rim, self.Radius)
	Primitives.Stroke(rim, "GlassHighlight", 1.2, 0)
	local edge = Primitives.Create("Frame", {
		Name = "Edge",
		Parent = rim,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 81,
	})
	Primitives.Corner(edge, math.max(self.Radius - 1, 0))
	Primitives.Stroke(edge, "GlassEdge", 1, 0.78)

	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = shell,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
	})
	self.Content = content

	local titlebar = Primitives.Create("Frame", {
		Name = "Titlebar",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 54),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
	})
	self.Titlebar = titlebar

	local traffic = Primitives.Create("Frame", {
		Name = "TrafficLights",
		Parent = titlebar,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 18, 0.5, 0),
		Size = UDim2.fromOffset(62, 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 13,
	})
	local trafficDefs = {
		{
			token = "MacRed",
			glyph = "×",
			action = function()
				self:Close()
			end,
		},
		{
			token = "MacYellow",
			glyph = "−",
			action = function()
				self:Close()
			end,
		},
		{
			token = "MacGreen",
			glyph = "+",
			action = function()
				self:ToggleMaximize()
			end,
		},
	}
	for index, def in trafficDefs do
		local light = Primitives.Create("TextButton", {
			Name = def.token,
			Parent = traffic,
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.fromOffset((index - 1) * 20, 2),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Text = def.glyph,
			FontFace = Fonts.Get("Bold"),
			TextSize = 10,
			TextColor3 = Color3.fromRGB(45, 32, 22),
			TextTransparency = 1,
			AutoButtonColor = false,
			ZIndex = 14,
		})
		Primitives.Corner(light, 999)
		Primitives.Stroke(light, "GlassEdge", 0.6, 0.72)
		Theme:Bind(light, "BackgroundColor3", def.token)
		light.MouseEnter:Connect(function()
			Anim.Tween(light, 0.12, {
				TextTransparency = 0.15,
			})
		end)
		light.MouseLeave:Connect(function()
			Anim.Tween(light, 0.12, {
				TextTransparency = 1,
			})
		end)
		light.Activated:Connect(function()
			Haptic.Click()
			def.action()
		end)
	end

	local titleGroup = Primitives.Create("Frame", {
		Name = "TitleGroup",
		Parent = titlebar,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = self.Compact and UDim2.fromOffset(140, 24) or UDim2.new(0, 0, 0, 26),
		AutomaticSize = self.Compact and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
	})
	Primitives.Create("UIListLayout", {
		Parent = titleGroup,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
	})
	local titleIcon = Icon.Create({
		Parent = titleGroup,
		Icon = self.Icon,
		Size = 18,
		Color = self.IconColor,
		LayoutOrder = 1,
		Name = "TitleIcon",
	})
	self.TitleIcon = titleIcon
	local titleLabel = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = titleGroup,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = self.Compact and UDim2.new(1, -26, 1, 0) or UDim2.new(0, 0, 1, 0),
		AutomaticSize = self.Compact and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		Text = self.Title,
		TextSize = 14,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 2,
		ZIndex = 12,
	})
	Theme:Bind(titleLabel, "TextColor3", "Text")
	self.TitleLabel = titleLabel
	local subtitleLabel = nil
	if not self.Compact and self.Subtitle and self.Subtitle ~= "" then
		subtitleLabel = Primitives.Create("TextLabel", {
			Name = "Subtitle",
			Parent = titleGroup,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = tostring(self.Subtitle),
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			LayoutOrder = 3,
			ZIndex = 12,
		})
		Theme:Bind(subtitleLabel, "TextColor3", "TextMuted")
	end
	self.SubtitleLabel = subtitleLabel

	local rightActions = Primitives.Create("Frame", {
		Name = "Actions",
		Parent = titlebar,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.new(0, 0, 0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 13,
	})
	Primitives.Create("UIListLayout", {
		Parent = rightActions,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
	})
	local tagsFrame = Primitives.Create("Frame", {
		Name = "Tags",
		Parent = rightActions,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 14,
	})
	Primitives.Create("UIListLayout", {
		Parent = tagsFrame,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
	})
	self.TagsFrame = tagsFrame

	local themeButton = nil
	if Pick(props, "ShowSearch", "Search", true) ~= false then
		local searchButton = Primitives.IconButton({
			Parent = rightActions,
			Icon = "lucide:search",
			Size = 28,
			IconSize = 15,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextSecondary",
			HoverFill = "CardHover",
			HoverStroke = "CardBorderHover",
			HoverColor = "Text",
			LayoutOrder = 2,
			Name = "Search",
			OnClick = function()
				self:OpenSearch()
			end,
		})
		searchButton.Instance.ZIndex = 14
		self.SearchButton = searchButton
	end
	if Pick(props, "ShowThemeToggle", "ThemeToggle", true) ~= false then
		themeButton = Primitives.IconButton({
			Parent = rightActions,
			Icon = "lucide:sun",
			Size = 28,
			IconSize = 15,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextSecondary",
			HoverFill = "CardHover",
			HoverStroke = "CardBorderHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			Name = "Theme",
			OnClick = function()
				Theme:ToggleTheme()
			end,
		})
		themeButton.Instance.ZIndex = 14
		self.ThemeButton = themeButton
	end
	local function SyncThemeIcon()
		if not themeButton then
			return
		end
		local isLight = string.find(string.lower(Theme.Current), "light", 1, true) ~= nil
		themeButton:SetIcon(isLight and "lucide:moon" or "lucide:sun")
	end
	SyncThemeIcon()
	self:_Track(Theme.OnChange:Connect(SyncThemeIcon))

	local dragArea = Primitives.Create("Frame", {
		Name = "DragArea",
		Parent = titlebar,
		Position = UDim2.new(0, 92, 0, 0),
		Size = UDim2.new(1, -(92 + (self.Compact and 74 or 138)), 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 8,
	})
	self.DragArea = dragArea

	local sidebar = Primitives.Create("Frame", {
		Name = "Sidebar",
		Parent = content,
		Position = UDim2.new(0, 0, 0, 54),
		Size = UDim2.new(0, self.SidebarWidth, 1, -54 - 12),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 11,
	})
	self.Sidebar = sidebar

	self.User = {
		Enabled = self.ProfileEnabled,
		Anonymous = self._ProfileAnonymous,
		OnClick = self._ProfileOnClick,
	}

	local tabScroll = Primitives.Create("ScrollingFrame", {
		Name = "Tabs",
		Parent = sidebar,
		Position = UDim2.new(0, 0, 0, 6),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 11,
	})
	Primitives.Create("UIPadding", {
		Parent = tabScroll,
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	})
	Primitives.Create("UIListLayout", {
		Parent = tabScroll,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 4),
	})
	self.TabScroll = tabScroll

	local showFooter = Pick(props, "ShowFooter", "Footer", true) ~= false
	local footerHeight = showFooter and 26 or 0
	local panel = Primitives.Create("Frame", {
		Name = "Panel",
		Parent = content,
		Position = UDim2.new(0, self.SidebarWidth, 0, 54),
		Size = UDim2.new(1, -self.SidebarWidth - 12, 1, -54 - 12 - (showFooter and footerHeight + 6 or 0)),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 10,
	})
	Primitives.Corner(panel, 20)
	Primitives.GradientFill(panel, "PanelTop", "PanelBottom", 125, "Panel")
	Primitives.Stroke(panel, "CardBorder", 1, 0)
	Primitives.AddSheen(panel, 20, 0.92, 11)
	Primitives.TopHighlight(panel, 48, 0.52, 12)
	self.Panel = panel
	local pages = Primitives.Create("Frame", {
		Name = "Pages",
		Parent = panel,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
	})
	self.Pages = pages

	if showFooter then
		local footer = Primitives.Create("Frame", {
			Name = "StatusFooter",
			Parent = content,
			Position = UDim2.new(0, self.SidebarWidth, 1, -footerHeight - 10),
			Size = UDim2.new(1, -self.SidebarWidth - 12, 0, footerHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 12,
		})
		local statusLeft = Primitives.Create("Frame", {
			Name = "Left",
			Parent = footer,
			Size = UDim2.new(0.6, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
		Primitives.Create("UIListLayout", {
			Parent = statusLeft,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
		})
		local statusDot = Primitives.Create("Frame", {
			Name = "Dot",
			Parent = statusLeft,
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		Primitives.Corner(statusDot, 999)
		Theme:Bind(statusDot, "BackgroundColor3", "Success")
		local footerText = Primitives.Create("TextLabel", {
			Name = "StatusText",
			Parent = statusLeft,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = "FlintUI v" .. tostring(library.Version or "1.2.0"),
			TextSize = 11,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
		})
		Theme:Bind(footerText, "TextColor3", "TextMuted")
		self.FooterLabel = footerText

		local toggleKeyHint = props.ToggleKey
		if toggleKeyHint == nil then
			toggleKeyHint = Enum.KeyCode.RightShift
		end
		if toggleKeyHint ~= false then
			local keyPill = Primitives.Pill({
				Parent = footer,
				Text = Util.KeyName(Util.NormalizeKey(toggleKeyHint)) .. " to toggle",
				Fill = "Card",
				Stroke = "CardBorder",
				TextColor = "TextMuted",
				Height = 20,
				TextSize = 10,
				PaddingX = 8,
				ZIndex = 13,
			})
			keyPill.Instance.AnchorPoint = Vector2.new(1, 0.5)
			keyPill.Instance.Position = UDim2.new(1, -2, 0.5, 0)
			self.FooterKeyPill = keyPill
		end
		self.StatusFooter = footer
	end
	self:_BuildProfilePanel()

	local dock = Primitives.Create("TextButton", {
		Name = "Dock",
		Parent = screenGui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.new(0, 0, 0, 46),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 200,
	})
	Primitives.Corner(dock, 999)
	Theme:Bind(dock, "BackgroundColor3", "Dock")
	Primitives.Stroke(dock, "GlassHighlight", 1.2, 0)
	Primitives.Shadow(dock, "Shadow", 28, 10, -8, -8, 0.35)
	local dockScale = Primitives.Create("UIScale", {
		Parent = dock,
		Scale = Util.Clamp(self.Scale, 0.82, 1.05),
	})
	Primitives.Create("UIPadding", {
		Parent = dock,
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 18),
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = dock,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 9),
	})
	local dockIcon = Icon.Create({
		Parent = dock,
		Icon = self.Icon,
		Size = 18,
		Color = "Accent",
		LayoutOrder = 1,
	})
	dockIcon.Instance.ZIndex = 203
	local dockTitle = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = dock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = self.Title,
		TextSize = 14,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
		ZIndex = 203,
	})
	Theme:Bind(dockTitle, "TextColor3", "Text")
	local dockHint = Primitives.Create("TextLabel", {
		Name = "Hint",
		Parent = dock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "Click to open",
		TextSize = 12,
		FontFace = Fonts.Get("Regular"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 3,
		ZIndex = 203,
	})
	Theme:Bind(dockHint, "TextColor3", "TextMuted")
	dock.MouseEnter:Connect(function()
		Anim.Scale(dockScale, Util.Clamp(self.Scale, 0.82, 1.05) * 1.05, 0.18)
	end)
	dock.MouseLeave:Connect(function()
		Anim.Scale(dockScale, Util.Clamp(self.Scale, 0.82, 1.05), 0.18)
	end)
	dock.Activated:Connect(function()
		Haptic.Click()
		self:Open()
	end)
	self.Dock = dock
	self.DockScale = dockScale
	self.DockIcon = dockIcon
	self.DockTitle = dockTitle

	local resizeHandle = Primitives.Create("Frame", {
		Name = "ResizeHandle",
		Parent = stage,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(26, 26),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		Visible = self.Resizable,
		ZIndex = 90,
	})
	local grip = Icon.Create({
		Parent = resizeHandle,
		Icon = "lucide:move-diagonal",
		Size = 14,
		Color = "TextMuted",
	})
	grip.Instance.AnchorPoint = Vector2.new(1, 1)
	grip.Instance.Position = UDim2.new(1, -5, 1, -5)
	self.ResizeHandle = resizeHandle
	self.ResizeGrip = grip

	self.Flags = setmetatable({}, {
		__index = function(_, flag)
			local element = self._Registry[flag]
			return element and element.Value
		end,
		__newindex = function(_, flag, value)
			local element = self._Registry[flag]
			if element and element.Set then
				element:Set(value)
			else
				warn("[FlintUI] No control is registered with flag '" .. tostring(flag) .. "'")
			end
		end,
		__iter = function()
			local flag
			return function()
				local element
				flag, element = next(self._Registry, flag)
				if flag then
					return flag, element.Value
				end
				return nil
			end
		end,
	})

	Config.Init(self, Pick(props, "Config", "configuration", nil) or {})
	if self.Config.AutoLoad then
		Config.Read(self)
	end

	self:_WireDrag(dragArea)
	self:_WireResize(resizeHandle)
	self:_WireGlobalInput(props)
	self:_WireViewport()

	table.insert(library.Windows, self)
	library:FocusWindow(self)
	self:_Track(library.KeyChanged:Connect(function(key)
		self:_SetProfileKey(key)
	end))
	if self._KeyConfig and not library.KeySystemUnlocked then
		self:_StartKeyGate(self._KeyConfig)
	end
	if not self._GatePending and Pick(props, "Opened", "AutoOpen", true) ~= false then
		task.defer(function()
			if not self.Destroyed and not self.Opened then
				self:Open()
			end
		end)
	end
	return self
end

function Window:_ProfileInfoCard(parent, options)
	local card = Primitives.Create("Frame", {
		Name = "Profile_" .. tostring(options.Label),
		Parent = parent,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = options.LayoutOrder,
		ZIndex = 6,
	})
	Primitives.Corner(card, 12)
	Theme:Bind(card, "BackgroundColor3", "Card", 0.02)
	Primitives.Stroke(card, "CardBorder", 1, 0.02)
	Primitives.Create("UIPadding", {
		Parent = card,
		PaddingTop = UDim.new(0, 9),
		PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 9),
		PaddingRight = UDim.new(0, 9),
	})
	Primitives.Create("UIListLayout", {
		Parent = card,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 9),
	})
	local badge = Primitives.Create("Frame", {
		Name = "IconBadge",
		Parent = card,
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 7,
	})
	Primitives.Corner(badge, 8)
	Theme:Bind(badge, "BackgroundColor3", "AccentSoft", 0.02)
	local icon = Icon.Create({
		Parent = badge,
		Icon = options.Icon,
		Size = 14,
		Color = "Accent",
		Name = "Icon",
	})
	icon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	icon.Instance.ZIndex = 8
	local textBlock = Primitives.Create("Frame", {
		Name = "Text",
		Parent = card,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -80, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 7,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = textBlock,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Primitives.Create("UIListLayout", {
		Parent = textBlock,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 1),
	})
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = textBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = string.upper(tostring(options.Label)),
		TextSize = 10,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 7,
	})
	Theme:Bind(label, "TextColor3", "TextMuted")
	local valueLabel = Primitives.Create("TextLabel", {
		Name = "Value",
		Parent = textBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(options.Value or ""),
		TextSize = options.Code and 11 or 12,
		FontFace = options.Code and Fonts.Code() or Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 7,
	})
	Theme:Bind(valueLabel, "TextColor3", options.ValueColor or "Text")
	local currentValue = tostring(options.Value or "")
	local copyButton = nil
	if options.Copyable ~= false then
		copyButton = Primitives.IconButton({
			Parent = card,
			Icon = "lucide:copy",
			Size = 24,
			IconSize = 13,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverStroke = "CardBorderHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			Name = "Copy",
			ZIndex = 7,
		})
		copyButton.Instance.Activated:Connect(function()
			if currentValue == "" or currentValue == "Hidden" or currentValue == "Unavailable" then
				return
			end
			if Filesystem.SetClipboard(currentValue) then
				Haptic.Click()
				copyButton:SetIcon("lucide:check")
				copyButton:SetColor("Success", "Success")
				task.delay(1.2, function()
					if copyButton.Instance and copyButton.Instance.Parent then
						copyButton:SetIcon("lucide:copy")
						copyButton:SetColor("TextMuted", "Text")
					end
				end)
			end
		end)
	end
	local handle = {
		Instance = card,
		ValueLabel = valueLabel,
		CopyButton = copyButton,
	}
	function handle:SetValue(value)
		currentValue = tostring(value or "")
		valueLabel.Text = currentValue
		return self
	end
	return handle
end

function Window:_LoadProfileAvatar()
	local player = Services.LocalPlayer
	local image = self.ProfileAvatarImage
	local fallback = self.ProfileAvatarFallback
	if not player or not image then
		return
	end
	if self.User and self.User.Anonymous then
		image.Visible = false
		fallback.Instance.Visible = true
		return
	end
	task.spawn(function()
		local ok, content = pcall(function()
			return Services.Players:GetUserThumbnailAsync(
				player.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size420x420
			)
		end)
		if self.Destroyed or not image.Parent then
			return
		end
		if self.User and self.User.Anonymous then
			image.Visible = false
			fallback.Instance.Visible = true
			return
		end
		if ok and typeof(content) == "string" and content ~= "" then
			image.Image = content
			image.Visible = true
			fallback.Instance.Visible = false
		else
			image.Visible = false
			fallback.Instance.Visible = true
		end
	end)
end

function Window:_RefreshProfile()
	local player = Services.LocalPlayer
	if not player or not self.ProfilePanel then
		return
	end
	local anon = self.User and self.User.Anonymous == true
	self.ProfileNameLabel.Text = anon and "Anonymous" or player.DisplayName
	self.ProfileHandleLabel.Text = anon and "@anonymous" or ("@" .. player.Name)
	self.ProfileUserIdCard:SetValue(anon and "Hidden" or tostring(player.UserId))
	self.ProfileHwidCard:SetValue(anon and "Hidden" or Util.GetHWID())
	local key = self.Key
	local showKey = not anon and typeof(key) == "string" and key ~= ""
	self.ProfileKeyCard.Instance.Visible = showKey
	if showKey then
		self.ProfileKeyCard:SetValue(key)
	end
	self:_LoadProfileAvatar()
end

function Window:_SetProfileKey(key)
	self.Key = key
	if self.ProfilePanel then
		self:_RefreshProfile()
	end
end

function Window:_OnKeyUnlocked(key)
	self._GatePending = false
	self:_SetProfileKey(key or self.Library.Key or self.Key)
	if not self.Destroyed then
		self:Open()
	end
end

function Window:_StartKeyGate(config)
	if self.Destroyed or not config then
		return
	end
	local cfg = table.clone(config)
	if cfg.CanClose == nil then
		cfg.CanClose = false
	end
	self._GatePending = true
	local keySystem = self.Library._GateKeySystem
	if not keySystem or keySystem.Destroyed or (keySystem.Closed and not keySystem.Unlocked) then
		keySystem = self.Library:KeySystem(cfg)
		self.Library._GateKeySystem = keySystem
	end
	self._OwnedKeySystem = keySystem
	if keySystem.Unlocked then
		self:_OnKeyUnlocked(keySystem.Key or self.Library.Key or "")
		return
	end
	self:_Track(keySystem.UnlockedSignal:Connect(function(key)
		if key ~= nil then
			self:_OnKeyUnlocked(key)
		end
	end))
end

function Window:_BuildProfilePanel()
	if not self.ProfileEnabled then
		return
	end
	local player = Services.LocalPlayer
	if not player then
		return
	end
	local windowSelf = self
	local width = self.ProfileWidth
	local radius = self.Radius
	local useCanvas = Capabilities.CanvasGroup
	local panel = Primitives.Create(useCanvas and "CanvasGroup" or "Frame", {
		Name = "ProfilePanel",
		Parent = self.Stage,
		Position = UDim2.new(0, -(width + self.ProfileGap), 0, 0),
		Size = UDim2.new(0, width, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Visible = true,
		ZIndex = 3,
		GroupTransparency = 0,
	})
	Primitives.Corner(panel, radius)
	Primitives.AddGradientBackground(panel, radius, "PanelTop", "PanelBottom", 125, "Panel", 0)
	Primitives.Stroke(panel, "CardBorder", 1, 0)
	Primitives.Shadow(panel, "Shadow", 46, 18, -12, -12, 0.16)
	local glow = Primitives.Create("Frame", {
		Name = "ProfileGlow",
		Parent = panel,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	})
	Primitives.Corner(glow, radius)
	local glowGradient = Primitives.Create("UIGradient", {
		Parent = glow,
	})
	Theme:BindGlow(glowGradient, "Accent", 35, {
		{ 0, 0.86 },
		{ 0.45, 0.96 },
		{ 1, 1 },
	})
	Primitives.AddSheen(panel, radius, 0.92, 2)
	Primitives.TopHighlight(panel, 44, 0.58, 3)
	local profileScale = Primitives.Create("UIScale", {
		Parent = panel,
		Scale = 0.95,
	})
	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "ProfileScroll",
		Parent = panel,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 5,
	})
	Primitives.Create("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, 16),
		PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = scroll,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 11),
	})

	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = scroll,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 6,
	})
	local headerLabel = Primitives.Create("TextLabel", {
		Name = "Heading",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -62, 1, 0),
		Text = "ACCOUNT",
		TextSize = 10,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 6,
	})
	Theme:Bind(headerLabel, "TextColor3", "TextMuted")
	local status = Primitives.Create("Frame", {
		Name = "Status",
		Parent = header,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	Primitives.Corner(status, 999)
	Theme:Bind(status, "BackgroundColor3", "SuccessSoft", 0.02)
	Primitives.Create("UIPadding", {
		Parent = status,
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	})
	Primitives.Create("UIListLayout", {
		Parent = status,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
	})
	local dot = Primitives.Create("Frame", {
		Name = "Dot",
		Parent = status,
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 7,
	})
	Primitives.Corner(dot, 999)
	Theme:Bind(dot, "BackgroundColor3", "Success")
	local statusLabel = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = status,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "Online",
		TextSize = 10,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		LayoutOrder = 2,
		ZIndex = 7,
	})
	Theme:Bind(statusLabel, "TextColor3", "Success")

	local avatarWrap = Primitives.Create("Frame", {
		Name = "Avatar",
		Parent = scroll,
		Size = UDim2.fromOffset(84, 84),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = 2,
		ZIndex = 6,
	})
	Primitives.Corner(avatarWrap, 999)
	Theme:Bind(avatarWrap, "BackgroundColor3", "AccentSoft", 0.04)
	Primitives.Stroke(avatarWrap, "AccentBorder", 1.5, 0.1)
	Primitives.Shadow(avatarWrap, "Accent", 22, 4, 0, 0, 0.45)
	local avatarClip = Primitives.Create("Frame", {
		Name = "AvatarClip",
		Parent = avatarWrap,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(74, 74),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 7,
	})
	Primitives.Corner(avatarClip, 999)
	local avatarImage = Primitives.Create("ImageLabel", {
		Name = "Image",
		Parent = avatarClip,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScaleType = Enum.ScaleType.Crop,
		Visible = false,
		ZIndex = 7,
	})
	Primitives.Corner(avatarImage, 999)
	local avatarFallback = Icon.Create({
		Parent = avatarWrap,
		Icon = "lucide:user",
		Size = 32,
		Color = "Accent",
		Name = "AvatarFallback",
	})
	avatarFallback.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	avatarFallback.Instance.Position = UDim2.fromScale(0.5, 0.5)
	avatarFallback.Instance.ZIndex = 7
	if typeof(self._ProfileOnClick) == "function" then
		local avatarHit = Primitives.Create("TextButton", {
			Name = "Hitbox",
			Parent = avatarWrap,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 9,
		})
		avatarHit.Activated:Connect(function()
			Haptic.Click()
			Util.SafeCall("Profile.OnClick", self._ProfileOnClick)
		end)
	end
	local nameLabel = Primitives.Create("TextLabel", {
		Name = "DisplayName",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = player.DisplayName,
		TextSize = 19,
		FontFace = Fonts.Get("Bold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		LayoutOrder = 3,
		ZIndex = 6,
	})
	Theme:Bind(nameLabel, "TextColor3", "Text")
	local handleLabel = Primitives.Create("TextLabel", {
		Name = "Username",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "@" .. player.Name,
		TextSize = 12,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		LayoutOrder = 4,
		ZIndex = 6,
	})
	Theme:Bind(handleLabel, "TextColor3", "TextMuted")
	local divider = Primitives.Create("Frame", {
		Name = "Divider",
		Parent = scroll,
		Size = UDim2.new(1, -8, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 5,
		ZIndex = 6,
	})
	Theme:Bind(divider, "BackgroundColor3", "Separator")

	self.ProfilePanel = panel
	self.ProfileScroll = scroll
	self.ProfileScale = profileScale
	self.ProfileAvatarImage = avatarImage
	self.ProfileAvatarFallback = avatarFallback
	self.ProfileNameLabel = nameLabel
	self.ProfileHandleLabel = handleLabel
	self.ProfileUserIdCard = self:_ProfileInfoCard(scroll, {
		Icon = "lucide:id-card",
		Label = "User ID",
		Value = tostring(player.UserId),
		LayoutOrder = 6,
	})
	self.ProfileHwidCard = self:_ProfileInfoCard(scroll, {
		Icon = "lucide:fingerprint",
		Label = "HWID",
		Value = Util.GetHWID(),
		Code = true,
		LayoutOrder = 7,
	})
	self.ProfileKeyCard = self:_ProfileInfoCard(scroll, {
		Icon = "lucide:key-round",
		Label = "License Key",
		Value = "",
		Code = true,
		LayoutOrder = 8,
	})
	self.ProfileKeyCard.Instance.Visible = false
	local footer = Primitives.Create("TextLabel", {
		Name = "Footer",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "FlintUI Profile",
		TextSize = 10,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 9,
		ZIndex = 6,
	})
	Theme:Bind(footer, "TextColor3", "TextMuted")

	function self.User:SetEnabled(enabled)
		enabled = enabled == true and windowSelf.ProfilePanel ~= nil
		self.Enabled = enabled
		windowSelf.ProfileEnabled = enabled
		windowSelf.ProfileLeft = enabled and (windowSelf.ProfileWidth + windowSelf.ProfileGap) or 0
		if windowSelf.ProfilePanel then
			windowSelf.ProfilePanel.Visible = enabled
			windowSelf.ProfilePanel.GroupTransparency = 0
			if enabled then
				windowSelf.ProfileScale.Scale = 1
			end
		end
		if windowSelf._ClampOffset then
			windowSelf:_ClampOffset()
		end
		return self
	end
	function self.User:SetAnonymous(value)
		value = value == true
		self.Anonymous = value
		windowSelf:_RefreshProfile()
		return self
	end
	local customRowOrder = 20
	function self.User:AddRow(options)
		options = options or {}
		customRowOrder += 1
		return windowSelf:_ProfileInfoCard(scroll, {
			Icon = options.Icon or "lucide:info",
			Label = options.Label or "Info",
			Value = tostring(options.Value or ""),
			Code = options.Code == true,
			Copyable = options.Copyable ~= false,
			ValueColor = options.ValueColor,
			LayoutOrder = customRowOrder,
		})
	end
	self:_RefreshProfile()
end

function Window:_Track(connection)
	if connection and connection.Disconnect then
		self._Connections[#self._Connections + 1] = connection
	end
	return connection
end

function Window:_ComputeMaxScreenSize()
	local vp = Services.Viewport()
	local minW = self.MinSize.X * self.Scale
	local minH = self.MinSize.Y * self.Scale
	local reserve = (self.ProfileEnabled and not self.Maximized) and self.ProfileLeft or 0
	local maxW = math.max(minW, math.min(self.MaxSize.X * self.Scale, vp.X - 24 - reserve * self.Scale))
	local maxH = math.max(minH, math.min(self.MaxSize.Y * self.Scale, vp.Y - 24))
	return Vector2.new(maxW, maxH)
end

function Window:_ClampOffset()
	local vp = Services.Viewport()
	local reserve = (self.ProfilePanel and self.ProfilePanel.Visible and not self.Maximized) and self.ProfileLeft or 0
	local halfW = (self.Holder.Size.X.Offset + reserve * self.Scale) / 2
	local halfH = self.Holder.Size.Y.Offset / 2
	local centerX = vp.X / 2
	local centerY = vp.Y / 2
	local margin = 10
	local sideShift = reserve * self.Scale / 2
	local minX = margin - centerX + halfW + sideShift
	local maxX = vp.X - margin - centerX + halfW + sideShift
	local minY = margin - centerY + halfH
	local maxY = vp.Y - margin - centerY + halfH
	if minX > maxX then
		minX, maxX = 0, 0
	end
	if minY > maxY then
		minY, maxY = 0, 0
	end
	self.Offset = Vector2.new(Util.Clamp(self.Offset.X, minX, maxX), Util.Clamp(self.Offset.Y, minY, maxY))
	if self.Holder then
		self.Holder.Position = UDim2.new(0.5, self.Offset.X, 0.5, self.Offset.Y)
	end
end

function Window:_ApplyScreenSize(screenWidth, screenHeight)
	screenWidth = math.max(screenWidth, 160)
	screenHeight = math.max(screenHeight, 120)
	self.Holder.Size = UDim2.fromOffset(screenWidth, screenHeight)
	self.Stage.Size = UDim2.fromOffset(screenWidth / self.Scale, screenHeight / self.Scale)
	self.Size = Vector2.new(screenWidth / self.Scale, screenHeight / self.Scale)
end

function Window:SetSize(size)
	if typeof(size) ~= "Vector2" then
		return self
	end
	local screenW = Util.Clamp(size.X * self.Scale, self.MinSize.X * self.Scale, self:_ComputeMaxScreenSize().X)
	local screenH = Util.Clamp(size.Y * self.Scale, self.MinSize.Y * self.Scale, self:_ComputeMaxScreenSize().Y)
	self:_ApplyScreenSize(screenW, screenH)
	self.Maximized = false
	if self.ProfilePanel and self.ProfileEnabled then
		self.ProfilePanel.Visible = true
		self.ProfilePanel.GroupTransparency = 0
		self.ProfileScale.Scale = 1
	end
	self:_ClampOffset()
	return self
end

function Window:_WireDrag(dragArea)
	local drag = Pointer.Bind({
		Target = dragArea,
		CanStart = function()
			return self.Draggable and not self.Maximized and not self.Destroyed
		end,
		Start = function(_, cursor)
			self._DragStartCursor = cursor
			self._DragStartOffset = self.Offset
			self._DragMoved = false
		end,
		Move = function(cursor)
			if not self._DragStartCursor then
				return
			end
			local delta = cursor - self._DragStartCursor
			if delta.Magnitude > 3 then
				self._DragMoved = true
			end
			self.Offset = self._DragStartOffset + delta
			self:_ClampOffset()
		end,
		End = function()
			if self._DragMoved then
				self._DragStartCursor = nil
				return
			end
			self._DragStartCursor = nil
			local now = os.clock()
			if self._LastTitleClick and now - self._LastTitleClick < 0.34 then
				self._LastTitleClick = nil
				self:ToggleMaximize()
			else
				self._LastTitleClick = now
			end
		end,
	})
	self:_Track({
		Disconnect = function()
			drag.Disconnect()
		end,
	})
end

function Window:_WireResize(handle)
	local resize = Pointer.Bind({
		Target = handle,
		CanStart = function()
			return self.Resizable and not self.Maximized and not self.Destroyed
		end,
		Start = function(_, cursor)
			self._ResizeStartCursor = cursor
			self._ResizeStartSize = Vector2.new(self.Holder.Size.X.Offset, self.Holder.Size.Y.Offset)
			self._ResizeStartOffset = self.Offset
		end,
		Move = function(cursor)
			if not self._ResizeStartCursor then
				return
			end
			local delta = cursor - self._ResizeStartCursor
			local maxScreen = self:_ComputeMaxScreenSize()
			local newW = Util.Clamp(self._ResizeStartSize.X + delta.X, self.MinSize.X * self.Scale, maxScreen.X)
			local newH = Util.Clamp(self._ResizeStartSize.Y + delta.Y, self.MinSize.Y * self.Scale, maxScreen.Y)
			self:_ApplyScreenSize(newW, newH)
			self.Offset = self._ResizeStartOffset
				+ Vector2.new((newW - self._ResizeStartSize.X) / 2, (newH - self._ResizeStartSize.Y) / 2)
			self:_ClampOffset()
		end,
		End = function()
			self._ResizeStartCursor = nil
		end,
	})
	self:_Track({
		Disconnect = function()
			resize.Disconnect()
		end,
	})
end

function Window:_WireGlobalInput(props)
	local userInput = Services.UserInputService
	local toggleKey = props.ToggleKey
	if toggleKey == nil then
		toggleKey = Enum.KeyCode.RightShift
	end
	if toggleKey ~= false then
		toggleKey = Util.NormalizeKey(toggleKey)
	end
	self.ToggleKey = toggleKey ~= false and toggleKey or nil
	local escapeConnection = userInput.InputBegan:Connect(function(input, _processed)
		if self.Destroyed or input.KeyCode ~= Enum.KeyCode.Escape then
			return
		end
		if not self.Opened and not self._SearchOpen then
			return
		end
		if self._SearchOpen then
			self:CloseSearch()
			return
		end
		local top = self._DialogStack[#self._DialogStack]
		if top and top.Opened then
			top:Close()
		end
	end)
	self:_Track(escapeConnection)
	if self.ToggleKey then
		local toggleConnection = userInput.InputBegan:Connect(function(input, processed)
			if processed or self.Destroyed then
				return
			end
			if input.KeyCode ~= self.ToggleKey then
				return
			end
			if self._RecordingKeybind then
				return
			end
			local focused = userInput:GetFocusedTextBox()
			if focused then
				return
			end
			if self.Opened then
				self:Close()
			else
				self:Open()
			end
		end)
		self:_Track(toggleConnection)
	end
end

function Window:_WireViewport()
	local camera = Services.Workspace and Services.Workspace.CurrentCamera
	if camera then
		local connection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if self.Destroyed then
				return
			end
			if self.Maximized then
				local target =
					Vector2.new(math.max(Services.Viewport().X - 24, 320), math.max(Services.Viewport().Y - 24, 240))
				self.Offset = Vector2.new(0, 0)
				self.Holder.Position = UDim2.new(0.5, 0, 0.5, 0)
				self:_ApplyScreenSize(target.X, target.Y)
			else
				if not Util.IsFinite(self._ScaleOverride) then
					local newScale = self:_ComputeScale()
					if math.abs(newScale - self.Scale) > 0.01 then
						local baseSize = Vector2.new(self.Size.X, self.Size.Y)
						self.Scale = newScale
						if self.StageScale then
							self.StageScale.Scale = newScale
						end
						if self.DockScale then
							self.DockScale.Scale = Util.Clamp(newScale, 0.82, 1.05)
						end
						self.Holder.Size = UDim2.fromOffset(baseSize.X * newScale, baseSize.Y * newScale)
					end
				end
				self:_ClampOffset()
			end
		end)
		self:_Track(connection)
	end
end

function Window:_NextTabOrder()
	self._NextSidebarOrder += 10
	return self._NextSidebarOrder
end

function Window:_ResolveFlag(props, title, explicitFlag, saveProp)
	props = props or {}
	local flag = explicitFlag
	if flag == nil then
		flag = props.Flag
	end
	if flag == false then
		return nil
	end
	if flag == nil then
		if props.Save == false or props.ForgetState == true or saveProp == false then
			return nil
		end
		flag = Util.DeriveFlag(title)
	end
	return self:_UniqueFlag(tostring(flag))
end

function Window:_UniqueFlag(base)
	local candidate = base
	local index = 2
	while self._Registry[candidate] ~= nil do
		candidate = base .. "_" .. tostring(index)
		index += 1
	end
	return candidate
end

function Window:_RegisterControl(element, flag)
	if self.Destroyed or not element or not flag then
		return
	end
	if typeof(flag) ~= "string" or flag == "" then
		return
	end
	self._Registry[flag] = element
	element.Flag = flag
	if self._LoadedConfig and self._LoadedConfig[flag] ~= nil and not element._ConfigApplied then
		if self._ConfigApplied then
			task.defer(function()
				if self.Destroyed or element._ConfigApplied then
					return
				end
				local value = self._LoadedConfig[flag]
				local ok, decoded = pcall(element.Deserialize, element, value)
				if ok then
					element:Set(decoded)
				end
				element._ConfigApplied = true
			end)
		else
			task.defer(function()
				self:_ApplyLoadedConfig()
			end)
		end
	elseif not self._ConfigApplied then
		task.defer(function()
			self:_ApplyLoadedConfig()
		end)
	end
end

function Window:_ApplyLoadedConfig()
	if self._ConfigApplied or self.Destroyed then
		return
	end
	self._ConfigApplied = true
	if not self._LoadedConfig then
		return
	end
	Config.Apply(self, self._LoadedConfig)
end

function Window:_Persist(_element)
	if self._LoadingConfig or self.Destroyed then
		return
	end
	Config.ScheduleSave(self)
end

function Window:_CloseDropdowns(except)
	for dropdown in self._Dropdowns do
		if dropdown ~= except and dropdown._IsOpen then
			dropdown:_CloseMenu()
		end
	end
end

function Window:_FindKeybind(key, except)
	for _, element in self._Registry do
		if element ~= except and element.Kind == "Keybind" and element.Value == key then
			return element
		end
	end
	return nil
end

function Window:CreateTab(props)
	props = props or {}
	local tab = Tab.new(self, props)
	table.insert(self.Tabs, tab)
	if not self.SelectedTab and not tab.Locked and tab.Item.Visible then
		self:SelectTab(tab, true)
	end
	return tab
end

function Window:Tab(props)
	return self:CreateTab(props)
end

function Window:CreateSection(props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "RailSection_" .. tostring(props.Title or props.Name or "Section"),
		Parent = self.TabScroll,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = self:_NextTabOrder(),
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	if not self.Compact and props.Icon then
		Icon.Create({
			Parent = root,
			Icon = props.Icon,
			Size = 12,
			Color = "TextMuted",
			LayoutOrder = 1,
		})
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = root,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = string.upper(tostring(props.Title or props.Name or "Section")),
		TextSize = 10,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		LayoutOrder = 2,
		Visible = not self.Compact,
	})
	Theme:Bind(label, "TextColor3", "TextMuted")
	local handle = {
		Instance = root,
		Label = label,
	}
	function handle:SetTitle(title)
		self.Title = tostring(title)
		label.Text = string.upper(self.Title)
		return self
	end
	function handle:Remove()
		if root.Parent then
			root:Destroy()
		end
	end
	return handle
end

function Window:Tag(props)
	props = props or {}
	local pill = Primitives.Pill({
		Parent = self.TagsFrame,
		Text = props.Title or props.Text or "Tag",
		Icon = props.Icon,
		Fill = props.Fill or props.Color or "AccentSoft",
		Stroke = props.Stroke or "AccentBorder",
		TextColor = props.TextColor or "Accent",
		IconColor = props.IconColor or props.TextColor or "Accent",
		Height = 22,
		TextSize = 10,
		PaddingX = 8,
		LayoutOrder = props.LayoutOrder,
	})
	local handle = {
		Instance = pill.Instance,
		Pill = pill,
	}
	function handle:SetTitle(title)
		pill:SetText(title)
		return self
	end
	function handle:SetText(title)
		pill:SetText(title)
		return self
	end
	function handle:SetColor(fill, stroke, text)
		pill:SetColor(fill, stroke, text)
		return self
	end
	function handle:SetIcon(icon)
		pill:SetIcon(icon)
		return self
	end
	function handle:Remove()
		pill:Destroy()
	end
	return handle
end

function Window:SelectTab(tabOrName, noAnimation)
	local target = tabOrName
	if typeof(target) == "string" then
		for _, tab in self.Tabs do
			if tab.Title == target or tab.Index == target then
				target = tab
				break
			end
		end
	end
	if typeof(target) ~= "table" or target.Window ~= self then
		return self
	end
	if target.Locked then
		return self
	end
	if self.SelectedTab == target then
		target:_SetSelected(true, true)
		return self
	end
	for _, tab in self.Tabs do
		if tab ~= target and tab.Selected then
			tab:_SetSelected(false, noAnimation == true)
		end
	end
	target:_SetSelected(true, noAnimation == true)
	self.SelectedTab = target
	return self
end

function Window:Navigate(tab)
	return self:SelectTab(tab)
end

function Window:_SelectFallbackTab(excluded)
	for _, tab in self.Tabs do
		if tab ~= excluded and not tab.Locked and tab.Item and tab.Item.Visible then
			self.SelectedTab = nil
			self:SelectTab(tab, true)
			return
		end
	end
	self.SelectedTab = nil
end

function Window:_RemoveTab(tab)
	local index = table.find(self.Tabs, tab)
	if index then
		table.remove(self.Tabs, index)
	end
	if self.SelectedTab == tab then
		self.SelectedTab = nil
		self:_SelectFallbackTab(tab)
	end
	for i = #self.AllElements, 1, -1 do
		if self.AllElements[i].Tab == tab then
			table.remove(self.AllElements, i)
		end
	end
	for flag, element in self._Registry do
		if element.Tab == tab then
			self._Registry[flag] = nil
		end
	end
	tab:Destroy()
end

function Window:Open(instant)
	if self.Destroyed or self.Opened or self._GatePending then
		return self
	end
	self.Opened = true
	self.Holder.Visible = true
	if self.Dock then
		self.Dock.Visible = false
	end
	self.DockVisible = false
	self.Library:FocusWindow(self)
	self:_ClampOffset()
	local reduced = instant == true or self.ReducedMotion
	if Capabilities.CanvasGroup then
		if reduced then
			self.Shell.GroupTransparency = 0
		else
			self.Shell.GroupTransparency = 1
			Anim.Tween(self.Shell, 0.3, {
				GroupTransparency = 0,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
	end
	if self.BlurObject then
		pcall(function()
			Anim.Tween(self.BlurObject, 0.3, {
				Transparency = 0,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end)
	end
	if reduced then
		self.ShellScale.Scale = 1
	else
		self.ShellScale.Scale = 0.94
		Anim.Scale(self.ShellScale, 1, 0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end
	if self.ProfilePanel and self.ProfileEnabled then
		self.ProfilePanel.GroupTransparency = 0
		if reduced then
			self.ProfileScale.Scale = 1
		else
			self.ProfileScale.Scale = 0.95
			Anim.Scale(self.ProfileScale, 1, 0.44, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end
	return self
end

function Window:Close(instant)
	if self.Destroyed then
		return self
	end
	if not self.Opened and not self.Holder.Visible then
		return self
	end
	self.Opened = false
	self._DragStartCursor = nil
	self._ResizeStartCursor = nil
	self:_CloseDropdowns(nil)
	if self._SearchOpen then
		self:CloseSearch()
	end
	local reduced = instant == true or self.ReducedMotion
	local function Finish()
		if self.Opened or self.Destroyed then
			return
		end
		self.Holder.Visible = false
		if self.DockEnabled and self.Dock then
			self.Dock.Visible = true
			self.DockVisible = true
			self.DockScale.Scale = 0.85
			Anim.Scale(
				self.DockScale,
				Util.Clamp(self.Scale, 0.82, 1.05),
				0.32,
				Enum.EasingStyle.Back,
				Enum.EasingDirection.Out
			)
		end
	end
	if self.BlurObject then
		pcall(function()
			Anim.Tween(self.BlurObject, 0.24, {
				Transparency = 1,
			})
		end)
	end
	if self.ProfilePanel then
		self.ProfilePanel.GroupTransparency = 0
		if reduced then
			self.ProfileScale.Scale = 0.95
		else
			Anim.Scale(self.ProfileScale, 0.95, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end
	if reduced then
		if Capabilities.CanvasGroup then
			self.Shell.GroupTransparency = 1
		end
		Finish()
	else
		if Capabilities.CanvasGroup then
			Anim.Tween(self.Shell, 0.22, {
				GroupTransparency = 1,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
		Anim.Scale(self.ShellScale, 0.95, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.24, Finish)
	end
	return self
end

function Window:Toggle()
	if self.Opened then
		return self:Close()
	end
	return self:Open()
end

function Window:Minimize()
	return self:Close()
end

function Window:Center()
	local reserve = (self.ProfilePanel and self.ProfilePanel.Visible and not self.Maximized) and self.ProfileLeft or 0
	self.Offset = Vector2.new(reserve * self.Scale / 2, 0)
	self.Holder.Position = UDim2.new(0.5, self.Offset.X, 0.5, self.Offset.Y)
	return self
end

function Window:ToggleMaximize()
	if self.Maximized then
		self.Maximized = false
		if self.ProfilePanel and self.ProfileEnabled then
			self.ProfilePanel.Visible = true
			self.ProfilePanel.GroupTransparency = 0
			self.ProfileScale.Scale = 1
		end
		local restored = self._RestoreSize or self.Size
		local restoredOffset = self._RestoreOffset or Vector2.new(0, 0)
		self:_ApplyScreenSize(restored.X * self.Scale, restored.Y * self.Scale)
		self.Offset = restoredOffset
		self:_ClampOffset()
		return self
	end
	self._RestoreSize = Vector2.new(self.Size.X, self.Size.Y)
	self._RestoreOffset = Vector2.new(self.Offset.X, self.Offset.Y)
	local target = Vector2.new(math.max(Services.Viewport().X - 24, 320), math.max(Services.Viewport().Y - 24, 240))
	self.Maximized = true
	if self.ProfilePanel then
		self.ProfilePanel.Visible = false
	end
	self.Offset = Vector2.new(0, 0)
	self.Holder.Position = UDim2.new(0.5, 0, 0.5, 0)
	self:_ApplyScreenSize(target.X, target.Y)
	return self
end

function Window:Maximize()
	if not self.Maximized then
		return self:ToggleMaximize()
	end
	return self
end

function Window:Restore()
	if self.Maximized then
		return self:ToggleMaximize()
	end
	return self
end

function Window:SetTitle(title)
	self.Title = tostring(title or "FlintUI")
	if self.TitleLabel then
		self.TitleLabel.Text = self.Title
	end
	if self.DockTitle then
		self.DockTitle.Text = self.Title
	end
	return self
end

function Window:SetSubtitle(subtitle)
	self.Subtitle = tostring(subtitle or "")
	if self.SubtitleLabel then
		self.SubtitleLabel.Text = self.Subtitle
		self.SubtitleLabel.Visible = self.Subtitle ~= ""
	elseif not self.Compact and self.Subtitle ~= "" and self.TitleLabel and self.TitleLabel.Parent then
		local sub = Primitives.Create("TextLabel", {
			Name = "Subtitle",
			Parent = self.TitleLabel.Parent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = self.Subtitle,
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			LayoutOrder = 3,
			ZIndex = 12,
		})
		Theme:Bind(sub, "TextColor3", "TextMuted")
		self.SubtitleLabel = sub
	end
	return self
end

function Window:SetIcon(icon)
	self.Icon = icon
	if self.TitleIcon then
		self.TitleIcon:Set(icon)
	end
	if self.DockIcon then
		self.DockIcon:Set(icon)
	end
	return self
end

function Window:SetTheme(name)
	Theme:SetTheme(name)
	return self
end

function Window:SetAccent(accent)
	Theme:SetAccent(accent)
	return self
end

function Window:Get(flag)
	local element = self._Registry[flag]
	return element and element.Value
end

function Window:Set(flag, value)
	local element = self._Registry[flag]
	if not element or not element.Set then
		return false
	end
	element:Set(value)
	return true
end

function Window:Save(name)
	local ok, err = Config.Save(self, name)
	return ok, err
end

function Window:Load(name)
	return Config.Load(self, name)
end

function Window:Reset()
	return Config.Reset(self)
end

function Window:ListConfigs()
	return Config.List(self)
end

function Window:DeleteConfig(name)
	return Config.Delete(self, name)
end

function Window:Notify(props)
	return self.Library:Notify(props, self)
end

function Window:Toast(props)
	return self.Library:Toast(props, self)
end

function Window:AttachTooltip(target, text)
	if self.Tooltip and target then
		return self.Tooltip:Attach(target, text)
	end
	return nil
end

function Window:Dialog(props)
	props = props or {}
	local width = props.Width or 390
	local overlay = Primitives.Create("Frame", {
		Name = "DialogOverlay",
		Parent = self.Stage,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 100,
	})
	Primitives.Corner(overlay, self.Radius)
	local backdrop = Primitives.Create("TextButton", {
		Name = "Backdrop",
		Parent = overlay,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 100,
	})
	Primitives.Corner(backdrop, self.Radius)
	local card = Primitives.Create("Frame", {
		Name = "DialogCard",
		Parent = overlay,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(width, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 102,
	})
	Primitives.Corner(card, 22)
	Primitives.GradientFill(card, "PanelTop", "PanelBottom", 125, "Panel")
	Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.AddBlurLayer(card, 22, "Medium", 102)
	Primitives.AddSheen(card, 22, 0.9, 103)
	Primitives.TopHighlight(card, 40, 0.5, 103)
	Primitives.Shadow(card, "Shadow", 48, 18, -12, -10, 0.2)
	local cardScale = Primitives.Create("UIScale", {
		Parent = card,
		Scale = 0.92,
	})
	local body = Primitives.Create("Frame", {
		Name = "Body",
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 104,
	})
	Primitives.Create("UIPadding", {
		Parent = body,
		PaddingTop = UDim.new(0, 22),
		PaddingBottom = UDim.new(0, 22),
		PaddingLeft = UDim.new(0, 22),
		PaddingRight = UDim.new(0, 22),
	})
	Primitives.Create("UIListLayout", {
		Parent = body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 12),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = body,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 105,
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 12),
	})
	local badge = Primitives.Create("Frame", {
		Name = "IconBadge",
		Parent = header,
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 106,
	})
	Primitives.Corner(badge, 12)
	Theme:Bind(badge, "BackgroundColor3", "AccentSoft")
	local badgeIcon = Icon.Create({
		Parent = badge,
		Icon = props.Icon or "lucide:sparkles",
		Size = 19,
		Color = props.IconColor or "Accent",
	})
	badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	badgeIcon.Instance.ZIndex = 107
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -50, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(props.Title or "Dialog"),
		TextSize = 17,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 106,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = title,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Theme:Bind(title, "TextColor3", "Text")
	local message = nil
	if props.Content and props.Content ~= "" then
		message = Primitives.Create("TextLabel", {
			Name = "Content",
			Parent = body,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(props.Content),
			TextSize = 13,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 105,
		})
		Theme:Bind(message, "TextColor3", "TextSecondary")
	end

	local dialog = {
		Window = self,
		Instance = overlay,
		Card = card,
		Opened = false,
		Title = props.Title or "Dialog",
		Content = props.Content,
		Actions = props.Actions or {},
		Dismissable = props.Dismissable ~= false,
	}
	local actions = dialog.Actions
	if #actions > 0 then
		local vertical = props.ActionsDirection == "Vertical" or props.ActionsDirection == "vertical"
		local actionsFrame = Primitives.Create("Frame", {
			Name = "Actions",
			Parent = body,
			Size = UDim2.new(1, 0, 0, 40),
			AutomaticSize = vertical and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 3,
			ZIndex = 105,
		})
		Primitives.Create("UIListLayout", {
			Parent = actionsFrame,
			FillDirection = vertical and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 8),
		})
		local count = #actions
		for index, action in actions do
			local style = action.Style or action.Variant
			if not style then
				if action.Danger then
					style = "Danger"
				elseif index == count then
					style = "Primary"
				else
					style = "Secondary"
				end
			end
			local size
			if vertical then
				size = UDim2.new(1, 0, 0, 40)
			else
				size = UDim2.new(1 / count, -(8 * (count - 1)) / count, 0, 40)
			end
			Primitives.Button({
				Parent = actionsFrame,
				Title = action.Title or "OK",
				Icon = action.Icon,
				Style = style,
				Size = size,
				Height = 40,
				LayoutOrder = index,
				OnClick = function(buttonHandle)
					if typeof(action.OnClick) == "function" then
						Util.SafeCall("Dialog.Action", action.OnClick, dialog, buttonHandle)
					end
					if action.Close ~= false and action.KeepOpen ~= true then
						dialog:Close()
					end
				end,
			})
		end
	end

	function dialog:Open()
		if self.Opened or self.Window.Destroyed then
			return self
		end
		self.Opened = true
		self.Window._DialogZ += 5
		local baseZ = self.Window._DialogZ
		overlay.ZIndex = baseZ
		backdrop.ZIndex = baseZ
		card.ZIndex = baseZ + 2
		overlay.Visible = true
		self.Window._Dialogs[self] = true
		local stack = self.Window._DialogStack
		local existing = table.find(stack, self)
		if existing then
			table.remove(stack, existing)
		end
		stack[#stack + 1] = self
		Anim.Tween(backdrop, 0.22, {
			BackgroundTransparency = 0.45,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		cardScale.Scale = 0.92
		Anim.Scale(cardScale, 1, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Haptic.Notify()
		return self
	end
	function dialog:Close(destroy)
		if not self.Opened then
			if destroy then
				self:Destroy()
			end
			return self
		end
		self.Opened = false
		self.Window._Dialogs[self] = nil
		local stack = self.Window._DialogStack
		local index = table.find(stack, self)
		if index then
			table.remove(stack, index)
		end
		Anim.Tween(backdrop, 0.2, {
			BackgroundTransparency = 1,
		})
		Anim.Scale(cardScale, 0.94, 0.2)
		task.delay(0.2, function()
			if not self.Opened and overlay.Parent then
				overlay.Visible = false
				if destroy then
					overlay:Destroy()
				end
			end
		end)
		return self
	end
	function dialog:Destroy()
		if self.Window._Dialogs[self] then
			self.Window._Dialogs[self] = nil
		end
		local stack = self.Window._DialogStack
		local index = table.find(stack, self)
		if index then
			table.remove(stack, index)
		end
		if overlay.Parent then
			overlay:Destroy()
		end
	end
	backdrop.Activated:Connect(function()
		if dialog.Dismissable then
			dialog:Close()
		end
	end)
	if props.Open ~= false then
		dialog:Open()
	end
	return dialog
end

function Window:Popup(props)
	return self:Dialog(props)
end

function Window:Confirm(props)
	props = props or {}
	local dialog
	local actions = {
		{
			Title = props.CancelTitle or "Cancel",
			Style = "Secondary",
			OnClick = function()
				if typeof(props.OnCancel) == "function" then
					Util.SafeCall("Confirm.OnCancel", props.OnCancel)
				end
			end,
		},
		{
			Title = props.ConfirmTitle or "Confirm",
			Style = props.Danger and "Danger" or "Primary",
			OnClick = function()
				if typeof(props.OnConfirm) == "function" then
					Util.SafeCall("Confirm.OnConfirm", props.OnConfirm)
				end
			end,
		},
	}
	dialog = self:Dialog({
		Title = props.Title or "Are you sure?",
		Content = props.Content,
		Icon = props.Icon or "lucide:triangle-alert",
		IconColor = props.IconColor or (props.Danger and "Danger" or "Accent"),
		Actions = actions,
		Dismissable = props.Dismissable ~= false,
		Width = props.Width,
	})
	return dialog
end

function Window:Alert(props)
	props = props or {}
	return self:Dialog({
		Title = props.Title or "Notice",
		Content = props.Content,
		Icon = props.Icon or "lucide:info",
		IconColor = props.IconColor or "Accent",
		Width = props.Width,
		Actions = {
			{
				Title = props.ButtonTitle or "OK",
				Style = "Primary",
			},
		},
	})
end

function Window:_EnsureSearch()
	if self.SearchOverlay then
		return
	end
	local overlay = Primitives.Create("Frame", {
		Name = "SearchOverlay",
		Parent = self.Stage,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 120,
	})
	Primitives.Corner(overlay, self.Radius)
	local backdrop = Primitives.Create("TextButton", {
		Name = "Backdrop",
		Parent = overlay,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 120,
	})
	Primitives.Corner(backdrop, self.Radius)
	backdrop.Activated:Connect(function()
		self:CloseSearch()
	end)
	local card = Primitives.Create("Frame", {
		Name = "SearchCard",
		Parent = overlay,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -48, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 122,
	})
	Primitives.Corner(card, 22)
	Primitives.GradientFill(card, "PanelTop", "PanelBottom", 125, "Panel")
	Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.TopHighlight(card, 40, 0.5, 123)
	Primitives.Shadow(card, "Shadow", 46, 18, -10, -10, 0.2)
	local cardScale = Primitives.Create("UIScale", {
		Parent = card,
		Scale = 0.96,
	})
	Primitives.Create("UIPadding", {
		Parent = card,
		PaddingTop = UDim.new(0, 16),
		PaddingBottom = UDim.new(0, 16),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 124,
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local field = Primitives.Create("Frame", {
		Name = "SearchField",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 125,
	})
	Primitives.Corner(field, 12)
	Theme:Bind(field, "BackgroundColor3", "Field")
	Primitives.Stroke(field, "FieldFocus", 1.4, 0.1)
	local searchIcon = Icon.Create({
		Parent = field,
		Icon = "lucide:search",
		Size = 17,
		Color = "TextMuted",
	})
	searchIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Instance.Position = UDim2.new(0, 14, 0.5, 0)
	searchIcon.Instance.ZIndex = 126
	local searchBox = Primitives.Create("TextBox", {
		Name = "SearchBox",
		Parent = field,
		Size = UDim2.new(1, -48, 1, 0),
		Position = UDim2.new(0, 40, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = "Search tabs, controls, and settings...",
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 14,
		FontFace = Fonts.Get("Medium"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		ZIndex = 126,
	})
	Theme:Bind(searchBox, "TextColor3", "Text")
	Theme:Bind(searchBox, "PlaceholderColor3", "Placeholder")
	local results = Primitives.Create("ScrollingFrame", {
		Name = "Results",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.new(1, 1, 1),
		ScrollBarImageTransparency = 0.55,
		ClipsDescendants = true,
		LayoutOrder = 2,
		ZIndex = 125,
	})
	Primitives.Create("UIListLayout", {
		Parent = results,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 4),
	})
	self.SearchOverlay = overlay
	self.SearchBackdrop = backdrop
	self.SearchCard = card
	self.SearchCardScale = cardScale
	self.SearchBox = searchBox
	self.SearchResults = results

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self:_RebuildSearch(searchBox.Text)
	end)
	searchBox.FocusLost:Connect(function(enterPressed)
		if enterPressed and self._SearchOpen and self._TopSearchAction then
			self._TopSearchAction()
		end
	end)
end

function Window:_RebuildSearch(query)
	local results = self.SearchResults
	if not results then
		return
	end
	self._TopSearchAction = nil
	for _, child in results:GetChildren() do
		if child:IsA("GuiObject") then
			Theme:Cleanup(child)
			child:Destroy()
		end
	end
	query = string.lower(Util.Trim(query or ""))
	local entries = {}
	for _, tab in self.Tabs do
		if tab.Item and tab.Item.Visible then
			entries[#entries + 1] = {
				Tab = tab,
				Kind = "Tab",
				Title = tab.Title,
				Content = tab.Description or "",
				Icon = tab.Icon,
			}
		end
	end
	for _, entry in self.AllElements do
		if entry.Element and not entry.Element._Destroyed then
			entries[#entries + 1] = {
				Tab = entry.Tab,
				Element = entry.Element,
				Kind = entry.Kind,
				Title = entry.Title,
				Content = entry.Content,
				Icon = entry.Element.Icon,
			}
		end
	end
	local filtered = {}
	for _, entry in entries do
		local haystack = string.lower(
			tostring(entry.Title or "")
				.. " "
				.. tostring(entry.Content or "")
				.. " "
				.. tostring(entry.Kind or "")
				.. " "
				.. tostring(entry.Tab.Title or "")
		)
		if query == "" or string.find(haystack, query, 1, true) then
			filtered[#filtered + 1] = entry
			if #filtered >= 40 then
				break
			end
		end
	end
	local rowHeight = 44
	if #filtered == 0 then
		local empty = Primitives.Create("TextLabel", {
			Name = "Empty",
			Parent = results,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 56),
			Text = "No matching controls",
			TextSize = 13,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		})
		Theme:Bind(empty, "TextColor3", "TextMuted")
		results.Size = UDim2.new(1, 0, 0, 56)
		return
	end
	for index, entry in filtered do
		local row = Primitives.Create("TextButton", {
			Name = "Result_" .. tostring(index),
			Parent = results,
			Size = UDim2.new(1, 0, 0, rowHeight),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = index,
			ZIndex = 126,
		})
		Primitives.Corner(row, 11)
		local badge = Primitives.Create("Frame", {
			Name = "Badge",
			Parent = row,
			Size = UDim2.fromOffset(28, 28),
			Position = UDim2.new(0, 8, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 127,
		})
		Primitives.Corner(badge, 9)
		Theme:Bind(badge, "BackgroundColor3", "AccentSoft")
		local badgeIcon = Icon.Create({
			Parent = badge,
			Icon = entry.Icon or kindIcons[entry.Kind] or "lucide:circle",
			Size = 15,
			Color = "Accent",
		})
		badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
		badgeIcon.Instance.ZIndex = 128
		local titleLabel = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = row,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -200, 1, 0),
			Position = UDim2.new(0, 46, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Text = tostring(entry.Title or "Untitled"),
			TextSize = 13,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 127,
		})
		Theme:Bind(titleLabel, "TextColor3", "Text")
		local meta = Primitives.Create("TextLabel", {
			Name = "Meta",
			Parent = row,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 140, 1, 0),
			Position = UDim2.new(1, -12, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Text = entry.Tab.Title .. "  ·  " .. entry.Kind,
			TextSize = 11,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 127,
		})
		Theme:Bind(meta, "TextColor3", "TextMuted")
		row.MouseEnter:Connect(function()
			local fill = Theme:Get("CardHover")
			Anim.Tween(row, 0.12, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + 0.02, 0, 1),
			})
		end)
		row.MouseLeave:Connect(function()
			Anim.Tween(row, 0.12, {
				BackgroundTransparency = 1,
			})
		end)
		local function ActivateEntry()
			if entry.Tab.Locked then
				self:Notify({
					Title = "Tab locked",
					Content = entry.Tab.LockReason or "This tab is not available.",
					Icon = "lucide:lock",
					Variant = "Warning",
					Duration = 3,
				})
				return
			end
			self:CloseSearch()
			self:SelectTab(entry.Tab)
			if entry.Element then
				task.defer(function()
					if entry.Tab and entry.Tab.ScrollToElement then
						entry.Tab:ScrollToElement(entry.Element)
					end
				end)
			end
		end
		if index == 1 then
			self._TopSearchAction = ActivateEntry
		end
		row.Activated:Connect(ActivateEntry)
	end
	results.Size = UDim2.new(1, 0, 0, math.min(#filtered * (rowHeight + 4), 320))
end

function Window:OpenSearch()
	if self.Destroyed then
		return self
	end
	self:_EnsureSearch()
	self._SearchOpen = true
	self.SearchOverlay.Visible = true
	self.SearchBox.Text = ""
	self:_RebuildSearch("")
	self.SearchCardScale.Scale = 0.96
	Anim.Scale(self.SearchCardScale, 1, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	task.defer(function()
		if self.SearchBox and self.SearchBox.Parent then
			self.SearchBox:CaptureFocus()
		end
	end)
	return self
end

function Window:CloseSearch()
	if not self._SearchOpen then
		return self
	end
	self._SearchOpen = false
	if self.SearchBox then
		pcall(function()
			self.SearchBox:ReleaseFocus()
		end)
	end
	if self.SearchOverlay then
		self.SearchOverlay.Visible = false
	end
	return self
end

function Window:Search()
	return self:OpenSearch()
end

function Window:Destroy()
	if self.Destroyed then
		return self
	end
	self.Destroyed = true
	self.Opened = false
	if self.Config and self.Config.AutoSave and self._Dirty then
		pcall(Config.Save, self)
	end
	for _, tween in self._BlobTweens do
		pcall(function()
			tween:Cancel()
		end)
	end
	table.clear(self._BlobTweens)
	local tabs = table.clone(self.Tabs)
	for _, tab in tabs do
		tab:Destroy()
	end
	table.clear(self.Tabs)
	table.clear(self.AllElements)
	table.clear(self._Registry)
	table.clear(self._Dropdowns)
	table.clear(self._DialogStack)
	table.clear(self._Dialogs)
	if self._OwnedKeySystem and not self._OwnedKeySystem.Unlocked and not self._OwnedKeySystem.Destroyed then
		local shared = false
		for _, other in self.Library.Windows do
			if other ~= self and other._OwnedKeySystem == self._OwnedKeySystem and not other.Destroyed then
				shared = true
				break
			end
		end
		if not shared then
			pcall(self._OwnedKeySystem.Destroy, self._OwnedKeySystem)
			if self.Library._GateKeySystem == self._OwnedKeySystem then
				self.Library._GateKeySystem = nil
			end
		end
	end
	for _, connection in self._Connections do
		pcall(connection.Disconnect, connection)
	end
	table.clear(self._Connections)
	if self.Tooltip then
		pcall(self.Tooltip.Destroy, self.Tooltip)
		self.Tooltip = nil
	end
	if self.ScreenGui then
		Theme:Cleanup(self.ScreenGui)
		self.ScreenGui:Destroy()
		self.ScreenGui = nil
	end
	self.Library:_RemoveWindow(self)
end

function Window:Unload()
	return self:Destroy()
end

return Window
end function __FLINT_BUNDLE.J():typeof(__modImpl())local v=__FLINT_BUNDLE.cache.J if not v then v={c=__modImpl()}__FLINT_BUNDLE.cache.J=v end return v.c end end end
local Capabilities = __FLINT_BUNDLE.a()
local Fonts = __FLINT_BUNDLE.b()
local Haptic = __FLINT_BUNDLE.d()
local Icons = __FLINT_BUNDLE.g()
local Services = __FLINT_BUNDLE.c()
local Signal = __FLINT_BUNDLE.f()
local Theme = __FLINT_BUNDLE.j()
local Util = __FLINT_BUNDLE.h()
local Primitives = __FLINT_BUNDLE.m()
local KeySystem = __FLINT_BUNDLE.n()
local Notification = __FLINT_BUNDLE.o()
local Window = __FLINT_BUNDLE.J()

local MANAGED_ATTR = "FlintUI_Managed"
local INSTANCE_ATTR = "FlintUI_InstanceId"
local GLOBAL_KEY = "__FLINTUI_INSTANCE"

local function GetEnv()
	if typeof(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and typeof(env) == "table" then
			return env
		end
	end
	return nil
end

local function UnloadPreviousInstance(current)
	local env = GetEnv()
	local candidates = {}
	if env then
		if env[GLOBAL_KEY] and env[GLOBAL_KEY] ~= current then
			candidates[#candidates + 1] = env[GLOBAL_KEY]
		end
		if env.FlintUI and env.FlintUI ~= current then
			candidates[#candidates + 1] = env.FlintUI
		end
	end
	if _G[GLOBAL_KEY] and _G[GLOBAL_KEY] ~= current then
		candidates[#candidates + 1] = _G[GLOBAL_KEY]
	end
	if _G.FlintUI and _G.FlintUI ~= current then
		candidates[#candidates + 1] = _G.FlintUI
	end
	local seen = {}
	for _, prev in candidates do
		if typeof(prev) == "table" and not seen[prev] then
			seen[prev] = true
			if typeof(prev.Unload) == "function" then
				pcall(prev.Unload, prev)
			end
		end
	end
end

local function IsLegacyFlintGui(name)
	if name == "FlintUI" or name == "FlintUI_Notifications" or name == "FlintUI_KeySystem" then
		return true
	end
	if typeof(name) == "string" and string.match(name, "^FlintUI_%x%x%x%x%x%x%x%x$") then
		return true
	end
	return false
end

local function SweepOrphanGuis(container, ownInstanceId, ownGuis)
	if not container then
		return 0
	end
	local ok, children = pcall(function()
		return container:GetChildren()
	end)
	if not ok or typeof(children) ~= "table" then
		return 0
	end
	local removed = 0
	for _, child in children do
		if ownGuis and ownGuis[child] then
			continue
		end
		local isScreenGui = false
		pcall(function()
			isScreenGui = child:IsA("ScreenGui")
		end)
		if isScreenGui then
			local managed = false
			local instId = nil
			pcall(function()
				managed = child:GetAttribute(MANAGED_ATTR) == true
				instId = child:GetAttribute(INSTANCE_ATTR)
			end)
			local isOtherManaged = managed and instId ~= ownInstanceId
			local isOrphanLegacy = (not managed) and IsLegacyFlintGui(child.Name)
			if isOtherManaged or isOrphanLegacy then
				pcall(function()
					Theme:Cleanup(child)
					child:Destroy()
				end)
				removed += 1
			end
		end
	end
	return removed
end

local Library = {
	Version = "1.3.0",
	Name = "FlintUI",
	Windows = {},
	KeySystems = {},
	ScreenGui = nil,
	Notifications = nil,
	SelectedWindow = nil,
	Initialized = false,
	PreventDuplicate = true,
	SingleWindow = false,
	Key = nil,
	KeySystemUnlocked = false,
	DefaultKeySystem = nil,
	KeyChanged = Signal.new("KeyChanged"),
	_InstanceId = Util.GenerateGUID(),
	_FocusCounter = 0,
	Theme = Theme,
	Icons = Icons,
	Haptic = Haptic,
	Util = Util,
	Signal = Signal,
	Services = Services,
	Fonts = Fonts,
	Primitives = Primitives,
	Capabilities = Capabilities,
}

Library.Creator = {
	New = Primitives.Create,
	Services = Services,
	Theme = Theme,
	Icons = Icons,
	Haptic = Haptic,
	Fonts = Fonts,
}

function Library:TagScreenGui(screenGui)
	if not screenGui then
		return screenGui
	end
	pcall(function()
		screenGui:SetAttribute(MANAGED_ATTR, true)
		screenGui:SetAttribute(INSTANCE_ATTR, self._InstanceId)
	end)
	return screenGui
end

function Library:_OwnGuis()
	local map = {}
	if self.ScreenGui then
		map[self.ScreenGui] = true
	end
	if self.Notifications and self.Notifications.ScreenGui then
		map[self.Notifications.ScreenGui] = true
	end
	for _, window in self.Windows do
		if window and window.ScreenGui then
			map[window.ScreenGui] = true
		end
	end
	for _, keySystem in self.KeySystems do
		if keySystem and keySystem.ScreenGui then
			map[keySystem.ScreenGui] = true
		end
	end
	return map
end

function Library:CleanupOrphans(container)
	local ownGuis = self:_OwnGuis()
	local removed = SweepOrphanGuis(container or Services.Container, self._InstanceId, ownGuis)
	if container and container ~= Services.Container then
		removed += SweepOrphanGuis(Services.Container, self._InstanceId, ownGuis)
	end
	return removed
end

function Library:_RegisterGlobal()
	local env = GetEnv()
	if env then
		pcall(function()
			env[GLOBAL_KEY] = self
			env.FlintUI = self
		end)
	end
	_G[GLOBAL_KEY] = self
	_G.FlintUI = self
end

function Library:_UnregisterGlobal()
	local env = GetEnv()
	if env then
		pcall(function()
			if env[GLOBAL_KEY] == self then
				env[GLOBAL_KEY] = nil
			end
			if env.FlintUI == self then
				env.FlintUI = nil
			end
		end)
	end
	if _G[GLOBAL_KEY] == self then
		_G[GLOBAL_KEY] = nil
	end
	if _G.FlintUI == self then
		_G.FlintUI = nil
	end
end

function Library:IsLoaded()
	return self.Initialized == true and self.ScreenGui ~= nil and self.ScreenGui.Parent ~= nil
end

function Library:Init(options)
	options = options or {}
	if options.PreventDuplicate ~= nil then
		self.PreventDuplicate = options.PreventDuplicate ~= false
	elseif options.AntiDuplicate ~= nil then
		self.PreventDuplicate = options.AntiDuplicate ~= false
	end
	if options.SingleWindow ~= nil then
		self.SingleWindow = options.SingleWindow == true
	end

	if self.PreventDuplicate then
		UnloadPreviousInstance(self)
		self:CleanupOrphans(options.Parent)
	end

	if options.Theme then
		Theme:SetTheme(options.Theme)
	end
	if options.Accent then
		Theme:SetAccent(options.Accent)
	end
	if options.Haptics ~= nil then
		Haptic.SetEnabled(options.Haptics == true)
	end
	if options.KeySystem ~= nil then
		if typeof(options.KeySystem) == "table" then
			self.DefaultKeySystem = options.KeySystem
		elseif options.KeySystem == false then
			self.DefaultKeySystem = nil
		end
	end

	if options.Icons ~= false then
		if typeof(options.Icons) == "table" then
			local config = options.Icons
			if config.Module then
				Icons.Load({
					Module = config.Module,
					Type = config.Type or Icons.Type,
				})
			elseif config.Source then
				Icons.Load({
					Source = config.Source,
					Type = config.Type or Icons.Type,
					WarnOnError = config.WarnOnError ~= false,
				})
			elseif config.Enabled ~= false then
				Icons.Load({
					Type = config.Type or "lucide",
					URL = config.URL or Icons.URL,
					WarnOnError = config.WarnOnError ~= false,
				})
			end
		else
			Icons.Load({
				Type = "lucide",
				URL = Icons.URL,
				WarnOnError = true,
			})
		end
	end

	if not self.ScreenGui or not self.ScreenGui.Parent then
		local root = Primitives.Create("ScreenGui", {
			Name = "FlintUI",
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			DisplayOrder = options.DisplayOrder or 100,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Enabled = true,
		})
		self:TagScreenGui(root)
		Services.Protect(root)
		root.Parent = options.Parent or Services.Container
		Primitives.Create("Folder", {
			Name = "Overlay",
			Parent = root,
		})
		self.ScreenGui = root
	end

	if not self.Notifications or not self.Notifications.ScreenGui or not self.Notifications.ScreenGui.Parent then
		self.Notifications = Notification.new(self, options.Notifications or {})
	end
	self.Initialized = true
	self:_RegisterGlobal()
	return self
end

function Library:Window(props)
	props = props or {}
	if not self.Initialized then
		self:Init()
	end
	local replace = props.ReplaceExisting
	if replace == nil then
		replace = self.SingleWindow or props.SingleWindow == true
	end
	if replace then
		local targetTitle = tostring(props.Title or props.name or "FlintUI")
		local targetId = props.Id or props.UniqueId
		for i = #self.Windows, 1, -1 do
			local existing = self.Windows[i]
			if existing and not existing.Destroyed then
				local match = (targetId ~= nil and existing.UniqueId == targetId)
					or (self.SingleWindow == true)
					or (existing.Title == targetTitle)
				if match then
					existing:Destroy()
				end
			end
		end
	end
	return Window.new(self, props)
end

function Library:CreateWindow(props)
	return self:Window(props)
end

function Library:SetKeySystem(config)
	if typeof(config) == "table" then
		self.DefaultKeySystem = config
	elseif config == false or config == nil then
		self.DefaultKeySystem = nil
	end
	return self
end

function Library:KeySystem(props)
	local keySystem = KeySystem.new(self, props or {})
	self.KeySystems[#self.KeySystems + 1] = keySystem
	return keySystem
end

function Library:_RemoveKeySystem(keySystem)
	local index = table.find(self.KeySystems, keySystem)
	if index then
		table.remove(self.KeySystems, index)
	end
end

function Library:_RemoveWindow(window)
	local index = table.find(self.Windows, window)
	if index then
		table.remove(self.Windows, index)
	end
	if self.SelectedWindow == window then
		self.SelectedWindow = nil
		for i = #self.Windows, 1, -1 do
			local other = self.Windows[i]
			if other and not other.Destroyed then
				self:FocusWindow(other)
				break
			end
		end
	end
end

function Library:FocusWindow(window)
	if not window or window.Destroyed then
		return self
	end
	self.SelectedWindow = window
	self._FocusCounter += 1
	if window.ScreenGui then
		window.ScreenGui.DisplayOrder = 2000 + self._FocusCounter
		Haptic.SetContainer(window.ScreenGui)
	end
	return self
end

function Library:Notify(props, sourceWindow)
	if not self.Notifications then
		self:Init()
	end
	return self.Notifications:Push(props or {}, sourceWindow)
end

function Library:Notification(props)
	return self:Notify(props)
end

function Library:Toast(props)
	if not self.Notifications then
		self:Init()
	end
	return self.Notifications:Toast(props or {})
end

function Library:SetTheme(name)
	Theme:SetTheme(name)
	return self
end

function Library:SetAccent(accent)
	Theme:SetAccent(accent)
	return self
end

function Library:ToggleTheme()
	Theme:ToggleTheme()
	return self
end

function Library:GetThemes()
	return Theme:GetThemes()
end

function Library:GetAccents()
	return Theme:GetAccents()
end

function Library:RegisterIcons(packName, icons)
	Icons.Register(packName, icons)
	return self
end

function Library:SetIconsType(iconType)
	Icons.SetType(iconType)
	return self
end

function Library:LoadIcons(options)
	return Icons.Load(options or {})
end

function Library:Unload()
	for index = #self.KeySystems, 1, -1 do
		local keySystem = self.KeySystems[index]
		if keySystem and not keySystem.Destroyed then
			keySystem:Destroy()
		end
	end
	table.clear(self.KeySystems)
	if self.Notifications then
		self.Notifications:Destroy()
		self.Notifications = nil
	end
	for index = #self.Windows, 1, -1 do
		local window = self.Windows[index]
		if window and not window.Destroyed then
			window:Destroy()
		end
	end
	table.clear(self.Windows)
	if self.ScreenGui then
		Theme:Cleanup(self.ScreenGui)
		self.ScreenGui:Destroy()
		self.ScreenGui = nil
	end
	self.SelectedWindow = nil
	self.Initialized = false
	self.Key = nil
	self.KeySystemUnlocked = false
	self.DefaultKeySystem = nil
	self._GateKeySystem = nil
	self:_UnregisterGlobal()
	return self
end

function Library:Destroy()
	return self:Unload()
end

Library:Init()

return Library
