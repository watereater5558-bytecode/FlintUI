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
