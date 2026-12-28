local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Signal = require("../core/Signal")
local Theme = require("../core/Theme")
local Layout = require("./Layout")

local Containers = {}

function Containers.Groupbox(ctx, props)
	props = props or {}
	local window = ctx.Window
	local tab = ctx.Tab
	local collapsible = props.Collapsible == true or props.Collapsed == true
	local collapsed = props.Collapsed == true
	local titleText = props.Title or props.Name or "Groupbox"
	local gap = props.Gap or props.Padding or 8

	local root = Primitives.Create("Frame", {
		Name = "Groupbox_" .. tostring(titleText),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, props.Radius or 16)
	Theme:Bind(root, "BackgroundColor3", props.Fill or "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Shade(root, 0, 0.08, 90)
	Primitives.TopHighlight(root, 32, 0.62, 3)

	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 0),
	})

	local header = Primitives.Create(collapsible and "TextButton" or "Frame", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = collapsible and "" or nil,
		AutoButtonColor = false,
		Active = collapsible,
		LayoutOrder = 1,
		ZIndex = 3,
	})
	Primitives.Create("UIPadding", {
		Parent = header,
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})
	if props.Icon then
		local icon = Icon.Create({
			Parent = header,
			Icon = props.Icon,
			Size = 15,
			Color = props.IconColor or "Accent",
			LayoutOrder = 1,
		})
		icon.Instance.ZIndex = 4
	end
	local titleLabel = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 1, 0) or UDim2.new(1, -60, 1, 0),
		Text = tostring(titleText),
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
		ZIndex = 4,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = titleLabel,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Theme:Bind(titleLabel, "TextColor3", "Text")

	if props.Badge then
		Primitives.Pill({
			Parent = header,
			Text = tostring(props.Badge),
			Fill = "AccentSoft",
			Stroke = "AccentBorder",
			TextColor = "Accent",
			Height = 18,
			TextSize = 10,
			PaddingX = 7,
			LayoutOrder = 3,
			ZIndex = 4,
		})
	end

	local chevron = nil
	if collapsible then
		chevron = Icon.Create({
			Parent = header,
			Icon = "lucide:chevron-down",
			Size = 14,
			Color = "TextMuted",
			LayoutOrder = 4,
			Name = "Chevron",
		})
		chevron.Instance.Rotation = collapsed and 0 or 180
		chevron.Instance.ZIndex = 4
	end

	local separator = Primitives.Create("Frame", {
		Name = "Separator",
		Parent = root,
		Size = UDim2.new(1, -20, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Visible = not collapsed,
	})
	Theme:Bind(separator, "BackgroundColor3", "Separator")

	local body = Primitives.Create("Frame", {
		Name = "Body",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Visible = not collapsed,
	})
	Primitives.Create("UIPadding", {
		Parent = body,
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
	})
	Primitives.Create("UIListLayout", {
		Parent = body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, gap),
	})

	local container = Layout.Container(
		{
			Tab = tab,
			Window = window,
			Parent = nil,
			Order = 0,
		},
		"Groupbox",
		props,
		{
			Direction = "Vertical",
			Gap = gap,
			Background = false,
		}
	)
	local layoutRoot = container.Instance
	container.Instance = root
	container.Parent = body
	container.Header = header
	container.TitleLabel = titleLabel
	container.Body = body
	container.Title = tostring(titleText)
	container.Collapsible = collapsible
	container.Collapsed = collapsed
	container.OnChanged = Signal.new("GroupboxChanged")
	function container:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end
	function container:Destroy()
		for _, element in self.Elements do
			if element.Destroy then
				element:Destroy()
			end
		end
		Theme:Cleanup(root)
		if layoutRoot and layoutRoot.Destroy then
			layoutRoot:Destroy()
		end
		if root.Parent then
			root:Destroy()
		end
	end

	function container:SetCollapsed(state)
		state = state == true
		if self.Collapsed == state then
			return self
		end
		self.Collapsed = state
		body.Visible = not state
		separator.Visible = not state
		if chevron then
			Anim.Tween(chevron.Instance, 0.22, {
				Rotation = state and 0 or 180,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
		Haptic.Click()
		self.OnChanged:Fire(state)
		return self
	end
	function container:Open()
		return self:SetCollapsed(false)
	end
	function container:Close()
		return self:SetCollapsed(true)
	end
	function container:Toggle()
		return self:SetCollapsed(not self.Collapsed)
	end

	if collapsible then
		header.Activated:Connect(function()
			container:Toggle()
		end)
	end

	Layout.AttachMethods(container, { Toggle = collapsible and true or false })
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return container
end

function Containers.ScrollingFrame(ctx, props)
	props = props or {}
	local window = ctx.Window
	local tab = ctx.Tab
	local height = props.Height or 220
	local background = props.Background ~= false
	local gap = props.Gap or props.Padding or 8

	local wrapper = Primitives.Create("Frame", {
		Name = "ScrollingContainer",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = background and 0 or 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = ctx.Order,
	})
	if background then
		Primitives.Corner(wrapper, props.Radius or 16)
		Theme:Bind(wrapper, "BackgroundColor3", props.Fill or "Card")
		Primitives.Stroke(wrapper, "CardBorder", 1, 0)
	end

	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "Scroll",
		Parent = wrapper,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.Never,
	})
	Primitives.Create("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, props.PaddingY or 10),
		PaddingBottom = UDim.new(0, props.PaddingY or 10),
		PaddingLeft = UDim.new(0, props.PaddingX or 10),
		PaddingRight = UDim.new(0, (props.PaddingX or 10) + 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = scroll,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, gap),
	})

	local thumb = Primitives.Create("Frame", {
		Name = "ScrollThumb",
		Parent = wrapper,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -5, 0, 8),
		Size = UDim2.new(0, 4, 0, 36),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 12,
	})
	Primitives.Corner(thumb, 999)
	Theme:Bind(thumb, "BackgroundColor3", "ScrollThumb")

	local thumbToken = 0
	local function UpdateThumb(show)
		local winH = scroll.AbsoluteWindowSize.Y
		local canvasH = scroll.AbsoluteCanvasSize.Y
		if winH <= 0 or canvasH <= winH + 2 then
			thumb.Visible = false
			return
		end
		local maxScroll = math.max(canvasH - winH, 1)
		local ratio = math.clamp(scroll.CanvasPosition.Y / maxScroll, 0, 1)
		local track = math.max(winH - 16, 10)
		local thumbH = math.clamp((winH / canvasH) * track, 20, track)
		thumb.Visible = true
		thumb.Size = UDim2.new(0, 4, 0, thumbH)
		thumb.Position = UDim2.new(1, -5, 0, 8 + ratio * (track - thumbH))
		if show then
			thumbToken += 1
			local token = thumbToken
			thumb.BackgroundTransparency = 0.35
			task.delay(0.9, function()
				if thumbToken == token and thumb.Parent then
					Anim.Tween(thumb, 0.3, { BackgroundTransparency = 1 })
				end
			end)
		end
	end
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		UpdateThumb(true)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		UpdateThumb(false)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
		UpdateThumb(false)
	end)

	local container = Layout.Container(
		{
			Tab = tab,
			Window = window,
			Parent = nil,
			Order = 0,
		},
		"ScrollingFrame",
		props,
		{
			Direction = "Vertical",
			Gap = gap,
			Background = false,
		}
	)
	local layoutRoot = container.Instance
	container.Instance = wrapper
	container.Parent = scroll
	container.Scroll = scroll
	container.Height = height
	function container:ApplyVisible()
		wrapper.Visible = self._UserVisible ~= false and not self._SectionHidden
	end
	function container:Destroy()
		for _, element in self.Elements do
			if element.Destroy then
				element:Destroy()
			end
		end
		Theme:Cleanup(wrapper)
		if layoutRoot and layoutRoot.Destroy then
			layoutRoot:Destroy()
		end
		if wrapper.Parent then
			wrapper:Destroy()
		end
	end

	function container:SetHeight(newHeight)
		self.Height = tonumber(newHeight) or self.Height
		wrapper.Size = UDim2.new(1, 0, 0, self.Height)
		UpdateThumb(false)
		return self
	end
	function container:ScrollToTop()
		Anim.Tween(scroll, 0.25, { CanvasPosition = Vector2.new(0, 0) })
		return self
	end
	function container:ScrollToBottom()
		local maxY = math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y)
		Anim.Tween(scroll, 0.25, { CanvasPosition = Vector2.new(0, maxY) })
		return self
	end

	Layout.AttachMethods(container)
	if ctx.Parent then
		wrapper.Parent = ctx.Parent
	end
	return container
end

return Containers
