local Services = require("./Services")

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
