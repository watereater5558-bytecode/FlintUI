local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")

local Layout = {}

local methodMap = {
	{ "Section", "Section" },
	{ "Paragraph", "Paragraph" },
	{ "Text", "Paragraph" },
	{ "Label", "Label" },
	{ "Divider", "Divider" },
	{ "Separator", "Divider" },
	{ "Space", "Space" },
	{ "Button", "Button" },
	{ "ButtonGroup", "ButtonGroup" },
	{ "Switch", "Toggle" },
	{ "Toggle", "Toggle" },
	{ "Checkbox", "Checkbox" },
	{ "Slider", "Slider" },
	{ "Dropdown", "Dropdown" },
	{ "MultiDropdown", "MultiDropdown" },
	{ "Input", "Input" },
	{ "Textbox", "Input" },
	{ "Colorpicker", "Colorpicker" },
	{ "ColorPicker", "Colorpicker" },
	{ "Keybind", "Keybind" },
	{ "Progress", "Progress" },
	{ "Code", "Code" },
	{ "Console", "Console" },
	{ "Image", "Image" },
	{ "Accordion", "Accordion" },
	{ "Group", "Group" },
	{ "Groupbox", "Groupbox" },
	{ "ScrollingFrame", "ScrollingFrame" },
	{ "ScrollFrame", "ScrollingFrame" },
	{ "HStack", "HStack" },
	{ "VStack", "VStack" },
	{ "Stat", "Stat" },
	{ "Badge", "Badge" },
	{ "Viewport", "Viewport" },
	{ "Custom", "Custom" },
	{ "Segmented", "Segmented" },
	{ "Chips", "Chips" },
	{ "Stepper", "Stepper" },
	{ "Callout", "Callout" },
	{ "KeyValue", "KeyValue" },
	{ "RangeSlider", "RangeSlider" },
	{ "Sparkline", "Sparkline" },
	{ "SearchBar", "SearchBar" },
	{ "ConfigManager", "ConfigManager" },
	{ "ThemeManager", "ThemeManager" },
}

function Layout.AttachMethods(container, skip)
	for _, pair in methodMap do
		local name, kind = pair[1], pair[2]
		local method = function(self, properties)
			return self:_Add(kind, properties or {})
		end
		if not (skip and skip[name]) then
			container[name] = method
		end
		container["Create" .. name] = method
	end
	return container
end

