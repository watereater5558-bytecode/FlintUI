local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Base = require("./Base")

local Actions = {}

local buttonVariants = {
	Glass = {
		fill = "Card",
		hoverFill = "CardHover",
		stroke = "CardBorder",
		hoverStroke = "CardBorderHover",
		title = "Text",
		description = "TextSecondary",
		icon = "Accent",
		hoverIcon = "Accent",
		badge = "AccentSoft",
		badgeExtra = 0,
	},
	Primary = {
		fill = "Accent",
		hoverFill = "Accent2",
		stroke = "AccentBorder",
		hoverStroke = "TextOnAccent",
		hoverStrokeExtra = 0.35,
		title = "TextOnAccent",
		description = "TextOnAccent",
		descriptionExtra = 0.18,
		icon = "TextOnAccent",
		hoverIcon = "TextOnAccent",
		badge = "White",
		badgeExtra = 0.82,
	},
	Danger = {
		fill = "DangerSoft",
		hoverFill = "DangerSoft",
		stroke = "DangerBorder",
		hoverStroke = "Danger",
		title = "Danger",
		description = "Danger",
		descriptionExtra = 0.25,
		icon = "Danger",
		hoverIcon = "Danger",
		badge = "Danger",
		badgeExtra = 0.86,
	},
	Secondary = {
		fill = "Button",
		hoverFill = "ButtonHover",
		stroke = "ButtonBorder",
		hoverStroke = "CardBorderHover",
		title = "Text",
		description = "TextSecondary",
		icon = "TextSecondary",
		hoverIcon = "Text",
		badge = "AccentSoft",
		badgeExtra = 0,
	},
	Success = {
		fill = "SuccessSoft",
		hoverFill = "SuccessSoft",
		stroke = "SuccessBorder",
		hoverStroke = "Success",
		title = "Success",
		description = "Success",
		descriptionExtra = 0.25,
		icon = "Success",
		hoverIcon = "Success",
		badge = "Success",
		badgeExtra = 0.86,
	},
	Ghost = {
		fill = "White",
		fillExtra = 1,
		hoverFill = "Card",
		hoverFillExtra = 0,
		stroke = "White",
		strokeExtra = 1,
		hoverStroke = "CardBorder",
		title = "Text",
		description = "TextSecondary",
		icon = "TextSecondary",
		hoverIcon = "Text",
		badge = "AccentSoft",
		badgeExtra = 0,
	},
}

