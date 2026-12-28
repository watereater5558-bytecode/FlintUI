local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local taskLib = require("@lune/task")

local Harness = {}

local guiClasses = {
	Frame = true,
	TextLabel = true,
	TextButton = true,
	TextBox = true,
	ImageLabel = true,
	ImageButton = true,
	ScrollingFrame = true,
	CanvasGroup = true,
	ViewportFrame = true,
	VideoFrame = true,
}

local eventNames = {
	InputBegan = true,
	InputEnded = true,
	InputChanged = true,
	MouseEnter = true,
	MouseLeave = true,
	MouseButton1Click = true,
	Activated = true,
	Focused = true,
	FocusLost = true,
	ChildAdded = true,
	ChildRemoved = true,
	Completed = true,
	WindowFocusReleased = true,
}

local function MakeSignal()
	local signal = {
		_handlers = {},
		_nextId = 0,
	}
	function signal:Connect(callback)
		self._nextId += 1
		local id = self._nextId
		local connection = {
			Connected = true,
			_signal = self,
			_id = id,
		}
		function connection:Disconnect()
			if not self.Connected then
				return
			end
			self.Connected = false
			self._signal._handlers[self._id] = nil
		end
		self._handlers[id] = {
			callback = callback,
			connection = connection,
		}
		return connection
	end
	function signal:Fire(...)
		local snapshot = {}
		for _, handler in self._handlers do
			if handler.connection.Connected then
				snapshot[#snapshot + 1] = handler
			end
		end
		for _, handler in snapshot do
			if handler.connection.Connected then
				local ok, err = pcall(handler.callback, ...)
				if not ok then
					print("[mock signal error] " .. tostring(err))
				end
			end
		end
	end
	function signal:DisconnectAll()
		for _, handler in self._handlers do
			handler.connection.Connected = false
		end
		table.clear(self._handlers)
	end
	return signal
end

local function DeepClone(value, seen)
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
		copy[DeepClone(key, seen)] = DeepClone(item, seen)
	end
	return copy
end

local Methods = {}
local Computed = {}

local function NewInstance(className, harness)
	local object = {
		_className = className,
		_props = {
			Name = className,
		},
		_children = {},
		_events = {},
		_changed = {},
		_destroyed = false,
		_harness = harness,
	}
	return setmetatable(object, harness.InstanceMeta)
end

function Methods:IsA(className)
	if className == "Instance" then
		return true
	end
	if className == self._className then
		return true
	end
	if className == "GuiObject" and guiClasses[self._className] then
		return true
	end
	if
		className == "BasePart"
		and (self._className == "Part" or self._className == "MeshPart" or self._className == "WedgePart")
	then
		return true
	end
	if className == "Model" and (self._className == "Model" or self._className == "WorldModel") then
		return true
	end
	return false
end

function Methods:GetChildren()
	return table.clone(self._children)
end

function Methods:GetDescendants()
	local results = {}
	local function Walk(parent)
		for _, child in parent._children do
			results[#results + 1] = child
			Walk(child)
		end
	end
	Walk(self)
	return results
end

function Methods:FindFirstChild(name, recursive)
	for _, child in self._children do
		if child:GetName() == name then
			return child
		end
	end
	if recursive then
		for _, child in self:GetDescendants() do
			if child:GetName() == name then
				return child
			end
		end
	end
	return nil
end

function Methods:FindFirstChildOfClass(className)
	for _, child in self._children do
		if child._className == className then
			return child
		end
	end
	return nil
end

function Methods:GetName()
	return self._props.Name or self._className
end

function Methods:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	local parent = rawget(self, "_parent")
	if parent and parent._children then
		local index = table.find(parent._children, self)
		if index then
			table.remove(parent._children, index)
		end
	end
	rawset(self, "_parent", nil)
	for _, child in self._children do
		child:Destroy()
	end
	table.clear(self._children)
	for _, signal in self._events do
		signal:DisconnectAll()
	end
	for _, signal in self._changed do
		signal:DisconnectAll()
	end
	table.clear(self._events)
	table.clear(self._changed)
end

function Methods:Clone()
	local copy = NewInstance(self._className, self._harness)
	copy._props = DeepClone(self._props)
	for key, value in self._props do
		copy._props[key] = value
	end
	for _, child in self._children do
		local childCopy = child:Clone()
		childCopy.Parent = copy
	end
	return copy
end

function Methods:GetPropertyChangedSignal(property)
	local signal = self._changed[property]
	if not signal then
		signal = MakeSignal()
		self._changed[property] = signal
	end
	return signal
end

function Methods:GetBoundingBox()
	return roblox.CFrame.new(), roblox.Vector3.new(4, 4, 4)
end

function Methods:SetAttribute(name, value)
	self._props["$attr_" .. tostring(name)] = value
end

function Methods:GetAttribute(name)
	return self._props["$attr_" .. tostring(name)]
end

function Methods:CaptureFocus()
	local userInput = self._harness.Services.UserInputService
	userInput._props._focused = self
end

function Methods:ReleaseFocus()
	local userInput = self._harness.Services.UserInputService
	if userInput._props._focused == self then
		userInput._props._focused = nil
	end
end

function Methods:WaitForChild(name)
	return self:FindFirstChild(name)
end

function Computed:AbsolutePosition()
	return self._props.AbsolutePosition or roblox.Vector2.new(0, 0)
end

function Computed:AbsoluteSize()
	if self._props.AbsoluteSize then
		return self._props.AbsoluteSize
	end
	local size = self._props.Size
	if size then
		return roblox.Vector2.new(size.X.Offset, size.Y.Offset)
	end
	return roblox.Vector2.new(200, 40)
end

function Computed:AbsoluteCanvasSize()
	return self._props.AbsoluteCanvasSize or roblox.Vector2.new(0, 500)
end

function Computed:AbsoluteWindowSize()
	return self._props.AbsoluteWindowSize or roblox.Vector2.new(0, 300)
end

function Computed:AbsoluteContentSize()
	return self._props.AbsoluteContentSize or roblox.Vector2.new(100, math.max(1, #self._children) * 44)
end

function Computed:TextBounds()
	return self._props.TextBounds or roblox.Vector2.new(60, 16)
end

function Computed:CanvasPosition()
	return self._props.CanvasPosition or roblox.Vector2.new(0, 0)
end

function Computed:ViewportSize()
	return self._props.ViewportSize or roblox.Vector2.new(1280, 720)
end

local function InstanceIndex(self, key)
	local method = Methods[key]
	if method then
		return method
	end
	if key == "ClassName" then
		return self._className
	end
	if key == "Parent" then
		return rawget(self, "_parent")
	end
	if key == "Visible" then
		local visible = self._props.Visible
		if visible == nil then
			return guiClasses[self._className] == true
		end
		return visible
	end
	local computed = Computed[key]
	if computed then
		return computed(self)
	end
	if eventNames[key] then
		local signal = self._events[key]
		if not signal then
			signal = MakeSignal()
			self._events[key] = signal
		end
		return signal
	end
	return self._props[key]
end

local imageOnlyProperties = {
	Image = true,
	ImageTransparency = true,
	ImageColor3 = true,
	ImageRectOffset = true,
	ImageRectSize = true,
	ScaleType = true,
}

local function InstanceNewIndex(self, key, value)
	if key == "Parent" then
		local old = rawget(self, "_parent")
		if old == value then
			return
		end
		if old and old._children then
			local index = table.find(old._children, self)
			if index then
				table.remove(old._children, index)
			end
		end
		rawset(self, "_parent", value)
		if value and value._children then
			table.insert(value._children, self)
		end
		return
	end
	if key == "ClassName" then
		rawset(self, "_className", value)
		return
	end
	if imageOnlyProperties[key] and self._className ~= "ImageLabel" and self._className ~= "ImageButton" then
		error(
			tostring(key) .. " is not a valid member of " .. tostring(self._className) .. ' "' .. self:GetName() .. '"'
		)
	end
	self._props[key] = value
	local signal = self._changed[key]
	if signal then
		signal:Fire(value)
	end
end

function Harness.New(options)
	options = options or {}
	local harness = {
		EnableBlur = options.EnableBlur == true,
		EnableShadow = options.EnableShadow == true,
		Services = {},
		Mouse = roblox.Vector2.new(100, 100),
		Logs = {},
	}
	harness.InstanceMeta = {
		__index = InstanceIndex,
		__newindex = InstanceNewIndex,
	}
	function harness.InstanceNew(className, parent)
		if className == "UIBlur" and not harness.EnableBlur then
			error("UIBlur is not supported")
		end
		if className == "UIShadow" and not harness.EnableShadow then
			error("UIShadow is not supported")
		end
		if className == "HapticEffect" then
			error("HapticEffect is not supported")
		end
		local object = NewInstance(className, harness)
		if parent then
			object.Parent = parent
		end
		return object
	end

	local coreGui = harness.InstanceNew("CoreGui")
	local playerGui = harness.InstanceNew("PlayerGui")
	local player = harness.InstanceNew("Player")
	player._props.Name = "TestPlayer"
	player._props.DisplayName = "Test Player"
	player._props.UserId = 12345
	player._props.PlayerGui = playerGui

	local userInput = harness.InstanceNew("UserInputService")
	userInput._props.MouseEnabled = true
	userInput._props.TouchEnabled = false
	userInput._props.KeyboardEnabled = true
	function userInput:GetMouseLocation()
		return harness.Mouse
	end
	function userInput:GetFocusedTextBox()
		return self._props._focused
	end
	function userInput:GetGuiInset()
		return roblox.Vector2.new(0, 0), roblox.Vector2.new(0, 0)
	end
	harness.UserInput = userInput

	local players = harness.InstanceNew("Players")
	players._props.LocalPlayer = player
	function players:GetUserThumbnailAsync()
		return "rbxthumb://type=AvatarHeadShot&id=12345&w=150&h=150"
	end

	local runService = harness.InstanceNew("RunService")
	function runService:IsStudio()
		return false
	end
	runService.Heartbeat = MakeSignal()
	runService.RenderStepped = MakeSignal()

	local camera = harness.InstanceNew("Camera")
	camera._props.ViewportSize = roblox.Vector2.new(1280, 720)
	local workspace = harness.InstanceNew("Workspace")
	workspace._props.CurrentCamera = camera

	local tweenService = harness.InstanceNew("TweenService")
	function tweenService:Create(instance, _info, props)
		local tween = {
			Completed = MakeSignal(),
			_cancelled = false,
		}
		function tween:Play()
			if self._cancelled then
				return
			end
			for key, value in props do
				pcall(function()
					instance[key] = value
				end)
			end
			self.Completed:Fire(roblox.Enum.PlaybackState.Completed)
		end
		function tween:Pause() end
		function tween:Cancel()
			self._cancelled = true
		end
		return tween
	end

	local httpService = harness.InstanceNew("HttpService")
	local guidCounter = 0
	function httpService:GenerateGUID()
		guidCounter += 1
		return string.format("mock-guid-%08d-0000-4000-8000-000000000000", guidCounter)
	end
	function httpService:JSONEncode(value)
		return serde.encode("json", value)
	end
	function httpService:JSONDecode(value)
		return serde.decode("json", value)
	end

	local guiService = harness.InstanceNew("GuiService")
	function guiService:GetGuiInset()
		return roblox.Vector2.new(0, 0), roblox.Vector2.new(0, 0)
	end

	local textService = harness.InstanceNew("TextService")
	function textService:GetTextSize(text, size)
		return roblox.Vector2.new(#tostring(text) * size * 0.55, size)
	end

	local analyticsService = harness.InstanceNew("RbxAnalyticsService")
	function analyticsService:GetClientId()
		return "MOCK-HWID-1234-5678"
	end

	harness.Services = {
		UserInputService = userInput,
		Players = players,
		RunService = runService,
		Workspace = workspace,
		TweenService = tweenService,
		HttpService = httpService,
		GuiService = guiService,
		TextService = textService,
		CoreGui = coreGui,
		StarterGui = harness.InstanceNew("StarterGui"),
		Lighting = harness.InstanceNew("Lighting"),
		SoundService = harness.InstanceNew("SoundService"),
		HapticService = harness.InstanceNew("HapticService"),
		ReplicatedStorage = harness.InstanceNew("ReplicatedStorage"),
		RbxAnalyticsService = analyticsService,
	}

	harness.Game = {
		GetService = function(_, name)
			local service = harness.Services[name]
			if not service then
				error("Unknown mock service: " .. tostring(name))
			end
			return service
		end,
		HttpGetAsync = function()
			error("offline mock")
		end,
		HttpGet = function()
			error("offline mock")
		end,
	}

	harness.Env = {
		Instance = { new = harness.InstanceNew },
		game = harness.Game,
		workspace = workspace,
		Enum = roblox.Enum,
		Color3 = roblox.Color3,
		ColorSequence = roblox.ColorSequence,
		ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
		NumberSequence = roblox.NumberSequence,
		NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
		NumberRange = roblox.NumberRange,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Vector2 = roblox.Vector2,
		Vector3 = roblox.Vector3,
		CFrame = roblox.CFrame,
		Font = roblox.Font,
		TweenInfo = {
			new = function(time, style, direction, repeatCount, reverses)
				return {
					Time = time or 0.2,
					EasingStyle = style,
					EasingDirection = direction,
					RepeatCount = repeatCount or 0,
					Reverses = reverses or false,
				}
			end,
		},
		task = taskLib,
		_G = {},
		warn = function(...)
			local parts = {}
			for index = 1, select("#", ...) do
				parts[#parts + 1] = tostring(select(index, ...))
			end
			local message = table.concat(parts, " ")
			harness.Logs[#harness.Logs + 1] = message
			if options.VerboseWarn then
				print("[mock warn] " .. message)
			end
		end,
		gethui = nil,
		getgenv = nil,
		loadstring = nil,
		setclipboard = nil,
		writefile = nil,
		readfile = nil,
		isfile = nil,
		makefolder = nil,
		isfolder = nil,
		listfiles = nil,
		delfile = nil,
		delfolder = nil,
		request = nil,
		syn = nil,
		protect_gui = nil,
	}
	return harness
end

function Harness.Fire(instance, eventName, ...)
	local signal = instance._events[eventName]
	if not signal then
		signal = instance[eventName]
	end
	signal:Fire(...)
end

function Harness.Click(instance)
	Harness.Fire(instance, "Activated")
end

function Harness.MakeInput(keyCode, userInputType)
	return {
		KeyCode = keyCode or roblox.Enum.KeyCode.Unknown,
		UserInputType = userInputType or roblox.Enum.UserInputType.MouseMovement,
		Position = roblox.Vector3.new(0, 0, 0),
		UserInputState = roblox.Enum.UserInputState.Begin,
	}
end

function Harness.Load(harness, bundlePath)
	local source = fs.readFile(bundlePath)
	local loader = luau.load(source, {
		environment = harness.Env,
		injectGlobals = true,
		debugName = "FlintUI.bundle",
	})
	return loader()
end

return Harness
