local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Filesystem = require("../core/Filesystem")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Pointer = require("../core/Pointer")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Base = require("./Base")

local Extras = {}

local calloutVariants = {
	Info = { soft = "InfoSoft", border = "InfoBorder", color = "Info", icon = "lucide:info" },
	Success = { soft = "SuccessSoft", border = "SuccessBorder", color = "Success", icon = "lucide:check-circle" },
	Warning = { soft = "WarningSoft", border = "WarningBorder", color = "Warning", icon = "lucide:triangle-alert" },
	Danger = { soft = "DangerSoft", border = "DangerBorder", color = "Danger", icon = "lucide:x-circle" },
	Error = { soft = "DangerSoft", border = "DangerBorder", color = "Danger", icon = "lucide:x-circle" },
	Accent = { soft = "AccentSoft", border = "AccentBorder", color = "Accent", icon = "lucide:sparkles" },
}

local function AttachVisibility(handle, root)
	handle._UserVisible = true
	handle._SectionHidden = false
	function handle.ApplyVisible()
		root.Visible = handle._UserVisible ~= false and not handle._SectionHidden
	end
	function handle.SetVisible(_, visible)
		handle._UserVisible = visible ~= false
		handle.ApplyVisible()
		return handle
	end
	function handle.SetSectionHidden(_, hidden)
		handle._SectionHidden = hidden == true
		handle.ApplyVisible()
		return handle
	end
	function handle.SetEnabled()
		return handle
	end
	function handle.Lock()
		return handle
	end
	function handle.Unlock()
		return handle
	end
	function handle.IsLocked()
		return false
	end
	return handle
end

local function NormalizeOptions(options)
	local result = {}
	if typeof(options) ~= "table" then
		return result
	end
	for _, option in options do
		if typeof(option) == "string" or typeof(option) == "number" then
			local str = tostring(option)
			result[#result + 1] = {
				Value = str,
				Title = str,
			}
		elseif typeof(option) == "table" then
			local value = option.Value
			if value == nil then
				value = option.Title or option.Name or option[1]
			end
			if value ~= nil then
				local str = tostring(value)
				result[#result + 1] = {
					Value = str,
					Title = tostring(option.Title or option.Name or str),
					Icon = option.Icon,
				}
			end
		end
	end
	return result
end

