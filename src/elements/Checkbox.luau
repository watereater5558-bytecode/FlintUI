local Anim = require("../core/Anim")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")
local Base = require("./Base")

local Checkbox = {}
Checkbox.__index = Checkbox

function Checkbox.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Checkbox)
	Base.Init(self, ctx, "Checkbox", props, props.Value == true, "Checkbox")
	self.IconColor = props.IconColor or "Accent"
	local card = Base.BuildCard(self, {
		Clickable = true,
		RightWidth = 30,
		RightHeight = 36,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
	})
	local box = Primitives.Create("Frame", {
		Name = "Checkbox",
		Parent = card.Right,
		Size = UDim2.fromOffset(24, 24),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Primitives.Corner(box, 8)
	local stroke = Primitives.Stroke(box, "SwitchBorder", 1, 0)
	local check = Icon.Create({
		Parent = box,
		Icon = props.CheckboxIcon or "lucide:check",
		Size = 14,
		Color = "TextOnAccent",
		Name = "Check",
	})
	check.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	check.Instance.Position = UDim2.fromScale(0.5, 0.5)
	check.Instance.ZIndex = 4
	local checkScale = Primitives.Create("UIScale", {
		Parent = check.Instance,
		Scale = 0.4,
	})
	self.Box = box
	self.Stroke = stroke
	self.Check = check
	self.CheckScale = checkScale

	function self:_ApplyState(animate)
		local on = self.Value == true
		local fill = Theme:Get(on and "Accent" or "SwitchOff")
		local border = Theme:Get(on and "AccentBorder" or "SwitchBorder")
		local extra = self.Enabled and 0 or 0.22
		if animate then
			Anim.Tween(box, 0.2, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			Anim.Tween(stroke, 0.2, {
				Color = border.Color,
				Transparency = math.clamp(border.Transparency + extra, 0, 1),
			})
			Anim.Scale(checkScale, on and 1 or 0.4, 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			box.BackgroundColor3 = fill.Color
			box.BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1)
			stroke.Color = border.Color
			stroke.Transparency = math.clamp(border.Transparency + extra, 0, 1)
			checkScale.Scale = on and 1 or 0.4
		end
		check.Instance.Visible = on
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

return Checkbox
