local Capabilities = require("./Capabilities")
local Filesystem = require("./Filesystem")
local Signal = require("./Signal")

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
