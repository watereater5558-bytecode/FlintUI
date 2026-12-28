local Anim = require("../core/Anim")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Pointer = require("../core/Pointer")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Base = require("./Base")

local Colorpicker = {}
Colorpicker.__index = Colorpicker

local Presets = {
	Color3.fromHex("#0A84FF"),
	Color3.fromHex("#BF5AF2"),
	Color3.fromHex("#FF375F"),
	Color3.fromHex("#FF453A"),
	Color3.fromHex("#FF9F0A"),
	Color3.fromHex("#FFD60A"),
	Color3.fromHex("#30D158"),
	Color3.fromHex("#FFFFFF"),
}

local function BuildStripes(parent, radius, count, baseZIndex)
	local stripes = Primitives.Create("Frame", {
		Name = "Stripes",
		Parent = parent,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(185, 190, 201),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ZIndex = baseZIndex or 1,
	})
	Primitives.Corner(stripes, radius or 0)
	Primitives.Create("UIListLayout", {
		Parent = stripes,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
	})
	for index = 1, count do
		local dark = index % 2 == 0
		Primitives.Create("Frame", {
			Name = "Cell",
			Parent = stripes,
			Size = UDim2.new(1 / count, 0, 1, 0),
			BackgroundColor3 = dark and Color3.fromRGB(48, 52, 62) or Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = dark and 0.58 or 0.32,
			BorderSizePixel = 0,
			LayoutOrder = index,
			ZIndex = (baseZIndex or 1) + 1,
		})
	end
	return stripes
end

local function NormalizeInput(value, fallbackColor)
	if typeof(value) == "table" then
		local color = Util.ToColor3(value.Color or value) or fallbackColor
		local transparency = value.Transparency
		if transparency == nil then
			transparency = value.Alpha ~= nil and (1 - value.Alpha) or nil
		end
		return color, transparency
	end
	return Util.ToColor3(value) or fallbackColor, nil
end

