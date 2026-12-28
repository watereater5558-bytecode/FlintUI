local Anim = require("../core/Anim")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Primitives = require("../ui/Primitives")
local Services = require("../core/Services")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Base = require("./Base")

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
