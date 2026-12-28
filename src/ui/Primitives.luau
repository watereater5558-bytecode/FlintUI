local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Theme = require("../core/Theme")
local Util = require("../core/Util")

local Primitives = {}

function Primitives.Create(className, properties, children)
	local object = Instance.new(className)
	local parent = nil
	if properties then
		for key, value in properties do
			if key == "Parent" then
				parent = value
			else
				pcall(function()
					object[key] = value
				end)
			end
		end
	end
	if children then
		for _, child in children do
			if child then
				child.Parent = object
			end
		end
	end
	if parent then
		object.Parent = parent
	end
	return object
end

function Primitives.Corner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 0)
	corner.Parent = instance
	return corner
end

function Primitives.Stroke(instance, token, thickness, extra, applyMode)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = applyMode or Enum.ApplyStrokeMode.Border
	stroke.Thickness = thickness or 1
	pcall(function()
		stroke.LineJoinMode = Enum.LineJoinMode.Round
	end)
	stroke.Parent = instance
	Theme:Bind(stroke, "Color", token or "CardBorder", extra or 0)
	return stroke
end

function Primitives.Gradient(instance, first, second, rotation, extra, transparencyRamp)
	local gradient = Instance.new("UIGradient")
	gradient.Parent = instance
	Theme:BindGradient(gradient, first or "Accent", second or "Accent2", rotation or 90, extra or 0, transparencyRamp)
	return gradient
end

function Primitives.GradientFill(instance, first, second, rotation, transparencyToken, extra)
	instance.BackgroundColor3 = Color3.new(1, 1, 1)
	local gradient = Instance.new("UIGradient")
	gradient.Parent = instance
	Theme:BindGradient(gradient, first or "PanelTop", second or "PanelBottom", rotation or 120, extra or 0)
	if transparencyToken then
		Theme:Bind(instance, "BackgroundTransparency", transparencyToken, extra or 0)
	end
	return gradient
end

function Primitives.AddGradientBackground(parent, radius, first, second, rotation, transparencyToken, zIndex)
	local bg = Instance.new("Frame")
	bg.Name = "GradientBg"
	bg.Size = UDim2.fromScale(1, 1)
	bg.Position = UDim2.fromScale(0, 0)
	bg.BackgroundColor3 = Color3.new(1, 1, 1)
	bg.BackgroundTransparency = 0
	bg.BorderSizePixel = 0
	bg.Active = false
	bg.ZIndex = zIndex or 0
	bg.Parent = parent
	if radius and radius > 0 then
		Primitives.Corner(bg, radius)
	end
	local gradient = Primitives.GradientFill(bg, first, second, rotation, transparencyToken)
	return bg, gradient
end

function Primitives.Shade(instance, topTransparency, bottomTransparency, rotation)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, topTransparency or 0),
		NumberSequenceKeypoint.new(1, bottomTransparency or 0),
	})
	gradient.Rotation = rotation or 90
	gradient.Parent = instance
	return gradient
end

function Primitives.AddBlurLayer(parent, radius, strength, zIndex)
	if not Capabilities.UIBlur then
		return nil, nil
	end
	local layer = Instance.new("Frame")
	layer.Name = "BlurLayer"
	layer.BackgroundTransparency = 1
	layer.BorderSizePixel = 0
	layer.Size = UDim2.fromScale(1, 1)
	layer.Position = UDim2.fromScale(0, 0)
	layer.Active = false
	layer.ZIndex = zIndex or parent.ZIndex
	layer.Parent = parent
	Primitives.Corner(layer, radius or 0)
	local ok, blur = pcall(Instance.new, "UIBlur")
	if not ok or not blur then
		layer:Destroy()
		return nil, nil
	end
	pcall(function()
		blur.Strength = strength or "Medium"
		blur.Color = Color3.new(1, 1, 1)
		blur.Transparency = 0
		blur.Parent = layer
	end)
	return layer, blur
