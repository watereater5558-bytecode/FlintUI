local Signal = require("./Signal")
local Util = require("./Util")
local ThemeData = require("./Themes")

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
