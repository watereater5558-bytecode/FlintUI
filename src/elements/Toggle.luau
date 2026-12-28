local Anim = require("../core/Anim")
local Haptic = require("../core/Haptic")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")
local Base = require("./Base")

local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Toggle)
	Base.Init(self, ctx, "Toggle", props, props.Value == true, "Toggle")
	self.IconColor = props.IconColor or "Accent"
	local card = Base.BuildCard(self, {
		Clickable = true,
		RightWidth = 52,
		RightHeight = 36,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
	})
	local track = Primitives.Create("Frame", {
		Name = "Switch",
		Parent = card.Right,
		Size = UDim2.fromOffset(46, 26),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
	})
	Primitives.Corner(track, 999)
	local trackStroke = Primitives.Stroke(track, "SwitchBorder", 1, 0)
	local knob = Primitives.Create("Frame", {
		Name = "Knob",
		Parent = track,
		Size = UDim2.fromOffset(22, 22),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Corner(knob, 999)
	Primitives.Stroke(knob, "GlassEdge", 1, 0.78)
	local knobScale = Primitives.Create("UIScale", {
		Parent = knob,
		Scale = 1,
	})
	self.Track = track
	self.TrackStroke = trackStroke
	self.Knob = knob
	self.KnobScale = knobScale

	function self:_ApplyState(animate)
		local on = self.Value == true
		local fill = Theme:Get(on and "Accent" or "SwitchOff")
		local border = Theme:Get(on and "AccentBorder" or "SwitchBorder")
		local extra = self.Enabled and 0 or 0.22
		local targetPosition = on and UDim2.new(1, -24, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		if animate then
			Anim.Tween(track, 0.22, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			Anim.Tween(trackStroke, 0.22, {
				Color = border.Color,
				Transparency = math.clamp(border.Transparency + extra, 0, 1),
			})
			Anim.Tween(knob, 0.24, {
				Position = targetPosition,
			}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			track.BackgroundColor3 = fill.Color
			track.BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1)
			trackStroke.Color = border.Color
			trackStroke.Transparency = math.clamp(border.Transparency + extra, 0, 1)
			knob.Position = targetPosition
		end
	end

	function self:Set(value, silent)
		value = value == true
		if self.Value == value then
			self:_ApplyState(false)
			return self
		end
		self.Value = value
		self:_ApplyState(true)
		Base.Notify(self, silent)
		return self
	end

	function self:Toggle()
		if not self.Enabled then
			return self
		end
		Haptic.Click()
		return self:Set(not self.Value)
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return value == true
	end

	function self:OnEnabledChanged(enabled)
		card.Instance.Active = enabled
		self:_ApplyState(false)
	end

	function self:Destroy()
		if self._ThemeConnection then
			self._ThemeConnection:Disconnect()
		end
		Base.Destroy(self)
	end

	self._ThemeConnection = Theme.OnChange:Connect(function()
		self:_ApplyState(false)
	end)
	if self.Window then
		self.Window:_Track(self._ThemeConnection)
	end
	self:_ApplyState(false)
	card.Instance.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		self:Toggle()
	end)
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Toggle