end

function Primitives.Shadow(instance, token, blur, offsetY, spreadX, spreadY, transparency)
	if not Capabilities.UIShadow then
		return nil
	end
	local ok, shadow = pcall(Instance.new, "UIShadow")
	if not ok or not shadow then
		return nil
	end
	local configured = pcall(function()
		shadow.BlurRadius = UDim.new(0, blur or 32)
		shadow.Offset = UDim.new(0, 0, 0, offsetY or 14)
		shadow.Spread = UDim.new(0, spreadX or 0, 0, spreadY or 0)
		shadow.ZIndex = -1
		shadow.Parent = instance
	end)
	if not configured then
		pcall(shadow.Destroy, shadow)
		return nil
	end
	Theme:Bind(shadow, "Color", token or "Shadow", transparency or 0)
	return shadow
end

function Primitives.AddSheen(frame, radius, topTransparency, zIndex)
	local sheen = Instance.new("Frame")
	sheen.Name = "Sheen"
	sheen.BackgroundColor3 = Color3.new(1, 1, 1)
	sheen.BackgroundTransparency = 0
	sheen.BorderSizePixel = 0
	sheen.Size = UDim2.new(1, 0, 0.46, 0)
	sheen.Position = UDim2.fromScale(0, 0)
	sheen.Active = false
	sheen.ZIndex = zIndex or ((frame.ZIndex or 1) + 1)
	sheen.Parent = frame
	Primitives.Corner(sheen, radius or 0)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, topTransparency or 0.88),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Rotation = 90
	gradient.Parent = sheen
	return sheen
end

function Primitives.GlassPanel(options)
	options = options or {}
	local radius = options.Radius or 20
	local frame = Primitives.Create(options.ClassName or "Frame", {
		Name = options.Name or "Glass",
		Size = options.Size or UDim2.fromScale(1, 1),
		Position = options.Position,
		AnchorPoint = options.AnchorPoint,
		AutomaticSize = options.AutomaticSize,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = options.ClipsDescendants == true,
		Visible = options.Visible,
		ZIndex = options.ZIndex or 1,
		LayoutOrder = options.LayoutOrder,
		Active = options.Active == true,
	})
	Primitives.Corner(frame, radius)
	local stroke =
		Primitives.Stroke(frame, options.Stroke or "CardBorder", options.StrokeThickness or 1, options.StrokeExtra or 0)
	if options.GradientTop and options.GradientBottom then
		if frame:IsA("CanvasGroup") then
			frame.BackgroundTransparency = 1
			Primitives.AddGradientBackground(
				frame,
				radius,
				options.GradientTop,
				options.GradientBottom,
				options.GradientRotation or 115,
				options.Fill or "Panel",
				0
			)
		else
			Primitives.GradientFill(
				frame,
				options.GradientTop,
				options.GradientBottom,
				options.GradientRotation or 115,
				options.Fill or "Panel"
			)
		end
	else
		Theme:Bind(frame, "BackgroundColor3", options.Fill or "Panel")
	end
	local layers = {
		Frame = frame,
		Stroke = stroke,
		Blur = nil,
		BlurObject = nil,
		Sheen = nil,
		Shadow = nil,
	}
	if options.Blur ~= false then
		layers.Blur, layers.BlurObject =
			Primitives.AddBlurLayer(frame, radius, options.BlurStrength or "Medium", frame.ZIndex)
	end
	if options.Sheen ~= false then
		layers.Sheen = Primitives.AddSheen(frame, radius, options.SheenTop or 0.9, frame.ZIndex + 1)
	end
	if options.Shadow ~= false then
		layers.Shadow = Primitives.Shadow(
			frame,
			options.ShadowToken or "Shadow",
			options.ShadowBlur or 36,
			options.ShadowOffsetY or 16,
			options.SpreadX,
			options.SpreadY,
			options.ShadowTransparency or 0.25
		)
	end
	if options.Parent then
		frame.Parent = options.Parent
	end
	return frame, stroke, layers