function Actions.Button(ctx, props)
	props = props or {}
	local window = ctx.Window
	local self = {
		Kind = "Button",
		Window = window,
		Tab = ctx.Tab,
		Title = props.Title or props.Name or "Button",
		Description = props.Description or props.Content,
		Icon = props.Icon,
		Enabled = props.Enabled ~= false and props.Locked ~= true and props.Disabled ~= true,
		Variant = props.Variant or props.Style or "Glass",
		Hovered = false,
		_UserVisible = true,
		_SectionHidden = false,
	}
	self.Locked = not self.Enabled
	self.LockReason = typeof(props.Locked) == "string" and props.Locked or nil
	self.OnClick = props.OnClick or props.Callback
	local style = buttonVariants[self.Variant] or buttonVariants.Glass

	local root = Primitives.Create("TextButton", {
		Name = "ButtonCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = self.Enabled,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	local stroke = Primitives.Stroke(root, style.stroke, 1, style.strokeExtra or 0)
	Primitives.Shade(root, 0, 0.08, 90)
	local scale = Primitives.Create("UIScale", {
		Parent = root,
		Scale = 1,
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 3),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local badge = nil
	local badgeIcon = nil
	if self.Icon then
		badge = Primitives.Create("Frame", {
			Name = "IconBadge",
			Parent = header,
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 2,
		})
		Primitives.Corner(badge, 10)
		badgeIcon = Icon.Create({
			Parent = badge,
			Icon = self.Icon,
			Size = 18,
			Color = style.icon,
			Name = "Icon",
		})
		badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
		badgeIcon.Instance.ZIndex = 3
	end
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -76, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = self.Title,
		TextSize = 15,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 2,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = title,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	local trailing = Icon.Create({
		Parent = header,
		Icon = props.TrailingIcon or "lucide:chevron-right",
		Size = 16,
		Color = style.icon,
		LayoutOrder = 3,
		Name = "Trailing",
	})
	trailing.Instance.ZIndex = 2
	local description = nil
	if self.Description and self.Description ~= "" then
		description = Primitives.Create("TextLabel", {
			Name = "Description",
			Parent = content,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = self.Description,
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 2,
		})
	end
	self.Instance = root
	self.Content = content
	self.TitleLabel = title
	self.DescriptionLabel = description
	self.Badge = badge
	self.IconHandle = badgeIcon
	self.Trailing = trailing
	self.Stroke = stroke
	self.Scale = scale

	local function ApplyState(instant)
		local hovered = self.Hovered and self.Enabled
		local fill = Theme:Get(hovered and style.hoverFill or style.fill)
		local fillExtra = hovered and (style.hoverFillExtra or 0) or (style.fillExtra or 0)
		if not self.Enabled then
			fillExtra += 0.25
		end
		local border = Theme:Get(hovered and style.hoverStroke or style.stroke)
		local borderExtra = hovered and (style.hoverStrokeExtra or 0) or (style.strokeExtra or 0)
		local titleColor = Theme:Get(style.title)
		local descColor = Theme:Get(style.description)
		local descTransparency =
			math.clamp(descColor.Transparency + (style.descriptionExtra or 0) + (self.Enabled and 0 or 0.35), 0, 1)
		local badgeColor = Theme:Get(style.badge)
		local badgeTransparency =
			math.clamp(badgeColor.Transparency + (style.badgeExtra or 0) + (self.Enabled and 0 or 0.25), 0, 1)
		local iconToken = hovered and style.hoverIcon or style.icon
		local function SetAll()
			root.BackgroundColor3 = fill.Color
			root.BackgroundTransparency = math.clamp(fill.Transparency + fillExtra, 0, 1)
			stroke.Color = border.Color
			stroke.Transparency = math.clamp(border.Transparency + borderExtra, 0, 1)
			title.TextColor3 = titleColor.Color
			title.TextTransparency = self.Enabled and titleColor.Transparency or 0.42
			if description then
				description.TextColor3 = descColor.Color
				description.TextTransparency = descTransparency
			end
			if badge then
				badge.BackgroundColor3 = badgeColor.Color
				badge.BackgroundTransparency = badgeTransparency
			end
		end
		if instant then
			SetAll()
		else
			Anim.Tween(root, 0.18, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + fillExtra, 0, 1),
			})
			Anim.Tween(stroke, 0.18, {
				Color = border.Color,
				Transparency = math.clamp(border.Transparency + borderExtra, 0, 1),
			})
			Anim.Tween(title, 0.18, {
				TextColor3 = titleColor.Color,
				TextTransparency = self.Enabled and titleColor.Transparency or 0.42,
			})
			if description then
				Anim.Tween(description, 0.18, {
					TextColor3 = descColor.Color,
					TextTransparency = descTransparency,
				})
			end
			if badge then
				Anim.Tween(badge, 0.18, {
					BackgroundColor3 = badgeColor.Color,
					BackgroundTransparency = badgeTransparency,
				})
			end
		end
		if badgeIcon then
			badgeIcon:SetColor(iconToken)
		end
		trailing:SetColor(iconToken)
	end
	self._ApplyState = ApplyState
	local themeConnection = Theme.OnChange:Connect(function()
		ApplyState(true)
	end)
	if window then
		window:_Track(themeConnection)
	end
	root.MouseEnter:Connect(function()
		if not self.Enabled then
			return
		end
		self.Hovered = true
		ApplyState(false)
		Anim.Scale(scale, 1.012, 0.18)
	end)
	root.MouseLeave:Connect(function()
		self.Hovered = false
		ApplyState(false)
		Anim.Scale(scale, 1, 0.18)
	end)
	root.InputBegan:Connect(function(input)
		if self.Enabled and Util.IsClickInput(input) then
			Anim.Scale(scale, 0.985, 0.08)
		end
	end)
	root.InputEnded:Connect(function(input)
		if Util.IsClickInput(input) then
			Anim.Scale(scale, self.Hovered and 1.012 or 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	root.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		Haptic.Click()
		if window and window._CloseDropdowns then
			window:_CloseDropdowns(nil)
		end
		if typeof(self.OnClick) == "function" then
			Util.SafeCall("Button.OnClick", self.OnClick, self)
		end
	end)

	function self:SetTitle(value)
		self.Title = tostring(value)
		title.Text = self.Title
		return self
	end

	function self:SetDescription(value)
		self.Description = value
		local text = value ~= nil and tostring(value) or ""
		if description then
			description.Text = text
			description.Visible = text ~= ""
		elseif text ~= "" then
			description = Primitives.Create("TextLabel", {
				Name = "Description",
				Parent = content,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = text,
				TextSize = 12,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = 2,
				ZIndex = 2,
			})
			self.DescriptionLabel = description
			ApplyState(true)
		end
		return self
	end

	function self:SetIcon(value)
		self.Icon = value
		if badgeIcon then
			badgeIcon:Set(value)
		elseif value ~= nil and value ~= "" then
			badge = Primitives.Create("Frame", {
				Name = "IconBadge",
				Parent = header,
				Size = UDim2.fromOffset(34, 34),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				LayoutOrder = 1,
				ZIndex = 2,
			})
			Primitives.Corner(badge, 10)
			badgeIcon = Icon.Create({
				Parent = badge,
				Icon = value,
				Size = 18,
				Color = style.icon,
				Name = "Icon",
			})
			badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
			badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
			badgeIcon.Instance.ZIndex = 3
			self.Badge = badge
			self.IconHandle = badgeIcon
			ApplyState(true)
		end
		return self
	end

	function self:SetEnabled(enabled, reason)
		enabled = enabled == true
		self.Enabled = enabled
		self.Locked = not enabled
		self.LockReason = reason
		root.Active = enabled
		if not enabled then
			self.Hovered = false
		end
		ApplyState(false)
		return self
	end

	function self:Lock(reason)
		return self:SetEnabled(false, reason or "Locked")
	end

	function self:Unlock()
		return self:SetEnabled(true, nil)
	end

	function self:IsLocked()
		return not self.Enabled
	end

	function self:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end

	function self:SetVisible(visible)
		self._UserVisible = visible ~= false
		self:ApplyVisible()
		return self
	end

	function self:SetSectionHidden(hidden)
		self._SectionHidden = hidden == true
		self:ApplyVisible()
		return self
	end

	function self:SetEnabledReason(reason)
		self.LockReason = reason
		return self
	end

	function self:Destroy()
		themeConnection:Disconnect()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end

	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	ApplyState(true)
	return self
end

function Actions.ButtonGroup(ctx, props)
	props = props or {}
	local window = ctx.Window
	local actions = props.Actions or props.Buttons or {}
	local direction = props.Direction or "Horizontal"
	local gap = props.Gap or 8
	local horizontal = direction ~= "Vertical" and direction ~= "vertical"
	local root = Primitives.Create("Frame", {
		Name = "ButtonGroup",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, gap),
	})
	local count = #actions
	local buttons = {}
	for index, action in actions do
		local height = action.Height or props.Height or 38
		local size
		if horizontal then
			size = UDim2.new(1 / count, -(gap * (count - 1)) / count, 0, height)
		else
			size = UDim2.new(1, 0, 0, height)
		end
		local handle = Primitives.Button({
			Parent = root,
			Title = action.Title or action.Name or "Button",
			Icon = action.Icon,
			Style = action.Style or action.Variant or props.Style or "Secondary",
			Size = size,
			Height = height,
			FullWidth = not horizontal,
			LayoutOrder = index,
			OnClick = function(buttonHandle)
				if typeof(action.OnClick) == "function" then
					Util.SafeCall("ButtonGroup.OnClick", action.OnClick, buttonHandle)
				end
			end,
		})
		buttons[#buttons + 1] = handle
	end
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	local groupHandle = {
		Kind = "ButtonGroup",
		Instance = root,
		Buttons = buttons,
		Window = window,
		_UserVisible = true,
		_SectionHidden = false,
	}
	function groupHandle:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end
	function groupHandle:SetEnabled(enabled)
		for _, button in buttons do
			button:SetEnabled(enabled)
		end
		return self
	end
	function groupHandle:Lock()
		return self:SetEnabled(false)
	end
	function groupHandle:Unlock()
		return self:SetEnabled(true)
	end
	function groupHandle:IsLocked()
		for _, button in buttons do
			if button.Enabled then
				return false
			end
		end
		return #buttons > 0
	end
	function groupHandle:SetVisible(visible)
		self._UserVisible = visible ~= false
		self:ApplyVisible()
		return self
	end
	function groupHandle:SetSectionHidden(hidden)
		self._SectionHidden = hidden == true
		self:ApplyVisible()
		return self
	end
	function groupHandle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	return groupHandle
end

function Actions.Custom(ctx, props)
	props = props or {}
	local window = ctx.Window
	local self = setmetatable({}, {
		__index = Base,
	})
	Base.Init(self, ctx, "Custom", props, props.Value, props.Title or "Custom")
	self.IconColor = props.IconColor or "Accent"
	self.Render = props.Render or props.render
	self.Update = props.Update or props.update
	self._Connections = {}
	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true
	local renderFrame = Primitives.Create("Frame", {
		Name = "CustomFrame",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, props.Height or 64),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = self.Enabled,
	})
	self.RenderFrame = renderFrame

	function self:Set(value, silent)
		local changed = value ~= self.Value
		self.Value = value
		self.value = value
		if typeof(self.Update) == "function" then
			Util.SafeCall("Custom.Update", self.Update, renderFrame, value, Theme)
		end
		if changed or not silent then
			Base.Notify(self, silent)
		end
		return self
	end

	function self:Connect(signal, callback)
		local connection = signal:Connect(callback)
		self._Connections[#self._Connections + 1] = connection
		return connection
	end

	function self:Serialize()
		local valueType = typeof(self.Value)
		if valueType == "string" or valueType == "number" or valueType == "boolean" then
			return self.Value
		end
		return nil
	end

	function self:Deserialize(value)
		return value
	end

	function self:OnEnabledChanged(enabled)
		renderFrame.Active = enabled
	end

	function self:Destroy()
		for _, connection in self._Connections do
			connection:Disconnect()
		end
		table.clear(self._Connections)
		if self._ThemeConnection then
			self._ThemeConnection:Disconnect()
		end
		Base.Destroy(self)
	end

	if typeof(self.Render) == "function" then
		Util.SafeCall("Custom.Render", self.Render, renderFrame, self, Theme)
	end
	if typeof(self.Update) == "function" then
		Util.SafeCall("Custom.Update", self.Update, renderFrame, self.Value, Theme)
	end
	self._ThemeConnection = Theme.OnChange:Connect(function()
		if typeof(self.Update) == "function" and not self._Destroyed then
			Util.SafeCall("Custom.Update", self.Update, renderFrame, self.Value, Theme)
		end
	end)
	if window then
		window:_Track(self._ThemeConnection)
	end
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Actions
