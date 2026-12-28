local Capabilities = {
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