function Extras.Segmented(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local options = NormalizeOptions(props.Options or { "Option 1", "Option 2" })
	local initial = props.Selected ~= nil and tostring(props.Selected)
		or (props.Value ~= nil and tostring(props.Value))
		or (options[1] and options[1].Value or "")
	Base.Init(self, ctx, "Segmented", props, initial, "Segmented")
	self.Options = options
	self.IconColor = props.IconColor or "Accent"
	self._Buttons = {}

	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Hover = false,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true

	local bar = Primitives.Create("Frame", {
		Name = "SegmentedBar",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, props.Height or 36),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	})
	Primitives.Corner(bar, 11)
	Theme:Bind(bar, "BackgroundColor3", "Field")
	Primitives.Stroke(bar, "FieldBorder", 1, 0)
	Primitives.Create("UIPadding", {
		Parent = bar,
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 3),
		PaddingLeft = UDim.new(0, 3),
		PaddingRight = UDim.new(0, 3),
	})

	local track = Primitives.Create("Frame", {
		Name = "Track",
		Parent = bar,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	})

	local indicator = Primitives.Create("Frame", {
		Name = "Indicator",
		Parent = track,
		Size = UDim2.new(0.5, 0, 1, 0),
		Position = UDim2.fromScale(0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Corner(indicator, 8)
	Theme:Bind(indicator, "BackgroundColor3", "Accent")
	Primitives.Gradient(indicator, "Accent", "Accent2", 90)
	Primitives.Shadow(indicator, "Accent", 10, 2, 0, 0, 0.55)

	local buttonsRow = Primitives.Create("Frame", {
		Name = "Buttons",
		Parent = track,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	self.Bar = bar
	self.Indicator = indicator

	local function SelectedIndex()
		for index, option in self.Options do
			if option.Value == self.Value then
				return index
			end
		end
		return 0
	end

	local function ApplyVisual(animate)
		local count = #self.Options
		local selectedIdx = SelectedIndex()
		if count == 0 or selectedIdx == 0 then
			indicator.Visible = false
		else
			indicator.Visible = true
			local targetSize = UDim2.new(1 / count, 0, 1, 0)
			local targetPos = UDim2.new((selectedIdx - 1) / count, 0, 0, 0)
			if animate then
				Anim.Tween(indicator, 0.24, {
					Size = targetSize,
					Position = targetPos,
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			else
				indicator.Size = targetSize
				indicator.Position = targetPos
			end
		end
		for index, entry in self._Buttons do
			local active = index == selectedIdx
			local colorToken = active and "TextOnAccent" or "TextSecondary"
			local resolved = Theme:Get(colorToken)
			if animate then
				Anim.Tween(entry.Label, 0.16, {
					TextColor3 = resolved.Color,
					TextTransparency = self.Enabled and resolved.Transparency or 0.45,
				})
			else
				entry.Label.TextColor3 = resolved.Color
				entry.Label.TextTransparency = self.Enabled and resolved.Transparency or 0.45
			end
			if entry.Icon then
				entry.Icon:SetColor(colorToken)
			end
		end
	end

	local function Rebuild()
		for _, child in buttonsRow:GetChildren() do
			if child:IsA("GuiObject") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		table.clear(self._Buttons)
		local count = #self.Options
		if count == 0 then
			ApplyVisual(false)
			return
		end
		for index, option in self.Options do
			local btn = Primitives.Create("TextButton", {
				Name = "Segment_" .. option.Value,
				Parent = buttonsRow,
				Size = UDim2.new(1 / count, 0, 1, 0),
				Position = UDim2.new((index - 1) / count, 0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = self.Enabled,
				ZIndex = 5,
			})
			local inner = Primitives.Create("Frame", {
				Name = "Inner",
				Parent = btn,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 5,
			})
			Primitives.Create("UIListLayout", {
				Parent = inner,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 5),
			})
			local iconHandle = nil
			if option.Icon then
				iconHandle = Icon.Create({
					Parent = inner,
					Icon = option.Icon,
					Size = 14,
					Color = "TextSecondary",
					LayoutOrder = 1,
				})
				iconHandle.Instance.ZIndex = 6
			end
			local label = Primitives.Create("TextLabel", {
				Name = "Label",
				Parent = inner,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Text = option.Title,
				TextSize = 12,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 2,
				ZIndex = 6,
			})
			btn.Activated:Connect(function()
				if not self.Enabled then
					return
				end
				Haptic.Click()
				self:Set(option.Value, false)
			end)
			self._Buttons[index] = {
				Button = btn,
				Label = label,
				Icon = iconHandle,
			}
		end
		ApplyVisual(false)
	end

	function self:Set(value, silent)
		local str = tostring(value or "")
		local valid = false
		for _, option in self.Options do
			if option.Value == str then
				valid = true
				break
			end
		end
		if not valid then
			return self
		end
		local changed = self.Value ~= str
		self.Value = str
		self.value = str
		ApplyVisual(true)
		if changed or not silent then
			Base.Notify(self, silent)
		end
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Refresh(newOptions)
		self.Options = NormalizeOptions(newOptions)
		local found = false
		for _, option in self.Options do
			if option.Value == self.Value then
				found = true
				break
			end
		end
		if not found then
			self.Value = self.Options[1] and self.Options[1].Value or ""
			self.value = self.Value
		end
		Rebuild()
		return self
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return tostring(value or "")
	end

	function self:OnEnabledChanged(enabled)
		for _, entry in self._Buttons do
			entry.Button.Active = enabled
		end
		ApplyVisual(false)
	end

	local themeConn = Theme.OnChange:Connect(function()
		if not self._Destroyed then
			ApplyVisual(false)
		end
	end)
	if self.Window then
		self.Window:_Track(themeConn)
	end

	function self:Destroy()
		if themeConn then
			themeConn:Disconnect()
			themeConn = nil
		end
		Base.Destroy(self)
	end

	Rebuild()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

function Extras.Chips(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local options = NormalizeOptions(props.Options or {})
	local multi = props.Multi ~= false
	local initial
	if multi then
		initial = {}
		local src = props.Selected or props.Value
		if typeof(src) == "table" then
			local seen = {}
			for _, item in src do
				local str = tostring(item)
				if not seen[str] then
					seen[str] = true
					initial[#initial + 1] = str
				end
			end
		elseif src ~= nil and src ~= "" then
			initial[1] = tostring(src)
		end
	else
		initial = props.Selected ~= nil and tostring(props.Selected)
			or (props.Value ~= nil and tostring(props.Value))
			or ""
	end
	Base.Init(self, ctx, "Chips", props, initial, "Chips")
	self.Options = options
	self.Multi = multi
	self.AllowNone = props.AllowNone ~= false or multi
	self.IconColor = props.IconColor or "Accent"
	self._ChipButtons = {}

	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Hover = false,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true

	local wrap = Primitives.Create("Frame", {
		Name = "ChipsWrap",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Primitives.Create("UIListLayout", {
		Parent = wrap,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 6),
		Wraps = true,
	})

	local function IsSelected(value)
		if self.Multi then
			return table.find(self.Value, value) ~= nil
		end
		return self.Value == value
	end

	local function ApplyChipState(entry, selected, animate)
		local fill = Theme:Get(selected and "AccentSoft" or "Field")
		local strokeColor = Theme:Get(selected and "AccentBorder" or "FieldBorder")
		local textColor = Theme:Get(selected and "Accent" or "TextSecondary")
		local extra = self.Enabled and 0 or 0.28
		if animate then
			Anim.Tween(entry.Button, 0.16, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1),
			})
			Anim.Tween(entry.Stroke, 0.16, {
				Color = strokeColor.Color,
				Transparency = math.clamp(strokeColor.Transparency + extra, 0, 1),
			})
			Anim.Tween(entry.Label, 0.16, {
				TextColor3 = textColor.Color,
				TextTransparency = math.clamp(textColor.Transparency + extra, 0, 1),
			})
		else
			entry.Button.BackgroundColor3 = fill.Color
			entry.Button.BackgroundTransparency = math.clamp(fill.Transparency + extra, 0, 1)
			entry.Stroke.Color = strokeColor.Color
			entry.Stroke.Transparency = math.clamp(strokeColor.Transparency + extra, 0, 1)
			entry.Label.TextColor3 = textColor.Color
			entry.Label.TextTransparency = math.clamp(textColor.Transparency + extra, 0, 1)
		end
		if entry.Icon then
			entry.Icon:SetColor(selected and "Accent" or "TextMuted")
		end
	end

	local function RefreshStates(animate)
		for _, entry in self._ChipButtons do
			ApplyChipState(entry, IsSelected(entry.Value), animate)
		end
	end

	local function Rebuild()
		for _, child in wrap:GetChildren() do
			if child:IsA("GuiObject") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		table.clear(self._ChipButtons)
		for index, option in self.Options do
			local chip = Primitives.Create("TextButton", {
				Name = "Chip_" .. option.Value,
				Parent = wrap,
				Size = UDim2.new(0, 0, 0, 28),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = self.Enabled,
				LayoutOrder = index,
				ZIndex = 3,
			})
			Primitives.Corner(chip, 999)
			local stroke = Primitives.Stroke(chip, "FieldBorder", 1, 0)
			local scale = Primitives.Create("UIScale", {
				Parent = chip,
				Scale = 1,
			})
			Primitives.Create("UIPadding", {
				Parent = chip,
				PaddingLeft = UDim.new(0, 11),
				PaddingRight = UDim.new(0, 11),
			})
			Primitives.Create("UIListLayout", {
				Parent = chip,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 5),
			})
			local iconHandle = nil
			if option.Icon then
				iconHandle = Icon.Create({
					Parent = chip,
					Icon = option.Icon,
					Size = 13,
					Color = "TextMuted",
					LayoutOrder = 1,
				})
				iconHandle.Instance.ZIndex = 4
			end
			local label = Primitives.Create("TextLabel", {
				Name = "Label",
				Parent = chip,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Text = option.Title,
				TextSize = 12,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				LayoutOrder = 2,
				ZIndex = 4,
			})
			local entry = {
				Value = option.Value,
				Button = chip,
				Stroke = stroke,
				Label = label,
				Icon = iconHandle,
			}
			chip.MouseEnter:Connect(function()
				if self.Enabled then
					Anim.Scale(scale, 1.04, 0.14)
				end
			end)
			chip.MouseLeave:Connect(function()
				Anim.Scale(scale, 1, 0.14)
			end)
			chip.Activated:Connect(function()
				if not self.Enabled then
					return
				end
				Haptic.Click()
				if self.Multi then
					local nextValue = table.clone(self.Value)
					local idx = table.find(nextValue, option.Value)
					if idx then
						table.remove(nextValue, idx)
					else
						nextValue[#nextValue + 1] = option.Value
					end
					self:Set(nextValue, false)
				else
					local nextValue = option.Value
					if self.AllowNone and self.Value == option.Value then
						nextValue = ""
					end
					self:Set(nextValue, false)
				end
			end)
			self._ChipButtons[#self._ChipButtons + 1] = entry
		end
		RefreshStates(false)
	end

	function self:Set(value, silent)
		if self.Multi then
			local nextValue = {}
			local seen = {}
			if typeof(value) == "table" then
				for _, item in value do
					local str = tostring(item)
					if not seen[str] then
						seen[str] = true
						nextValue[#nextValue + 1] = str
					end
				end
			elseif value ~= nil and value ~= "" then
				nextValue[1] = tostring(value)
			end
			self.Value = nextValue
			self.value = nextValue
		else
			self.Value = value ~= nil and tostring(value) or ""
			self.value = self.Value
		end
		RefreshStates(true)
		if not silent then
			Base.Notify(self, false)
		end
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Refresh(newOptions)
		self.Options = NormalizeOptions(newOptions)
		Rebuild()
		return self
	end

	function self:Serialize()
		if self.Multi then
			return table.clone(self.Value)
		end
		return self.Value
	end

	function self:Deserialize(value)
		if self.Multi then
			return typeof(value) == "table" and table.clone(value) or {}
		end
		return tostring(value or "")
	end

	function self:OnEnabledChanged(enabled)
		for _, entry in self._ChipButtons do
			entry.Button.Active = enabled
		end
		RefreshStates(false)
	end

	local themeConn = Theme.OnChange:Connect(function()
		if not self._Destroyed then
			RefreshStates(false)
		end
	end)
	if self.Window then
		self.Window:_Track(themeConn)
	end

	function self:Destroy()
		if themeConn then
			themeConn:Disconnect()
			themeConn = nil
		end
		Base.Destroy(self)
	end

	Rebuild()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

function Extras.Stepper(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local minValue = Util.IsFinite(props.Min) and props.Min or 0
	local maxValue = Util.IsFinite(props.Max) and props.Max or 100
	if maxValue < minValue then
		minValue, maxValue = maxValue, minValue
	end
	local step = Util.IsFinite(props.Step) and props.Step > 0 and props.Step or 1
	local initial = Util.RoundToStep(Util.IsFinite(props.Value) and props.Value or minValue, minValue, maxValue, step)
	Base.Init(self, ctx, "Stepper", props, initial, "Stepper")
	self.Min = minValue
	self.Max = maxValue
	self.Step = step
	self.Suffix = props.Suffix or ""
	self.Decimals = props.Decimals
	self.IconColor = props.IconColor or "Accent"

	local card = Base.BuildCard(self, {
		RightWidth = 128,
		RightHeight = 32,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
	})
	local shell = Primitives.Create("Frame", {
		Name = "StepperControl",
		Parent = card.Right,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Corner(shell, 10)
	Theme:Bind(shell, "BackgroundColor3", "Field")
	Primitives.Stroke(shell, "FieldBorder", 1, 0)

	local minusBtn = Primitives.IconButton({
		Parent = shell,
		Icon = "lucide:minus",
		Size = 26,
		IconSize = 13,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextSecondary",
		HoverFill = "CardHover",
		HoverColor = "Text",
		Radius = 8,
		Name = "Decrement",
		ZIndex = 4,
	})
	minusBtn.Instance.AnchorPoint = Vector2.new(0, 0.5)
	minusBtn.Instance.Position = UDim2.new(0, 3, 0.5, 0)

	local plusBtn = Primitives.IconButton({
		Parent = shell,
		Icon = "lucide:plus",
		Size = 26,
		IconSize = 13,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextSecondary",
		HoverFill = "CardHover",
		HoverColor = "Text",
		Radius = 8,
		Name = "Increment",
		ZIndex = 4,
	})
	plusBtn.Instance.AnchorPoint = Vector2.new(1, 0.5)
	plusBtn.Instance.Position = UDim2.new(1, -3, 0.5, 0)

	local readout = Primitives.Create("TextBox", {
		Name = "Value",
		Parent = shell,
		Size = UDim2.new(1, -64, 1, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		TextEditable = self.Enabled,
		ZIndex = 4,
	})
	Theme:Bind(readout, "TextColor3", "Text")
	self.Readout = readout

	local function Refresh()
		readout.Text = Util.FormatNumber(self.Value, self.Decimals) .. self.Suffix
		minusBtn:SetEnabled(self.Enabled and self.Value > self.Min)
		plusBtn:SetEnabled(self.Enabled and self.Value < self.Max)
	end

	function self:Set(value, silent)
		local nextValue = Util.RoundToStep(tonumber(value) or self.Min, self.Min, self.Max, self.Step)
		local changed = nextValue ~= self.Value
		self.Value = nextValue
		self.value = nextValue
		Refresh()
		if changed or not silent then
			Base.Notify(self, silent)
		end
		return self
	end

	function self:Increment()
		return self:Set(self.Value + self.Step, false)
	end

	function self:Decrement()
		return self:Set(self.Value - self.Step, false)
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
		readout.TextEditable = enabled
		Refresh()
	end

	minusBtn.Instance.Activated:Connect(function()
		if self.Enabled and self.Value > self.Min then
			Haptic.Click()
			self:Decrement()
		end
	end)
	plusBtn.Instance.Activated:Connect(function()
		if self.Enabled and self.Value < self.Max then
			Haptic.Click()
			self:Increment()
		end
	end)
	readout.FocusLost:Connect(function()
		if not self.Enabled then
			Refresh()
			return
		end
		local cleaned = string.gsub(readout.Text, "[^%d%.%-]", "")
		local num = tonumber(cleaned)
		if num then
			self:Set(num, false)
		else
			Refresh()
		end
	end)

	Refresh()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

function Extras.Callout(ctx, props)
	props = props or {}
	local variantKey = props.Variant or props.Type or "Info"
	local style = calloutVariants[variantKey] or calloutVariants.Info

	local root = Primitives.Create("Frame", {
		Name = "Callout",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 14)
	Theme:Bind(root, "BackgroundColor3", style.soft, 0.04)
	local stroke = Primitives.Stroke(root, style.border, 1, 0.1)

	local accentBar = Primitives.Create("Frame", {
		Name = "AccentBar",
		Parent = root,
		Size = UDim2.new(0, 3, 1, -16),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Corner(accentBar, 999)
	Theme:Bind(accentBar, "BackgroundColor3", style.color)

	local inner = Primitives.Create("Frame", {
		Name = "Inner",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Primitives.Create("UIPadding", {
		Parent = inner,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = inner,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})

	local row = Primitives.Create("Frame", {
		Name = "Header",
		Parent = inner,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 3,
	})
	Primitives.Create("UIListLayout", {
		Parent = row,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local iconHandle = Icon.Create({
		Parent = row,
		Icon = props.Icon or style.icon,
		Size = 18,
		Color = style.color,
		LayoutOrder = 1,
	})
	iconHandle.Instance.ZIndex = 4

	local textBlock = Primitives.Create("Frame", {
		Name = "Text",
		Parent = row,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0)
			or UDim2.new(1, props.Dismissable and -58 or -30, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 4,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = textBlock,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Primitives.Create("UIListLayout", {
		Parent = textBlock,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 2),
	})
	local titleLabel = nil
	if props.Title then
		titleLabel = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = textBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(props.Title),
			TextSize = 13,
			FontFace = Fonts.Get("SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 1,
			ZIndex = 4,
		})
		Theme:Bind(titleLabel, "TextColor3", "Text")
	end
	local contentLabel = Primitives.Create("TextLabel", {
		Name = "Content",
		Parent = textBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(props.Content or props.Text or ""),
		TextSize = 12,
		FontFace = Fonts.Get("Regular"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 4,
	})
	Theme:Bind(contentLabel, "TextColor3", "TextSecondary")

	local handle = {
		Kind = "Callout",
		Instance = root,
		Window = ctx.Window,
		Title = props.Title,
		Content = tostring(props.Content or props.Text or ""),
		Variant = variantKey,
	}

	if props.Dismissable then
		local closeBtn = Primitives.IconButton({
			Parent = row,
			Icon = "lucide:x",
			Size = 22,
			IconSize = 12,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			ZIndex = 4,
			OnClick = function()
				handle:SetVisible(false)
			end,
		})
		handle.CloseButton = closeBtn
	end

	if typeof(props.Action) == "table" then
		local btn = Primitives.Button({
			Parent = inner,
			Title = props.Action.Title or "Action",
			Icon = props.Action.Icon,
			Style = props.Action.Style or "Secondary",
			Height = 30,
			TextSize = 12,
			IconSize = 13,
			Radius = 9,
			LayoutOrder = 2,
			ZIndex = 4,
			OnClick = function()
				if typeof(props.Action.OnClick) == "function" then
					Util.SafeCall("Callout.Action", props.Action.OnClick, handle)
				end
			end,
		})
		handle.ActionButton = btn
	end

	function handle:Set(text)
		self.Content = tostring(text or "")
		contentLabel.Text = self.Content
		return self
	end
	function handle:SetTitle(title)
		self.Title = tostring(title or "")
		if titleLabel then
			titleLabel.Text = self.Title
		end
		return self
	end
	function handle:SetVariant(newVariant)
		local v = calloutVariants[newVariant] or calloutVariants.Info
		self.Variant = newVariant
		Theme:Bind(root, "BackgroundColor3", v.soft, 0.04)
		Theme:Bind(stroke, "Color", v.border, 0.1)
		Theme:Bind(accentBar, "BackgroundColor3", v.color)
		iconHandle:Set(props.Icon or v.icon, v.color)
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Extras.KeyValue(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "KeyValue",
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 12)
	Theme:Bind(root, "BackgroundColor3", "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 12),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})
	if props.Icon then
		Icon.Create({
			Parent = root,
			Icon = props.Icon,
			Size = 15,
			Color = props.IconColor or "Accent",
			LayoutOrder = 1,
		})
	end
	local keyLabel = Primitives.Create("TextLabel", {
		Name = "Key",
		Parent = root,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 1, 0) or UDim2.new(0.5, -24, 1, 0),
		Text = tostring(props.Title or props.Key or "Key"),
		TextSize = 13,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 2,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = keyLabel,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Theme:Bind(keyLabel, "TextColor3", "TextSecondary")

	local currentValue = tostring(props.Value or "")
	local valueLabel = Primitives.Create("TextLabel", {
		Name = "Value",
		Parent = root,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = currentValue,
		TextSize = props.Code and 12 or 13,
		FontFace = props.Code and Fonts.Code() or Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 3,
	})
	Theme:Bind(valueLabel, "TextColor3", props.ValueColor or "Text")

	local copyButton = nil
	if props.Copyable then
		copyButton = Primitives.IconButton({
			Parent = root,
			Icon = "lucide:copy",
			Size = 24,
			IconSize = 13,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverColor = "Text",
			LayoutOrder = 4,
			Name = "Copy",
		})
		copyButton.Instance.Activated:Connect(function()
			if currentValue == "" then
				return
			end
			if Filesystem.SetClipboard(currentValue) then
				Haptic.Click()
				copyButton:SetIcon("lucide:check")
				copyButton:SetColor("Success", "Success")
				task.delay(1.2, function()
					if copyButton.Instance and copyButton.Instance.Parent then
						copyButton:SetIcon("lucide:copy")
						copyButton:SetColor("TextMuted", "Text")
					end
				end)
			end
		end)
	end

	local handle = {
		Kind = "KeyValue",
		Instance = root,
		Window = ctx.Window,
		Title = tostring(props.Title or props.Key or "Key"),
		Value = currentValue,
	}
	function handle:SetValue(value)
		currentValue = tostring(value or "")
		self.Value = currentValue
		valueLabel.Text = currentValue
		return self
	end
	function handle:Set(value)
		return self:SetValue(value)
	end
	function handle:SetTitle(title)
		self.Title = tostring(title or "")
		keyLabel.Text = self.Title
		return self
	end
	function handle:SetColor(token)
		Theme:Bind(valueLabel, "TextColor3", token or "Text")
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Extras.RangeSlider(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local minBound = props.Min
	local maxBound = props.Max
	if props.Range then
		if minBound == nil then
			minBound = props.Range[1] or props.Range.Min
		end
		if maxBound == nil then
			maxBound = props.Range[2] or props.Range.Max
		end
	end
	minBound = Util.IsFinite(minBound) and minBound or 0
	maxBound = Util.IsFinite(maxBound) and maxBound or 100
	if maxBound < minBound then
		minBound, maxBound = maxBound, minBound
	end
	local step = Util.IsFinite(props.Step) and props.Step > 0 and props.Step or Util.AutoStep(maxBound - minBound)
	local rawVal = props.Value
	local low = minBound
	local high = maxBound
	if typeof(rawVal) == "table" then
		low = rawVal.Min or rawVal[1] or minBound
		high = rawVal.Max or rawVal[2] or maxBound
	end
	low = Util.RoundToStep(low, minBound, maxBound, step)
	high = Util.RoundToStep(high, minBound, maxBound, step)
	if low > high then
		low, high = high, low
	end
	Base.Init(self, ctx, "RangeSlider", props, { Min = low, Max = high }, "Range")
	self.Min = minBound
	self.Max = maxBound
	self.Step = step
	self.Suffix = props.Suffix or ""
	self.Decimals = props.Decimals
	self.IconColor = props.IconColor or "Accent"
	self.DraggingThumb = nil

	local card = Base.BuildCard(self, {
		RightWidth = 112,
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
		BackgroundTransparency = 0,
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
		TextSize = 12,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
	Theme:Bind(valueLabel, "TextColor3", "Accent")

	local body = Primitives.Create("Frame", {
		Name = "RangeBody",
		Parent = card.Content,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	})
	local rail = Primitives.Create("Frame", {
		Name = "Rail",
		Parent = body,
		Size = UDim2.new(1, 0, 0, 6),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
	})
	Primitives.Corner(rail, 999)
	Theme:Bind(rail, "BackgroundColor3", "Track")

	local fill = Primitives.Create("Frame", {
		Name = "Fill",
		Parent = rail,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Primitives.Corner(fill, 999)
	Theme:Bind(fill, "BackgroundColor3", "Accent")
	Primitives.Gradient(fill, "Accent", "Accent2", 0)

	local function MakeKnob(name)
		local knob = Primitives.Create("Frame", {
			Name = name,
			Parent = body,
			Size = UDim2.fromOffset(18, 18),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 4,
		})
		Primitives.Corner(knob, 999)
		Theme:Bind(knob, "BackgroundColor3", "Knob")
		Primitives.Stroke(knob, "AccentBorder", 2, 0)
		local s = Primitives.Create("UIScale", { Parent = knob, Scale = 1 })
		return knob, s
	end
	local lowKnob, lowScale = MakeKnob("LowKnob")
	local highKnob, highScale = MakeKnob("HighKnob")
	local hitbox = Primitives.Create("TextButton", {
		Name = "RangeHit",
		Parent = body,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	})
	self.Body = body
	self.Hitbox = hitbox

	local function Ratio(val)
		local span = self.Max - self.Min
		if span <= 0 then
			return 0
		end
		return math.clamp((val - self.Min) / span, 0, 1)
	end

	local function ApplyVisual(animate)
		local rLow = Ratio(self.Value.Min)
		local rHigh = Ratio(self.Value.Max)
		local fillPos = UDim2.new(rLow, 0, 0, 0)
		local fillSize = UDim2.new(math.max(rHigh - rLow, 0), 0, 1, 0)
		local pLow = UDim2.new(rLow, 0, 0.5, 0)
		local pHigh = UDim2.new(rHigh, 0, 0.5, 0)
		if animate then
			Anim.Tween(fill, 0.08, { Position = fillPos, Size = fillSize })
			Anim.Tween(lowKnob, 0.08, { Position = pLow })
			Anim.Tween(highKnob, 0.08, { Position = pHigh })
		else
			fill.Position = fillPos
			fill.Size = fillSize
			lowKnob.Position = pLow
			highKnob.Position = pHigh
		end
		valueLabel.Text = Util.FormatNumber(self.Value.Min, self.Decimals)
			.. self.Suffix
			.. " – "
			.. Util.FormatNumber(self.Value.Max, self.Decimals)
			.. self.Suffix
	end

	local function UpdateFromX(x, animate)
		local sizeX = body.AbsoluteSize.X
		if sizeX <= 0 then
			return
		end
		local ratio = math.clamp((x - body.AbsolutePosition.X) / sizeX, 0, 1)
		local val = Util.RoundToStep(self.Min + ratio * (self.Max - self.Min), self.Min, self.Max, self.Step)
		local nextMin, nextMax = self.Value.Min, self.Value.Max
		if self.DraggingThumb == "low" then
			nextMin = math.min(val, nextMax)
		else
			nextMax = math.max(val, nextMin)
		end
		if nextMin == self.Value.Min and nextMax == self.Value.Max then
			return
		end
		self.Value = { Min = nextMin, Max = nextMax }
		self.value = self.Value
		ApplyVisual(animate)
		Base.Notify(self, false, true)
	end

	local drag = Pointer.Bind({
		Target = hitbox,
		CanStart = function()
			return self.Enabled
		end,
		Start = function(_, cursor)
			local sizeX = body.AbsoluteSize.X
			local ratio = sizeX > 0 and math.clamp((cursor.X - body.AbsolutePosition.X) / sizeX, 0, 1) or 0
			local dLow = math.abs(ratio - Ratio(self.Value.Min))
			local dHigh = math.abs(ratio - Ratio(self.Value.Max))
			self.DraggingThumb = dLow <= dHigh and "low" or "high"
			Anim.Scale(self.DraggingThumb == "low" and lowScale or highScale, 1.18, 0.14)
			UpdateFromX(cursor.X, true)
		end,
		Move = function(cursor)
			if self.DraggingThumb then
				UpdateFromX(cursor.X, true)
			end
		end,
		End = function()
			if not self.DraggingThumb then
				return
			end
			Anim.Scale(lowScale, 1, 0.16)
			Anim.Scale(highScale, 1, 0.16)
			self.DraggingThumb = nil
			Haptic.Click()
			Base.Notify(self, false, false)
		end,
	})
	if self.Window then
		self.Window:_Track({
			Disconnect = function()
				drag.Disconnect()
			end,
		})
	end

	function self:Set(value, silent)
		local nLow, nHigh = self.Value.Min, self.Value.Max
		if typeof(value) == "table" then
			nLow = value.Min or value[1] or nLow
			nHigh = value.Max or value[2] or nHigh
		end
		nLow = Util.RoundToStep(nLow, self.Min, self.Max, self.Step)
		nHigh = Util.RoundToStep(nHigh, self.Min, self.Max, self.Step)
		if nLow > nHigh then
			nLow, nHigh = nHigh, nLow
		end
		self.Value = { Min = nLow, Max = nHigh }
		self.value = self.Value
		ApplyVisual(true)
		if not silent then
			Base.Notify(self, false, false)
		end
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return { Min = self.Value.Min, Max = self.Value.Max }
	end

	function self:Deserialize(value)
		if typeof(value) == "table" then
			return {
				Min = tonumber(value.Min or value[1]) or self.Min,
				Max = tonumber(value.Max or value[2]) or self.Max,
			}
		end
		return { Min = self.Min, Max = self.Max }
	end

	function self:OnEnabledChanged(enabled)
		hitbox.Active = enabled
	end

	function self:Destroy()
		drag.Disconnect()
		Base.Destroy(self)
	end

	ApplyVisual(false)
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

function Extras.Sparkline(ctx, props)
	props = props or {}
	local values = {}
	if typeof(props.Values) == "table" then
		for _, v in props.Values do
			values[#values + 1] = tonumber(v) or 0
		end
	end
	local maxPoints = math.max(2, math.floor(props.MaxPoints or 28))
	local suffix = props.Suffix or ""
	local decimals = props.Decimals
	local height = props.Height or 64

	local root = Primitives.Create("Frame", {
		Name = "Sparkline",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Shade(root, 0, 0.08, 90)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})

	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
	})
	if props.Icon then
		Icon.Create({
			Parent = header,
			Icon = props.Icon,
			Size = 15,
			Color = props.Color or "Accent",
			LayoutOrder = 1,
		})
	end
	local titleLabel = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 1, 0) or UDim2.new(1, -110, 1, 0),
		Text = tostring(props.Title or "Metric"),
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 2,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = titleLabel,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Theme:Bind(titleLabel, "TextColor3", "TextSecondary")

	local readout = Primitives.Create("TextLabel", {
		Name = "Readout",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "—",
		TextSize = 13,
		FontFace = Fonts.Get("Bold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Right,
		LayoutOrder = 3,
	})
	Theme:Bind(readout, "TextColor3", props.Color or "Accent")

	local chart = Primitives.Create("Frame", {
		Name = "Chart",
		Parent = root,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	})
	Primitives.Create("UIListLayout", {
		Parent = chart,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 3),
	})

	local colorToken = props.Color or "Accent"
	local handle = {
		Kind = "Sparkline",
		Instance = root,
		Window = ctx.Window,
		Values = values,
		MaxPoints = maxPoints,
		Suffix = suffix,
		Decimals = decimals,
		Title = tostring(props.Title or "Metric"),
	}

	local function Render()
		for _, child in chart:GetChildren() do
			if child:IsA("GuiObject") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		local count = #values
		if count == 0 then
			readout.Text = "—"
			return
		end
		local minV = values[1]
		local maxV = values[1]
		for i = 2, count do
			if values[i] < minV then
				minV = values[i]
			end
			if values[i] > maxV then
				maxV = values[i]
			end
		end
		if props.Min ~= nil then
			minV = math.min(minV, props.Min)
		end
		if props.Max ~= nil then
			maxV = math.max(maxV, props.Max)
		end
		local span = math.max(maxV - minV, 0.0001)
		local totalGap = 3 * (count - 1)
		for i, v in values do
			local ratio = math.clamp((v - minV) / span, 0.08, 1)
			local bar = Primitives.Create("Frame", {
				Name = "Bar_" .. tostring(i),
				Parent = chart,
				Size = UDim2.new(1 / count, -totalGap / count, ratio, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				LayoutOrder = i,
			})
			Primitives.Corner(bar, 3)
			local isLast = i == count
			Theme:Bind(bar, "BackgroundColor3", colorToken, isLast and 0 or 0.45)
			if isLast then
				Primitives.Gradient(bar, colorToken, "Accent2", 90)
			end
		end
		local latest = values[count]
		readout.Text = Util.FormatNumber(latest, decimals) .. suffix
	end

	function handle:Push(value)
		values[#values + 1] = tonumber(value) or 0
		while #values > self.MaxPoints do
			table.remove(values, 1)
		end
		Render()
		return self
	end
	function handle:SetValues(newValues)
		table.clear(values)
		if typeof(newValues) == "table" then
			for _, v in newValues do
				values[#values + 1] = tonumber(v) or 0
			end
		end
		while #values > self.MaxPoints do
			table.remove(values, 1)
		end
		Render()
		return self
	end
	function handle:Set(newValues)
		return self:SetValues(newValues)
	end
	function handle:Clear()
		table.clear(values)
		Render()
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end

	Render()
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

return Extras