function Layout.Container(ctx, kind, props, config)
	props = props or {}
	config = config or {}
	local tab = ctx.Tab
	local window = ctx.Window
	local horizontal = config.Direction == "Horizontal"
	local gap = config.Gap or 8
	local background = config.Background == true

	local root = Primitives.Create("Frame", {
		Name = kind,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = background and 0 or 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	local stroke = nil
	if background then
		Primitives.Corner(root, props.Radius or 16)
		Theme:Bind(root, "BackgroundColor3", props.Fill or "Card")
		stroke = Primitives.Stroke(root, "CardBorder", 1, 0)
		Primitives.Shade(root, 0, 0.08, 90)
		Primitives.Create("UIPadding", {
			Parent = root,
			PaddingTop = UDim.new(0, props.PaddingY or 10),
			PaddingBottom = UDim.new(0, props.PaddingY or 10),
			PaddingLeft = UDim.new(0, props.PaddingX or 12),
			PaddingRight = UDim.new(0, props.PaddingX or 12),
		})
	end
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, gap),
	})

	local container = {
		Kind = kind,
		Instance = root,
		Parent = root,
		Window = window,
		Tab = tab,
		Elements = {},
		Direction = horizontal and "Horizontal" or "Vertical",
		Horizontal = horizontal,
		Background = background,
		Stroke = stroke,
		_Gap = gap,
		_NextOrder = 0,
		_UserVisible = true,
		_SectionHidden = false,
	}

	function container:_Reflow()
		if not horizontal then
			return
		end
		local count = #self.Elements
		if count == 0 then
			return
		end
		for _, element in self.Elements do
			if element.Instance then
				element.Instance.Size = UDim2.new(
					1 / count,
					-(self._Gap * (count - 1)) / count,
					element.Instance.Size.Y.Scale,
					element.Instance.Size.Y.Offset
				)
			end
		end
	end

	function container:_Add(elementKind, properties)
		properties = properties or {}
		properties.LayoutOrder = properties.LayoutOrder or self._NextOrder
		self._NextOrder += 10
		local element = tab:_AddTo(self, elementKind, properties)
		if element then
			self.Elements[#self.Elements + 1] = element
			if horizontal then
				if element.Instance then
					element.Instance.Size =
						UDim2.new(0, 0, element.Instance.Size.Y.Scale, element.Instance.Size.Y.Offset)
					if Capabilities.UIFlexItem and element.Instance:FindFirstChildOfClass("UIFlexItem") == nil then
						Primitives.Create("UIFlexItem", {
							Parent = element.Instance,
							FlexMode = Enum.UIFlexMode.Fill,
						})
					end
				end
				self:_Reflow()
			end
		end
		return element
	end

	function container:_RefreshVisibility()
		local collapsed = false
		for _, element in self.Elements do
			if element.Kind == "Section" then
				collapsed = element.Collapsed == true
				if element.SetSectionHidden then
					element:SetSectionHidden(false)
				end
			elseif element.SetSectionHidden then
				element:SetSectionHidden(collapsed)
			end
			if element._RefreshVisibility and element ~= self then
				element:_RefreshVisibility()
			end
		end
	end

	function container:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end

	function container:SetVisible(visible)
		self._UserVisible = visible ~= false
		self:ApplyVisible()
		return self
	end

	function container:SetSectionHidden(hidden)
		self._SectionHidden = hidden == true
		self:ApplyVisible()
		return self
	end

	function container:SetEnabled()
		return self
	end

	function container:Lock()
		return self
	end

	function container:Unlock()
		return self
	end

	function container:IsLocked()
		return false
	end

	function container:SetTitle(title)
		self.Title = tostring(title)
		if self.TitleLabel then
			self.TitleLabel.Text = self.Title
		end
		return self
	end

	function container:SetDescription(description)
		self.Description = description
		if self.DescriptionLabel then
			self.DescriptionLabel.Text = tostring(description or "")
			self.DescriptionLabel.Visible = description ~= nil and description ~= ""
		end
		return self
	end

	function container:Destroy()
		for _, element in self.Elements do
			if element.Destroy then
				element:Destroy()
			end
		end
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end

	Layout.AttachMethods(container)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return container
end

function Layout.Group(ctx, props)
	props = props or {}
	local direction = props.Direction or "Vertical"
	local horizontal = direction == "Horizontal"
		or direction == "horizontal"
		or direction == "row"
		or direction == "Row"
	local background = props.Background
	if background == nil then
		background = props.Fill ~= nil
	end
	return Layout.Container(ctx, "Group", props, {
		Direction = horizontal and "Horizontal" or "Vertical",
		Gap = props.Gap or props.Padding or 8,
		Background = background == true,
	})
end

function Layout.HStack(ctx, props)
	props = props or {}
	return Layout.Container(ctx, "HStack", props, {
		Direction = "Horizontal",
		Gap = props.Gap or props.Padding or 8,
		Background = props.Background == true,
	})
end

function Layout.VStack(ctx, props)
	props = props or {}
	return Layout.Container(ctx, "VStack", props, {
		Direction = "Vertical",
		Gap = props.Gap or props.Padding or 8,
		Background = props.Background == true,
	})
end

function Layout.Accordion(ctx, props)
	props = props or {}
	local window = ctx.Window
	local tab = ctx.Tab
	local initialOpened = props.Opened == true or props.DefaultOpen == true
	local root = Primitives.Create("Frame", {
		Name = "Accordion",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 0),
	})
	local header = Primitives.Create("TextButton", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 1,
		ZIndex = 3,
	})
	Primitives.Corner(header, 16)
	Theme:Bind(header, "BackgroundColor3", "Card")
	local headerStroke = Primitives.Stroke(header, "CardBorder", 1, 0)
	Primitives.Shade(header, 0, 0.08, 90)
	Primitives.Create("UIPadding", {
		Parent = header,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	})
	local headerContent = Primitives.Create("Frame", {
		Name = "Content",
		Parent = header,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	Primitives.Create("UIListLayout", {
		Parent = headerContent,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local iconWidth = 0
	if props.Icon then
		local badge = Primitives.Create("Frame", {
			Name = "IconBadge",
			Parent = headerContent,
			Size = UDim2.fromOffset(34, 34),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 5,
		})
		Primitives.Corner(badge, 10)
		Theme:Bind(badge, "BackgroundColor3", "AccentSoft")
		local icon = Icon.Create({
			Parent = badge,
			Icon = props.Icon,
			Size = 18,
			Color = props.IconColor or "Accent",
		})
		icon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Instance.Position = UDim2.fromScale(0.5, 0.5)
		icon.Instance.ZIndex = 6
		iconWidth = 34
	end
	local titleBlock = Primitives.Create("Frame", {
		Name = "TitleBlock",
		Parent = headerContent,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -(iconWidth + 26), 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 5,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = titleBlock,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Primitives.Create("UIListLayout", {
		Parent = titleBlock,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 2),
	})
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = titleBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(props.Title or props.Name or "Accordion"),
		TextSize = 15,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 5,
	})
	Theme:Bind(title, "TextColor3", "Text")
	local description = nil
	if props.Description and props.Description ~= "" then
		description = Primitives.Create("TextLabel", {
			Name = "Description",
			Parent = titleBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(props.Description),
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 5,
		})
		Theme:Bind(description, "TextColor3", "TextSecondary")
	end
	local chevron = Icon.Create({
		Parent = headerContent,
		Icon = "lucide:chevron-down",
		Size = 16,
		Color = "TextMuted",
		LayoutOrder = 3,
		Name = "Chevron",
	})
	chevron.Instance.ZIndex = 5
	chevron.Instance.Rotation = initialOpened and 180 or 0

	local clip = Primitives.Create("Frame", {
		Name = "Clip",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 2,
	})
	Primitives.Create("UIPadding", {
		Parent = clip,
		PaddingTop = UDim.new(0, 8),
	})
	local body = Primitives.Create("Frame", {
		Name = "Body",
		Parent = clip,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	local bodyLayout = Primitives.Create("UIListLayout", {
		Parent = body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})

	local container = Layout.Container(
		{
			Tab = tab,
			Window = window,
			Parent = body,
			Order = 0,
		},
		"Accordion",
		props,
		{
			Direction = "Vertical",
			Gap = 8,
			Background = false,
		}
	)
	container.Instance = root
	container.Parent = body
	container.Header = header
	container.TitleLabel = title
	container.DescriptionLabel = description
	container.Chevron = chevron
	container.Body = body
	container.Clip = clip
	container.Opened = initialOpened
	container.Value = initialOpened
	container.value = initialOpened
	container.DefaultValue = initialOpened
	container.OnChanged = require("../core/Signal").new("AccordionChanged")
	container.Callback = props.OnChanged or props.OnChange or props.Callback or props.OnToggle
	container.Flag = typeof(props.Flag) == "string" and props.Flag or nil

	local function ContentHeight()
		local height = bodyLayout.AbsoluteContentSize.Y
		return math.max(height + 8, 8)
	end

	local resizeConn = bodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if container.Opened and clip.Parent then
			clip.Size = UDim2.new(1, 0, 0, ContentHeight())
		end
	end)

	function container:_UpdateClip(animate)
		local target = self.Opened and ContentHeight() or 0
		if animate then
			Anim.Tween(clip, 0.28, {
				Size = UDim2.new(1, 0, 0, target),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			clip.Size = UDim2.new(1, 0, 0, target)
		end
	end

	function container:_OnChildAdded()
		if self.Opened then
			task.defer(function()
				if self.Opened and clip.Parent then
					self:_UpdateClip(false)
				end
			end)
		end
	end

	function container:SetOpened(opened, silent)
		opened = opened == true
		if self.Opened == opened then
			return self
		end
		self.Opened = opened
		self.Value = opened
		self.value = opened
		Anim.Tween(chevron.Instance, 0.26, {
			Rotation = opened and 180 or 0,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		self:_UpdateClip(true)
		self.OnChanged:Fire(opened)
		if not silent then
			Haptic.Click()
			if typeof(self.Callback) == "function" then
				require("../core/Util").SafeCall("Accordion.Callback", self.Callback, opened)
			end
			if window then
				window:_Persist(self)
			end
		end
		return self
	end

	function container:Open()
		return self:SetOpened(true)
	end

	function container:Close()
		return self:SetOpened(false)
	end

	function container:Toggle()
		return self:SetOpened(not self.Opened)
	end

	function container:Set(value, silent)
		return self:SetOpened(value == true, silent)
	end

	function container:Reset()
		return self:SetOpened(self.DefaultValue == true, true)
	end

	function container:Serialize()
		return self.Opened
	end

	function container:Deserialize(value)
		return value == true
	end

	header.MouseEnter:Connect(function()
		local fill = Theme:Get("CardHover")
		local border = Theme:Get("CardBorderHover")
		Anim.Tween(header, 0.16, {
			BackgroundColor3 = fill.Color,
			BackgroundTransparency = fill.Transparency,
		})
		Anim.Tween(headerStroke, 0.16, {
			Color = border.Color,
			Transparency = border.Transparency,
		})
	end)
	header.MouseLeave:Connect(function()
		local fill = Theme:Get("Card")
		local border = Theme:Get("CardBorder")
		Anim.Tween(header, 0.16, {
			BackgroundColor3 = fill.Color,
			BackgroundTransparency = fill.Transparency,
		})
		Anim.Tween(headerStroke, 0.16, {
			Color = border.Color,
			Transparency = border.Transparency,
		})
	end)
	header.Activated:Connect(function()
		container:Toggle()
	end)
	local originalAdd = container._Add
	function container:_Add(elementKind, properties)
		local element = originalAdd(self, elementKind, properties)
		if element then
			container:_OnChildAdded()
		end
		return element
	end
	local originalDestroy = container.Destroy
	function container:Destroy()
		if resizeConn then
			resizeConn:Disconnect()
			resizeConn = nil
		end
		self.OnChanged:DisconnectAll()
		originalDestroy(self)
	end
	Layout.AttachMethods(container, {
		Toggle = true,
	})
	container:_UpdateClip(false)
	if container.Flag then
		window:_RegisterControl(container, container.Flag)
	end
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return container
end

return Layout