end

function Primitives.Card(options)
	options = options or {}
	local clickable = options.Clickable == true
	local card = Primitives.Create(clickable and "TextButton" or "Frame", {
		Name = options.Name or "Card",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = clickable and "" or nil,
		AutoButtonColor = false,
		ClipsDescendants = false,
		LayoutOrder = options.LayoutOrder,
		Visible = options.Visible,
		Active = options.Active == true or clickable,
	})
	Primitives.Corner(card, options.Radius or 16)
	Theme:Bind(card, "BackgroundColor3", options.Fill or "Card")
	local stroke = Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.Shade(card, 0, 0.08, 90)
	if options.Parent then
		card.Parent = options.Parent
	end
	Primitives.Create("UIPadding", {
		Parent = card,
		PaddingTop = UDim.new(0, options.PaddingY or 12),
		PaddingBottom = UDim.new(0, options.PaddingY or 12),
		PaddingLeft = UDim.new(0, options.PaddingX or 16),
		PaddingRight = UDim.new(0, options.PaddingX or 16),
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = card,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, options.Gap or 8),
	})

	local result = {
		Instance = card,
		Content = content,
		Header = nil,
		TitleBlock = nil,
		Title = nil,
		Description = nil,
		Icon = nil,
		IconBadge = nil,
		Right = nil,
		Body = nil,
		Stroke = stroke,
		HoverState = {
			hovered = false,
			disabled = false,
		},
	}

	local titleText = options.Title
	local descText = options.Description
	local hasIcon = options.Icon ~= nil and options.Icon ~= ""
	local hasHeader = titleText ~= nil or descText ~= nil or hasIcon or (options.RightWidth or 0) > 0
	if hasHeader then
		local header = Primitives.Create("Frame", {
			Name = "Header",
			Parent = content,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
		})
		Primitives.Create("UIListLayout", {
			Parent = header,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
		})
		result.Header = header
		local iconWidth = 0
		local rightWidth = options.RightWidth or 0
		if hasIcon then
			local badge = Primitives.Create("Frame", {
				Name = "IconBadge",
				Parent = header,
				Size = UDim2.fromOffset(options.IconBadgeSize or 34, options.IconBadgeSize or 34),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 1,
				ZIndex = 2,
			})
			Primitives.Corner(badge, 10)
			Theme:Bind(badge, "BackgroundColor3", options.IconBackground or "AccentSoft", 0.04)
			local iconHandle = Icon.Create({
				Parent = badge,
				Icon = options.Icon,
				Size = options.IconSize or 18,
				Color = options.IconColor or "Accent",
				Name = "Icon",
			})
			iconHandle.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
			iconHandle.Instance.Position = UDim2.fromScale(0.5, 0.5)
			iconHandle.Instance.ZIndex = 3
			result.Icon = iconHandle
			result.IconBadge = badge
			iconWidth = options.IconBadgeSize or 34
		end
		local gapCount = (hasIcon and 1 or 0) + (rightWidth > 0 and 1 or 0)
		local titleBlock = Primitives.Create("Frame", {
			Name = "TitleBlock",
			Parent = header,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0)
				or UDim2.new(1, -(iconWidth + rightWidth + gapCount * 10), 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			ZIndex = 2,
		})
		if Capabilities.UIFlexItem then
			Primitives.Create("UIFlexItem", {
				Parent = titleBlock,
				FlexMode = Enum.UIFlexMode.Fill,
			})
		end
		result.TitleBlock = titleBlock
		Primitives.Create("UIListLayout", {
			Parent = titleBlock,
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 2),
		})
		if titleText ~= nil then
			local title = Primitives.Create("TextLabel", {
				Name = "Title",
				Parent = titleBlock,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = tostring(titleText),
				TextSize = options.TitleSize or 15,
				FontFace = Fonts.Get(options.TitleWeight or "SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextWrapped = true,
				LayoutOrder = 1,
				ZIndex = 2,
			})
			Theme:Bind(title, "TextColor3", options.TitleColor or "Text")
			result.Title = title
		end
		if descText ~= nil and descText ~= "" then
			local description = Primitives.Create("TextLabel", {
				Name = "Description",
				Parent = titleBlock,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = tostring(descText),
				TextSize = options.DescriptionSize or 12,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true,
				LayoutOrder = 2,
				ZIndex = 2,
			})
			Theme:Bind(description, "TextColor3", "TextSecondary")
			result.Description = description
		end
		if rightWidth > 0 then
			local right = Primitives.Create("Frame", {
				Name = "Right",
				Parent = header,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, rightWidth, 0, options.RightHeight or 36),
				LayoutOrder = 3,
				ZIndex = 3,
			})
			result.Right = right
		end
	end
	if options.Body then
		local body = Primitives.Create("Frame", {
			Name = "Body",
			Parent = content,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Visible = options.BodyVisible ~= false,
			ZIndex = 2,
		})
		result.Body = body
	end
	if options.Hover ~= false then
		Primitives.WireCard(card, stroke, result.HoverState)
	end
	return result
