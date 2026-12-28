local Capabilities = require("./core/Capabilities")
local Fonts = require("./core/Fonts")
local Haptic = require("./core/Haptic")
local Icons = require("./core/Icons")
local Services = require("./core/Services")
local Signal = require("./core/Signal")
local Theme = require("./core/Theme")
local Util = require("./core/Util")
local Primitives = require("./ui/Primitives")
local KeySystem = require("./ui/KeySystem")
local Notification = require("./ui/Notification")
local Window = require("./ui/Window")

local Library = {
	Version = "1.1.0",
	Name = "FlintUI",
	Windows = {},
	KeySystems = {},
	ScreenGui = nil,
	Notifications = nil,
	SelectedWindow = nil,
	Initialized = false,
	Key = nil,
	KeySystemUnlocked = false,
	DefaultKeySystem = nil,
	KeyChanged = Signal.new("KeyChanged"),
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

function Library:Init(options)
	options = options or {}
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
	return self
end

function Library:Window(props)
	return Window.new(self, props or {})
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
	end
	if window.ScreenGui then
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
		self.ScreenGui:Destroy()
		self.ScreenGui = nil
	end
	self.SelectedWindow = nil
	self.Initialized = false
	self.Key = nil
	self.KeySystemUnlocked = false
	self.DefaultKeySystem = nil
	return self
end

Library:Init()

if typeof(getgenv) == "function" then
	pcall(function()
		getgenv().FlintUI = Library
	end)
end
_G.FlintUI = Library

return Library
