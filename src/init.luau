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
