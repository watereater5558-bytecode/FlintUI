local Anim = require("../core/Anim")
local Haptic = require("../core/Haptic")
local Pointer = require("../core/Pointer")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Base = require("./Base")

local Slider = {}
Slider.__index = Slider

local function ResolveRange(props)
	local minValue = props.Min
	local maxValue = props.Max
	if props.Range then
		if minValue == nil then
			minValue = props.Range[1] or props.Range.Min
		end
		if maxValue == nil then
			maxValue = props.Range[2] or props.Range.Max
		end
	end
	minValue = Util.IsFinite(minValue) and minValue or 0
	maxValue = Util.IsFinite(maxValue) and maxValue or 100
	if maxValue < minValue then
		minValue, maxValue = maxValue, minValue
	end
	return minValue, maxValue
end

function Slider.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Slider)
	local minValue, maxValue = ResolveRange(props)
	local span = maxValue - minValue
	local step = Util.IsFinite(props.Step) and props.Step > 0 and props.Step or Util.AutoStep(span)
	local initial = Util.RoundToStep(Util.IsFinite(props.Value) and props.Value or minValue, minValue, maxValue, step)
	Base.Init(self, ctx, "Slider", props, initial, "Slider")
	self.Min = minValue
	self.Max = maxValue
	self.Step = step
	self.Suffix = props.Suffix or ""
	self.Decimals = props.Decimals
	self.Format = props.Format
	self.IconColor = props.IconColor or "Accent"
	self.Dragging = false

	local card = Base.BuildCard(self, {
		RightWidth = 86,
		RightHeight = 28,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Hover = false,
	})
	local readout = Primitives.Create("Frame", {
		Name = "Readout",
		Parent = card.Right,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	Primitives.Corner(readout, 999)
	Theme:Bind(readout, "BackgroundColor3", "AccentSoft")
	local valueLabel = Primitives.Create("TextLabel", {
		Name = "Value",
		Parent = readout,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 13,
		FontFace = require("../core/Fonts").Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
	Theme:Bind(valueLabel, "TextColor3", "Accent")
	self.ValueLabel = valueLabel

	local body = Primitives.Create("Frame", {
		Name = "SliderBody",
		Parent = card.Content,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	})
	self.Body = body
	local rail = Primitives.Create("Frame", {
		Name = "Rail",
		Parent = body,
		Size = UDim2.new(1, 0, 0, 6),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
	})
	Primitives.Corner(rail, 999)
	Theme:Bind(rail, "BackgroundColor3", "Track")
	local fill = Primitives.Create("Frame", {
		Name = "Fill",
		Parent = rail,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 2,
	})
	Primitives.Corner(fill, 999)
	Theme:Bind(fill, "BackgroundColor3", "Accent")
	Primitives.Gradient(fill, "Accent", "Accent2", 0)
	local knob = Primitives.Create("Frame", {
		Name = "Knob",
		Parent = body,
		Size = UDim2.fromOffset(20, 20),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	Primitives.Corner(knob, 999)
	Theme:Bind(knob, "BackgroundColor3", "Knob")
	local knobStroke = Primitives.Stroke(knob, "AccentBorder", 2, 0)
	Primitives.Shadow(knob, "Accent", 14, 0, 0, 0, 0.35)
	local knobScale = Primitives.Create("UIScale", {
		Parent = knob,
		Scale = 1,
	})
	self.Rail = rail
	self.Fill = fill
	self.Knob = knob
	self.KnobStroke = knobStroke
	self.KnobScale = knobScale
	local hitbox = Primitives.Create("TextButton", {
		Name = "SliderHit",
		Parent = body,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	})
	self.Hitbox = hitbox

	local function Ratio()
		local spanValue = self.Max - self.Min
		if spanValue <= 0 then
			return 0
		end
		return math.clamp((self.Value - self.Min) / spanValue, 0, 1)
	end

	function self:_ReadoutText()
		if typeof(self.Format) == "function" then
			local ok, formatted = pcall(self.Format, self.Value, self.Min, self.Max)
			if ok and typeof(formatted) == "string" then
				return formatted
			end
		end
		return Util.FormatNumber(self.Value, self.Decimals) .. self.Suffix
	end

	function self:_ApplyVisual(animate, fast)
		local ratio = Ratio()
		local targetSize = UDim2.new(ratio, 0, 1, 0)
		local targetPosition = UDim2.new(ratio, 0, 0.5, 0)
		if animate then
			local duration = fast and 0.05 or 0.16
			Anim.Tween(fill, duration, {
				Size = targetSize,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			Anim.Tween(knob, duration, {
				Position = targetPosition,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			fill.Size = targetSize
			knob.Position = targetPosition
		end
		valueLabel.Text = self:_ReadoutText()
	end

	function self:_ValueFromX(x, animate, fast)
		local trackPosition = body.AbsolutePosition
		local trackSize = body.AbsoluteSize
		if trackSize.X <= 0 then
			return false
		end
		local ratio = math.clamp((x - trackPosition.X) / trackSize.X, 0, 1)
		local raw = self.Min + ratio * (self.Max - self.Min)
		local nextValue = Util.RoundToStep(raw, self.Min, self.Max, self.Step)
		if nextValue == self.Value then
			self:_ApplyVisual(animate, fast)
			return false
		end
		self.Value = nextValue
		self.value = nextValue
		self:_ApplyVisual(animate, fast)
		Base.Notify(self, false, self.Dragging)
		return true
	end

	local drag
	drag = Pointer.Bind({
		Target = hitbox,
		CanStart = function()
			return self.Enabled
		end,
		Start = function(_, cursor)
			if not self.Enabled then
				return
			end
			self.Dragging = true
			Anim.Scale(knobScale, 1.18, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			Anim.Tween(knobStroke, 0.16, {
				Thickness = 2.5,
			})
			self:_ValueFromX(cursor.X, true, true)
		end,
		Move = function(cursor)
			if not self.Enabled or not self.Dragging then
				return
			end
			self:_ValueFromX(cursor.X, true, true)
		end,
		End = function()
			if not self.Dragging then
				return
			end
			self.Dragging = false
			Haptic.Click()
			Anim.Scale(knobScale, 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			Anim.Tween(knobStroke, 0.16, {
				Thickness = 2,
			})
			self:_ApplyVisual(true, false)
			Base.Notify(self, false, false)
		end,
		Cancel = function()
			if self.Dragging then
				self.Dragging = false
				Anim.Scale(knobScale, 1, 0.2)
			end
		end,
	})
	self._Drag = drag
	if self.Window then
		self.Window:_Track({
			Disconnect = function()
				drag.Disconnect()
			end,
		})
	end
	hitbox.MouseEnter:Connect(function()
		if self.Enabled and not self.Dragging then
			Anim.Scale(knobScale, 1.1, 0.16)
		end
	end)
	hitbox.MouseLeave:Connect(function()
		if not self.Dragging then
			Anim.Scale(knobScale, 1, 0.16)
		end
	end)

	function self:Set(value, silent, dragging)
		local nextValue = Util.RoundToStep(tonumber(value) or self.Min, self.Min, self.Max, self.Step)
		local changed = nextValue ~= self.Value
		self.Value = nextValue
		self.value = nextValue
		self:_ApplyVisual(true, false)
		if changed or not silent then
			Base.Notify(self, silent, dragging == true)
		end
		return self
	end

	function self:SetMin(value)
		value = tonumber(value)
		if not Util.IsFinite(value) then
			return self
		end
		self.Min = math.min(value, self.Max - self.Step)
		self.Value = Util.RoundToStep(self.Value, self.Min, self.Max, self.Step)
		self.value = self.Value
		self:_ApplyVisual(false, false)
		return self
	end

	function self:SetMax(value)
		value = tonumber(value)
		if not Util.IsFinite(value) then
			return self
		end
		self.Max = math.max(value, self.Min + self.Step)
		self.Value = Util.RoundToStep(self.Value, self.Min, self.Max, self.Step)
		self.value = self.Value
		self:_ApplyVisual(false, false)
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return Util.RoundToStep(tonumber(value) or self.DefaultValue, self.Min, self.Max, self.Step)
	end

	function self:OnEnabledChanged(enabled)
		hitbox.Active = enabled
		hitbox.Visible = enabled
		self:_ApplyVisual(false, false)
	end

	function self:Destroy()
		if self._Drag then
			self._Drag.Disconnect()
		end
		Base.Destroy(self)
	end

	self:_ApplyVisual(false, false)
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Slider