function Colorpicker.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Colorpicker)
	local initialColor = Util.ToColor3(props.Color or props.Value or "#0A84FF") or Color3.fromHex("#0A84FF")
	local initialTransparency = props.Transparency
	if initialTransparency == nil then
		initialTransparency = props.Alpha ~= nil and (1 - props.Alpha) or 0
	end
	initialTransparency = Util.Clamp(tonumber(initialTransparency) or 0, 0, 1)
	Base.Init(self, ctx, "Colorpicker", props, initialColor, "Color")
	self.DefaultValue = {
		Color = initialColor,
		Transparency = initialTransparency,
	}
	self.IconColor = props.IconColor or "Accent"
	self.Transparency = initialTransparency
	self.Open = false
	self.IsTransparent = props.IsTransparent ~= false
	local h, s, v = initialColor:ToHSV()
	self.H = h
	self.S = s
	self.V = v

	local card = Base.BuildCard(self, {
		RightWidth = 50,
		RightHeight = 36,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Body = true,
		BodyVisible = false,
	})
	card.Body.Visible = true

	local swatch = Primitives.Create("TextButton", {
		Name = "Swatch",
		Parent = card.Right,
		Size = UDim2.fromOffset(42, 32),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 4,
	})
	Primitives.Corner(swatch, 10)
	Theme:Bind(swatch, "BackgroundColor3", "Field")
	local swatchStroke = Primitives.Stroke(swatch, "FieldBorder", 1, 0)
	BuildStripes(swatch, 10, 8, 4)
	local colorLayer = Primitives.Create("Frame", {
		Name = "ColorLayer",
		Parent = swatch,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = initialColor,
		BackgroundTransparency = initialTransparency,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	Primitives.Corner(colorLayer, 10)
	local swatchScale = Primitives.Create("UIScale", {
		Parent = swatch,
		Scale = 1,
	})
	self.Swatch = swatch
	self.SwatchStroke = swatchStroke
	self.ColorLayer = colorLayer
	self.SwatchScale = swatchScale

	local picker = Primitives.Create("Frame", {
		Name = "Picker",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
	})
	Primitives.Create("UIListLayout", {
		Parent = picker,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local pickerScale = Primitives.Create("UIScale", {
		Parent = picker,
		Scale = 1,
	})
	self.Picker = picker
	self.PickerScale = pickerScale

	local saturationArea = Primitives.Create("Frame", {
		Name = "SaturationValue",
		Parent = picker,
		Size = UDim2.new(1, 0, 0, 150),
		BackgroundColor3 = Color3.fromHSV(self.H, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 1,
		Active = true,
		ZIndex = 3,
	})
	Primitives.Corner(saturationArea, 12)
	local whiteOverlay = Primitives.Create("Frame", {
		Name = "WhiteOverlay",
		Parent = saturationArea,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 4,
	})
	Primitives.Corner(whiteOverlay, 12)
	Primitives.Create("UIGradient", {
		Parent = whiteOverlay,
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 0,
	})
	local blackOverlay = Primitives.Create("Frame", {
		Name = "BlackOverlay",
		Parent = saturationArea,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 5,
	})
	Primitives.Corner(blackOverlay, 12)
	Primitives.Create("UIGradient", {
		Parent = blackOverlay,
		Color = ColorSequence.new(Color3.new(0, 0, 0)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Rotation = 90,
	})
	local svCursor = Primitives.Create("Frame", {
		Name = "Cursor",
		Parent = saturationArea,
		Size = UDim2.fromOffset(16, 16),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(self.S, 1 - self.V),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	Primitives.Corner(svCursor, 999)
	local svCursorStroke = Primitives.Stroke(svCursor, "White", 2, 0)
	Primitives.Shadow(svCursor, "Shadow", 8, 0, 0, 0, 0.2)
	self.SaturationArea = saturationArea
	self.SVCursor = svCursor
	self.SVStroke = svCursorStroke

	local hueWrap = Primitives.Create("Frame", {
		Name = "Hue",
		Parent = picker,
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	})
	local hueBar = Primitives.Create("Frame", {
		Name = "HueBar",
		Parent = hueWrap,
		Size = UDim2.new(1, 0, 0, 14),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	})
	Primitives.Corner(hueBar, 999)
	Primitives.Create("UIGradient", {
		Parent = hueBar,
		Rotation = 0,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
			ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
			ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
			ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
		}),
	})
	local hueCursor = Primitives.Create("Frame", {
		Name = "HueCursor",
		Parent = hueWrap,
		Size = UDim2.fromOffset(8, 20),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(self.H, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	Primitives.Corner(hueCursor, 999)
	Primitives.Stroke(hueCursor, "GlassEdge", 1, 0.65)
	Primitives.Shadow(hueCursor, "Shadow", 6, 0, 0, 0, 0.2)
	local hueHit = Primitives.Create("TextButton", {
		Name = "HueHit",
		Parent = hueWrap,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
	})
	self.HueWrap = hueWrap
	self.HueCursor = hueCursor
	self.HueHit = hueHit

	local alphaWrap = Primitives.Create("Frame", {
		Name = "Alpha",
		Parent = picker,
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Visible = self.IsTransparent,
	})
	local alphaBar = Primitives.Create("Frame", {
		Name = "AlphaBar",
		Parent = alphaWrap,
		Size = UDim2.new(1, 0, 0, 14),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	})
	Primitives.Corner(alphaBar, 999)
	BuildStripes(alphaBar, 999, 24, 2)
	local alphaTint = Primitives.Create("Frame", {
		Name = "Tint",
		Parent = alphaBar,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = initialColor,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	Primitives.Corner(alphaTint, 999)
	local alphaGradient = Primitives.Create("UIGradient", {
		Parent = alphaTint,
		Rotation = 0,
		Color = ColorSequence.new(initialColor),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})
	local alphaCursor = Primitives.Create("Frame", {
		Name = "AlphaCursor",
		Parent = alphaWrap,
		Size = UDim2.fromOffset(8, 20),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1 - self.Transparency, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 8,
	})
	Primitives.Corner(alphaCursor, 999)
	Primitives.Stroke(alphaCursor, "GlassEdge", 1, 0.65)
	Primitives.Shadow(alphaCursor, "Shadow", 6, 0, 0, 0, 0.2)
	local alphaHit = Primitives.Create("TextButton", {
		Name = "AlphaHit",
		Parent = alphaWrap,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 9,
	})
	self.AlphaWrap = alphaWrap
	self.AlphaTint = alphaTint
	self.AlphaGradient = alphaGradient
	self.AlphaCursor = alphaCursor
	self.AlphaHit = alphaHit

	local bottomRow = Primitives.Create("Frame", {
		Name = "BottomRow",
		Parent = picker,
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 4,
	})
	Primitives.Create("UIListLayout", {
		Parent = bottomRow,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})
	local hexField = Primitives.Create("Frame", {
		Name = "HexField",
		Parent = bottomRow,
		Size = UDim2.fromOffset(108, 34),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	Primitives.Corner(hexField, 10)
	Theme:Bind(hexField, "BackgroundColor3", "Field")
	local hexStroke = Primitives.Stroke(hexField, "FieldBorder", 1, 0)
	local hexBox = Primitives.Create("TextBox", {
		Name = "HexBox",
		Parent = hexField,
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = Util.ToHex(initialColor),
		PlaceholderText = "#RRGGBB",
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 12,
		FontFace = Fonts.Get("SemiBold"),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		TextEditable = self.Enabled,
		ZIndex = 3,
	})
	Theme:Bind(hexBox, "TextColor3", "Text")
	Theme:Bind(hexBox, "PlaceholderColor3", "Placeholder")
	self.HexField = hexField
	self.HexStroke = hexStroke
	self.HexBox = hexBox

	local presetsFrame = Primitives.Create("Frame", {
		Name = "Presets",
		Parent = bottomRow,
		Size = UDim2.new(1, -116, 0, 34),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 2,
	})
	Primitives.Create("UIListLayout", {
		Parent = presetsFrame,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
	})
	local presetButtons = {}
	for index, preset in Presets do
		local presetButton = Primitives.Create("TextButton", {
			Name = "Preset",
			Parent = presetsFrame,
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = preset,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = index,
		})
		Primitives.Corner(presetButton, 999)
		Primitives.Stroke(presetButton, "GlassEdge", 1, 0.78)
		presetButton.Activated:Connect(function()
			if not self.Enabled then
				return
			end
			Haptic.Click()
			self:Set(preset, nil, false)
		end)
		presetButtons[#presetButtons + 1] = presetButton
	end

	local function SetHexStroke(token)
		local resolved = Theme:Get(token)
		Anim.Tween(hexStroke, 0.14, {
			Color = resolved.Color,
			Transparency = resolved.Transparency,
		})
	end

	function self:_CurrentColor()
		return Color3.fromHSV(self.H, self.S, self.V)
	end

	function self:_Refresh(updateHex)
		local color = self:_CurrentColor()
		saturationArea.BackgroundColor3 = Color3.fromHSV(self.H, 1, 1)
		svCursor.Position = UDim2.new(self.S, 0, 1 - self.V, 0)
		hueCursor.Position = UDim2.new(self.H, 0, 0.5, 0)
		alphaTint.BackgroundColor3 = color
		alphaGradient.Color = ColorSequence.new(color)
		alphaCursor.Position = UDim2.new(1 - self.Transparency, 0, 0.5, 0)
		colorLayer.BackgroundColor3 = color
		colorLayer.BackgroundTransparency = self.Transparency
		if updateHex ~= false then
			hexBox.Text = Util.ToHex(color)
		end
	end

	function self:_Commit(silent)
		local color = self:_CurrentColor()
		local changed = color ~= self.Value or self.Transparency ~= self._LastTransparency
		self.Value = color
		self.value = color
		self._LastTransparency = self.Transparency
		self:_Refresh(true)
		if changed or not silent then
			Base.Notify(self, silent, self.Transparency)
		end
	end

	function self:_SetSV(cursor)
		local position = saturationArea.AbsolutePosition
		local size = saturationArea.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			return
		end
		self.S = math.clamp((cursor.X - position.X) / size.X, 0, 1)
		self.V = math.clamp(1 - (cursor.Y - position.Y) / size.Y, 0, 1)
		self:_Commit(false)
	end

	function self:_SetHue(cursor)
		local position = hueWrap.AbsolutePosition
		local size = hueWrap.AbsoluteSize
		if size.X <= 0 then
			return
		end
		self.H = math.clamp((cursor.X - position.X) / size.X, 0, 1)
		self:_Commit(false)
	end

	function self:_SetAlpha(cursor)
		local position = alphaWrap.AbsolutePosition
		local size = alphaWrap.AbsoluteSize
		if size.X <= 0 then
			return
		end
		local alpha = math.clamp((cursor.X - position.X) / size.X, 0, 1)
		self.Transparency = 1 - alpha
		self:_Commit(false)
	end

	local function BindArea(target, handler)
		local drag = Pointer.Bind({
			Target = target,
			CanStart = function()
				return self.Enabled
			end,
			Start = function(_, cursor)
				handler(cursor)
			end,
			Move = function(cursor)
				handler(cursor)
			end,
			End = function()
				Haptic.Click()
				self:_Commit(true)
			end,
		})
		self._Drags = self._Drags or {}
		self._Drags[#self._Drags + 1] = drag
		if self.Window then
			self.Window:_Track({
				Disconnect = function()
					drag.Disconnect()
				end,
			})
		end
		return drag
	end

	BindArea(saturationArea, function(cursor)
		self:_SetSV(cursor)
	end)
	BindArea(hueHit, function(cursor)
		self:_SetHue(cursor)
	end)
	BindArea(alphaHit, function(cursor)
		self:_SetAlpha(cursor)
	end)

	local function SetOpen(self, open)
		open = open == true and self.Enabled
		if self.Open == open then
			return
		end
		self.Open = open
		if open then
			picker.Visible = true
			pickerScale.Scale = 0.96
			Anim.Scale(pickerScale, 1, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local accent = Theme:Get("AccentBorder")
			Anim.Tween(swatchStroke, 0.16, {
				Color = accent.Color,
				Transparency = accent.Transparency,
			})
			self:_Refresh(true)
		else
			picker.Visible = false
			local border = Theme:Get("FieldBorder")
			Anim.Tween(swatchStroke, 0.16, {
				Color = border.Color,
				Transparency = border.Transparency,
			})
		end
	end
	self.SetOpen = SetOpen

	swatch.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		Haptic.Click()
		SetOpen(self, not self.Open)
	end)
	swatch.MouseEnter:Connect(function()
		if self.Enabled then
			Anim.Scale(swatchScale, 1.05, 0.16)
		end
	end)
	swatch.MouseLeave:Connect(function()
		Anim.Scale(swatchScale, 1, 0.16)
	end)
	hexBox.Focused:Connect(function()
		SetHexStroke("FieldFocus")
	end)
	hexBox.FocusLost:Connect(function()
		if not self.Enabled then
			hexBox.Text = Util.ToHex(self.Value)
			SetHexStroke("FieldBorder")
			return
		end
		local color = Util.ToColor3(hexBox.Text)
		if color then
			Haptic.Click()
			self:Set(color, nil, false)
			SetHexStroke("FieldBorder")
		else
			Haptic.Error()
			hexBox.Text = Util.ToHex(self.Value)
			SetHexStroke("Danger")
			task.delay(0.6, function()
				if self.HexBox and self.HexBox.Parent then
					SetHexStroke("FieldBorder")
				end
			end)
		end
	end)

	function self:Set(value, transparency, silent)
		local color, tableTransparency = NormalizeInput(value, self.Value)
		if tableTransparency ~= nil then
			transparency = tableTransparency
		end
		if transparency ~= nil then
			self.Transparency = Util.Clamp(tonumber(transparency) or self.Transparency, 0, 1)
		end
		local h, s, v = color:ToHSV()
		if s == 0 then
			h = self.H
		end
		self.H, self.S, self.V = h, s, v
		local changed = color ~= self.Value or self.Transparency ~= self._LastTransparency
		self.Value = color
		self.value = color
		self._LastTransparency = self.Transparency
		self:_Refresh(true)
		if changed or not silent then
			Base.Notify(self, silent, self.Transparency)
		end
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:Reset()
		self:Set(Util.DeepCopy(self.DefaultValue), nil, true)
		return self
	end

	function self:GetTransparency()
		return self.Transparency
	end

	function self:Serialize()
		return {
			Color = Util.ToHex(self.Value),
			Transparency = self.Transparency,
		}
	end

	function self:Deserialize(value)
		if typeof(value) == "table" then
			return {
				Color = Util.ToColor3(value.Color) or self.Value,
				Transparency = value.Transparency,
			}
		end
		return {
			Color = Util.ToColor3(value) or self.Value,
			Transparency = self.Transparency,
		}
	end

	function self:OnEnabledChanged(enabled)
		swatch.Active = enabled
		hexBox.TextEditable = enabled
		if not enabled then
			SetOpen(self, false)
		end
	end

	local themeConnection = Theme.OnChange:Connect(function()
		if self._Destroyed then
			return
		end
		local resolved = Theme:Get(self.Open and "AccentBorder" or "FieldBorder")
		swatchStroke.Color = resolved.Color
		swatchStroke.Transparency = resolved.Transparency
	end)
	if self.Window then
		self.Window:_Track(themeConnection)
	end

	function self:Destroy()
		if themeConnection then
			themeConnection:Disconnect()
			themeConnection = nil
		end
		if self._Drags then
			for _, drag in self._Drags do
				drag.Disconnect()
			end
			table.clear(self._Drags)
		end
		Base.Destroy(self)
	end

	self._LastTransparency = self.Transparency
	self:_Refresh(true)
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Colorpicker