end

function Primitives.WireCard(card, stroke, state)
	state = state or {
		hovered = false,
		disabled = false,
	}
	card.Active = true
	local function ApplyHover(hovered, instant)
		state.hovered = hovered
		local active = hovered and not state.disabled
		local fill = Theme:Get(active and "CardHover" or "Card")
		local border = Theme:Get(active and "CardBorderHover" or "CardBorder")
		if instant then
			card.BackgroundColor3 = fill.Color
			card.BackgroundTransparency = fill.Transparency
			stroke.Color = border.Color
			stroke.Transparency = border.Transparency
		else
			Anim.Tween(card, 0.18, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = fill.Transparency,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			Anim.Tween(stroke, 0.18, {
				Color = border.Color,
				Transparency = border.Transparency,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end
	state.ApplyHover = ApplyHover
	card.MouseEnter:Connect(function()
		if state.hovered then
			return
		end
		ApplyHover(true, false)
	end)
	card.MouseLeave:Connect(function()
		if not state.hovered then
			return
		end
		ApplyHover(false, false)
	end)
	return state
end

function Primitives.SetDim(label, dim, baseTransparency)
	if not label then
		return
	end
	Anim.Tween(label, 0.18, {
		TextTransparency = math.clamp((baseTransparency or 0) + (dim and 0.42 or 0), 0, 1),
	})
end

local buttonStyles = {
	Primary = {
		fill = "Accent",
		hoverFill = "Accent2",
		text = "TextOnAccent",
		hoverText = "TextOnAccent",
		icon = "TextOnAccent",
		hoverIcon = "TextOnAccent",
		stroke = "AccentBorder",
		hoverStroke = "TextOnAccent",
		hoverStrokeExtra = 0.35,
	},
	Secondary = {
		fill = "Button",
		hoverFill = "ButtonHover",
		text = "Text",
		hoverText = "Text",
		icon = "Text",
		hoverIcon = "Text",
		stroke = "ButtonBorder",
		hoverStroke = "CardBorderHover",
		hoverStrokeExtra = 0,
	},
	Glass = {
		fill = "Button",
		hoverFill = "ButtonHover",
		text = "Text",
		hoverText = "Text",
		icon = "Text",
		hoverIcon = "Text",
		stroke = "ButtonBorder",
		hoverStroke = "CardBorderHover",
		hoverStrokeExtra = 0,
	},
	Ghost = {
		fill = "White",
		fillExtra = 1,
		hoverFill = "Card",
		hoverFillExtra = 0,
		text = "TextSecondary",
		hoverText = "Text",
		icon = "TextSecondary",
		hoverIcon = "Text",
		stroke = "White",
		strokeExtra = 1,
		hoverStroke = "CardBorder",
		hoverStrokeExtra = 0,
	},
	Danger = {
		fill = "DangerSoft",
		hoverFill = "Danger",
		text = "Danger",
		hoverText = "TextOnAccent",
		icon = "Danger",
		hoverIcon = "TextOnAccent",
		stroke = "DangerBorder",
		hoverStroke = "Danger",
		hoverStrokeExtra = 0,
	},
	Success = {
		fill = "SuccessSoft",
		hoverFill = "Success",
		text = "Success",
		hoverText = "TextOnAccent",
		icon = "Success",
		hoverIcon = "TextOnAccent",
		stroke = "SuccessBorder",
		hoverStroke = "Success",
		hoverStrokeExtra = 0,
	},
}

function Primitives.Button(options)
	options = options or {}
	local styleName = options.Style or options.Variant or "Secondary"
	local style = buttonStyles[styleName] or buttonStyles.Secondary
	local height = options.Height or 40
	local fullWidth = options.FullWidth == true
	local button = Primitives.Create("TextButton", {
		Name = options.Name or "Button",
		Size = options.Size or (fullWidth and UDim2.new(1, 0, 0, height) or UDim2.new(0, 0, 0, height)),
		AutomaticSize = (not fullWidth and options.Size == nil) and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
		Active = options.Enabled ~= false,
		Visible = options.Visible,
		LayoutOrder = options.LayoutOrder,
		ZIndex = options.ZIndex,
	})
	Primitives.Corner(button, options.Radius or 12)
	Theme:Bind(button, "BackgroundColor3", style.fill, style.fillExtra or 0)
	local stroke = Primitives.Stroke(button, style.stroke, 1, style.strokeExtra or 0)
	if options.Gradient ~= false then
		Primitives.Shade(button, 0, 0.08, 90)
	end
	local scale = Primitives.Create("UIScale", {
		Parent = button,
		Scale = 1,
	})
	local container = Primitives.Create("Frame", {
		Name = "Content",
		Parent = button,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = fullWidth and UDim2.fromScale(1, 1) or UDim2.new(0, 0, 1, 0),
		AutomaticSize = fullWidth and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		ZIndex = (options.ZIndex or 1) + 1,
	})
	Primitives.Create("UIListLayout", {
		Parent = container,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 7),
	})
	Primitives.Create("UIPadding", {
		Parent = button,
		PaddingLeft = UDim.new(0, options.PaddingX or 14),
		PaddingRight = UDim.new(0, options.PaddingX or 14),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	})
	local handle = {
		Instance = button,
		Container = container,
		Stroke = stroke,
		Scale = scale,
		Style = styleName,
		Enabled = options.Enabled ~= false,
		Hovered = false,
		Label = nil,
		Icon = nil,
	}
	local iconHandle = nil
	if options.Icon ~= nil and options.Icon ~= "" then
		iconHandle = Icon.Create({
			Parent = container,
			Icon = options.Icon,
			Size = options.IconSize or 16,
			Color = style.icon,
			LayoutOrder = 1,
			Name = "Icon",
		})
		handle.Icon = iconHandle
	end
	if options.Title ~= nil and options.Title ~= "" then
		local label = Primitives.Create("TextLabel", {
			Name = "Label",
			Parent = container,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = tostring(options.Title),
			TextSize = options.TextSize or 14,
			FontFace = Fonts.Get(options.Weight or "SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = 2,
			ZIndex = (options.ZIndex or 1) + 2,
		})
		Theme:Bind(label, "TextColor3", style.text)
		handle.Label = label
	end
	local function ApplyBase(instant)
		local fill = Theme:Get(style.fill)
		local fillTransparency =
			math.clamp(fill.Transparency + (style.fillExtra or 0) + (handle.Enabled and 0 or 0.28), 0, 1)
		local border = Theme:Get(style.stroke)
		local borderTransparency =
			math.clamp(border.Transparency + (style.strokeExtra or 0) + (handle.Enabled and 0 or 0.3), 0, 1)
		if instant then
			button.BackgroundColor3 = fill.Color
			button.BackgroundTransparency = fillTransparency
			stroke.Color = border.Color
			stroke.Transparency = borderTransparency
		else
			Anim.Tween(button, 0.16, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = fillTransparency,
			})
			Anim.Tween(stroke, 0.16, {
				Color = border.Color,
				Transparency = borderTransparency,
			})
		end
	end
	local function ApplyHover(hovered, instant)
		handle.Hovered = hovered
		if not handle.Enabled then
			ApplyBase(instant)
			return
		end
		local active = hovered == true
		local fill = Theme:Get(active and style.hoverFill or style.fill)
		local fillTransparency = math.clamp(
			fill.Transparency + (active and (style.hoverFillExtra or style.fillExtra or 0) or (style.fillExtra or 0)),
			0,
			1
		)
		local border = Theme:Get(active and style.hoverStroke or style.stroke)
		local borderTransparency = math.clamp(
			border.Transparency + (active and (style.hoverStrokeExtra or 0) or (style.strokeExtra or 0)),
			0,
			1
		)
		local text = Theme:Get(active and style.hoverText or style.text)
		if instant then
			button.BackgroundColor3 = fill.Color
			button.BackgroundTransparency = fillTransparency
			stroke.Color = border.Color
			stroke.Transparency = borderTransparency
			if handle.Label then
				handle.Label.TextColor3 = text.Color
				handle.Label.TextTransparency = text.Transparency
			end
		else
			Anim.Tween(button, 0.16, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = fillTransparency,
			})
			Anim.Tween(stroke, 0.16, {
				Color = border.Color,
				Transparency = borderTransparency,
			})
			if handle.Label then
				Anim.Tween(handle.Label, 0.16, {
					TextColor3 = text.Color,
					TextTransparency = text.Transparency,
				})
			end
		end
		if handle.Icon then
			handle.Icon:SetColor(active and style.hoverIcon or style.icon)
		end
	end
	handle.ApplyBase = ApplyBase
	button.MouseEnter:Connect(function()
		if handle.Enabled then
			ApplyHover(true, false)
			Anim.Scale(scale, 1.025, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
	end)
	button.MouseLeave:Connect(function()
		ApplyHover(false, false)
		Anim.Scale(scale, 1, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end)
	button.InputBegan:Connect(function(input)
		if not handle.Enabled then
			return
		end
		if Util.IsClickInput(input) then
			Anim.Scale(scale, 0.97, 0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end)
	button.InputEnded:Connect(function(input)
		if Util.IsClickInput(input) then
			Anim.Scale(scale, handle.Hovered and 1.025 or 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	button.Activated:Connect(function()
		if not handle.Enabled then
			return
		end
		Haptic.Click()
		if options.OnClick then
			Util.SafeCall("Button.OnClick", options.OnClick, handle)
		end
	end)
	function handle:SetTitle(text)
		if self.Label then
			self.Label.Text = tostring(text)
		end
		return self
	end
	function handle:SetIcon(icon)
		if self.Icon then
			self.Icon:Set(icon)
		end
		return self
	end
	function handle:SetEnabled(enabled)
		self.Enabled = enabled == true
		button.Active = self.Enabled
		ApplyHover(self.Enabled and self.Hovered or false, true)
		return self
	end
	function handle:SetStyle(newStyle)
		style = buttonStyles[newStyle] or buttonStyles.Secondary
		self.Style = newStyle
		Theme:Bind(button, "BackgroundColor3", style.fill, style.fillExtra or 0)
		Theme:Bind(stroke, "Color", style.stroke, style.strokeExtra or 0)
		if self.Label then
			Theme:Bind(self.Label, "TextColor3", style.text)
		end
		if self.Icon then
			self.Icon:SetColor(style.icon)
		end
		ApplyHover(false, true)
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(button)
		if button.Parent then
			button:Destroy()
		end
	end
	if options.Parent then
		button.Parent = options.Parent
	end
	return handle
end

function Primitives.IconButton(options)
	options = options or {}
	local size = options.Size or 30
	local button = Primitives.Create("TextButton", {
		Name = options.Name or "IconButton",
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = options.LayoutOrder,
		ZIndex = options.ZIndex,
	})
	Primitives.Corner(button, options.Radius or 999)
	Theme:Bind(button, "BackgroundColor3", options.Fill or "Button", options.FillExtra or 0)
	local stroke = Primitives.Stroke(button, options.Stroke or "ButtonBorder", 1, options.StrokeExtra or 0)
	local scale = Primitives.Create("UIScale", {
		Parent = button,
		Scale = 1,
	})
	local iconHandle = Icon.Create({
		Parent = button,
		Icon = options.Icon or "lucide:circle",
		Size = options.IconSize or 16,
		Color = options.Color or "Text",
		Name = "Icon",
	})
	iconHandle.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	iconHandle.Instance.Position = UDim2.fromScale(0.5, 0.5)
	iconHandle.Instance.ZIndex = (options.ZIndex or 1) + 1
	local handle = {
		Instance = button,
		Icon = iconHandle,
		Stroke = stroke,
		Scale = scale,
		Hovered = false,
		Enabled = options.Enabled ~= false,
	}
	local baseFill = options.Fill or "Button"
	local hoverFill = options.HoverFill or "ButtonHover"
	local baseColor = options.Color or "Text"
	local hoverColor = options.HoverColor or "Text"
	local function Apply(hovered, instant)
		handle.Hovered = hovered
		local active = hovered and handle.Enabled
		local fill = Theme:Get(active and hoverFill or baseFill)
		local fillExtra = active and (options.HoverFillExtra or 0) or (options.FillExtra or 0)
		local border =
			Theme:Get(active and (options.HoverStroke or "CardBorderHover") or (options.Stroke or "ButtonBorder"))
		if instant then
			button.BackgroundColor3 = fill.Color
			button.BackgroundTransparency = math.clamp(fill.Transparency + fillExtra, 0, 1)
			stroke.Color = border.Color
			stroke.Transparency = math.clamp(border.Transparency + (active and 0 or (options.StrokeExtra or 0)), 0, 1)
		else
			Anim.Tween(button, 0.15, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + fillExtra, 0, 1),
			})
			Anim.Tween(stroke, 0.15, {
				Color = border.Color,
				Transparency = math.clamp(border.Transparency + (active and 0 or (options.StrokeExtra or 0)), 0, 1),
			})
		end
		iconHandle:SetColor(active and hoverColor or baseColor)
	end
	button.MouseEnter:Connect(function()
		Apply(true, false)
		Anim.Scale(scale, 1.08, 0.16)
	end)
	button.MouseLeave:Connect(function()
		Apply(false, false)
		Anim.Scale(scale, 1, 0.16)
	end)
	button.InputBegan:Connect(function(input)
		if Util.IsClickInput(input) and handle.Enabled then
			Anim.Scale(scale, 0.92, 0.08)
		end
	end)
	button.InputEnded:Connect(function(input)
		if Util.IsClickInput(input) then
			Anim.Scale(scale, handle.Hovered and 1.08 or 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	button.Activated:Connect(function()
		if not handle.Enabled then
			return
		end
		Haptic.Click()
		if options.OnClick then
			Util.SafeCall("IconButton.OnClick", options.OnClick, handle)
		end
	end)
	function handle:SetIcon(icon)
		iconHandle:Set(icon)
		return self
	end
	function handle:SetColor(color, hover)
		baseColor = color or baseColor
		hoverColor = hover or hoverColor
		iconHandle:SetColor(baseColor)
		return self
	end
	function handle:SetEnabled(enabled)
		self.Enabled = enabled == true
		button.Active = self.Enabled
		Apply(false, true)
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(button)
		if button.Parent then
			button:Destroy()
		end
	end
	if options.Parent then
		button.Parent = options.Parent
	end
	return handle
end

function Primitives.TopHighlight(parent, inset, transparency, zIndex)
	local line = Instance.new("Frame")
	line.Name = "TopHighlight"
	line.BackgroundColor3 = Color3.new(1, 1, 1)
	line.BackgroundTransparency = 0
	line.BorderSizePixel = 0
	line.AnchorPoint = Vector2.new(0.5, 0)
	line.Position = UDim2.new(0.5, 0, 0, 0)
	line.Size = UDim2.new(1, -(inset or 36), 0, 1)
	line.Active = false
	line.ZIndex = zIndex or ((parent.ZIndex or 1) + 2)
	line.Parent = parent
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, transparency or 0.55),
		NumberSequenceKeypoint.new(0.5, math.max((transparency or 0.55) - 0.12, 0.2)),
		NumberSequenceKeypoint.new(0.75, transparency or 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = line
	return line
end

function Primitives.Pill(options)
	options = options or {}
	local height = options.Height or 24
	local pill = Primitives.Create("Frame", {
		Name = options.Name or "Pill",
		Size = UDim2.new(0, 0, 0, height),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = options.LayoutOrder,
		ZIndex = options.ZIndex,
		Active = false,
	})
	Primitives.Corner(pill, options.Radius or 999)
	Theme:Bind(pill, "BackgroundColor3", options.Fill or "AccentSoft", options.FillExtra or 0)
	local stroke = Primitives.Stroke(pill, options.Stroke or "AccentBorder", 1, options.StrokeExtra or 0)
	Primitives.Create("UIPadding", {
		Parent = pill,
		PaddingLeft = UDim.new(0, options.PaddingX or 9),
		PaddingRight = UDim.new(0, options.PaddingX or 9),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	})
	Primitives.Create("UIListLayout", {
		Parent = pill,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
	})
	local handle = {
		Instance = pill,
		Label = nil,
		Icon = nil,
		Stroke = stroke,
	}
	if options.Icon then
		handle.Icon = Icon.Create({
			Parent = pill,
			Icon = options.Icon,
			Size = options.IconSize or 13,
			Color = options.IconColor or options.TextColor or "Text",
			LayoutOrder = 1,
			Name = "Icon",
		})
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = pill,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = tostring(options.Text or options.Title or ""),
		TextSize = options.TextSize or 11,
		FontFace = Fonts.Get(options.Weight or "SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
	})
	Theme:Bind(label, "TextColor3", options.TextColor or "Text")
	handle.Label = label
	function handle:SetText(text)
		label.Text = tostring(text)
		return self
	end
	function handle:SetColor(fillToken, strokeToken, textToken)
		Theme:Bind(pill, "BackgroundColor3", fillToken or "AccentSoft")
		if strokeToken then
			Theme:Bind(stroke, "Color", strokeToken)
		end
		if textToken then
			Theme:Bind(label, "TextColor3", textToken)
			if self.Icon then
				self.Icon:SetColor(textToken)
			end
		end
		return self
	end
	function handle:SetIcon(icon)
		if self.Icon then
			self.Icon:Set(icon)
		end
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(pill)
		if pill.Parent then
			pill:Destroy()
		end
	end
	if options.Parent then
		pill.Parent = options.Parent
	end
	return handle
end

function Primitives.Hitbox(parent, options)
	options = options or {}
	local hitbox = Primitives.Create("TextButton", {
		Name = options.Name or "Hitbox",
		Parent = parent,
		Size = options.Size or UDim2.fromScale(1, 1),
		Position = options.Position,
		AnchorPoint = options.AnchorPoint,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = options.ZIndex or 20,
	})
	return hitbox
end

return Primitives
