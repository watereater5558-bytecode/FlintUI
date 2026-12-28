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
