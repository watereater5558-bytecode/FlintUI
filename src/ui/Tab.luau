local Anim = require("../core/Anim")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Signal = require("../core/Signal")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Elements = require("../elements/init")

local Tab = {}
Tab.__index = Tab

local methodMap = {
	{ "Section", "Section" },
	{ "Paragraph", "Paragraph" },
	{ "Text", "Paragraph" },
	{ "Label", "Label" },
	{ "Divider", "Divider" },
	{ "Separator", "Divider" },
	{ "Space", "Space" },
	{ "Badge", "Badge" },
	{ "Stat", "Stat" },
	{ "Progress", "Progress" },
	{ "Code", "Code" },
	{ "Console", "Console" },
	{ "Image", "Image" },
	{ "Viewport", "Viewport" },
	{ "Button", "Button" },
	{ "ButtonGroup", "ButtonGroup" },
	{ "Custom", "Custom" },
	{ "Switch", "Toggle" },
	{ "Toggle", "Toggle" },
	{ "Checkbox", "Checkbox" },
	{ "Slider", "Slider" },
	{ "Input", "Input" },
	{ "Textbox", "Input" },
	{ "Colorpicker", "Colorpicker" },
	{ "ColorPicker", "Colorpicker" },
	{ "Keybind", "Keybind" },
	{ "Dropdown", "Dropdown" },
	{ "MultiDropdown", "MultiDropdown" },
	{ "Accordion", "Accordion" },
	{ "Group", "Group" },
	{ "Groupbox", "Groupbox" },
	{ "ScrollingFrame", "ScrollingFrame" },
	{ "ScrollFrame", "ScrollingFrame" },
	{ "HStack", "HStack" },
	{ "VStack", "VStack" },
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

local function ResolveKind(kind)
	if kind == "Switch" then
		return "Toggle"
	elseif kind == "Text" then
		return "Paragraph"
	elseif kind == "ColorPicker" then
		return "Colorpicker"
	end
	return kind
end

function Tab.new(window, props)
	props = props or {}
	local self = setmetatable({}, Tab)
	self.Window = window
	self.Index = props.Index or Util.GenerateGUID()
	self.Title = props.Title or props.Name or "Tab"
	self.Description = props.Description or props.Subtitle
	self.Icon = props.Icon
	self.Selected = false
	self.Locked = false
	self.LockReason = nil
	self.Elements = {}
	self._NextOrder = 0
	self._Hovered = false
	self.OnSelect = Signal.new("TabSelect")
	self.Compact = window.Compact == true

	if props.Locked ~= nil and props.Locked ~= false then
		self.Locked = true
		self.LockReason = typeof(props.Locked) == "string" and props.Locked or "This tab is locked."
	end

	local item = Primitives.Create("Frame", {
		Name = "Tab_" .. self.Title,
		Parent = window.TabScroll,
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder or window:_NextTabOrder(),
		Visible = props.Hidden ~= true,
	})
	self.Item = item
	local selectedPill = Primitives.Create("Frame", {
		Name = "SelectedPill",
		Parent = item,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	})
	Primitives.Corner(selectedPill, 12)
	Theme:Bind(selectedPill, "BackgroundColor3", "AccentSoft")
	local selectedStroke = Primitives.Stroke(selectedPill, "AccentBorder", 1, 0)
	selectedStroke.Transparency = 1
	local activeBar = Primitives.Create("Frame", {
		Name = "ActiveBar",
		Parent = selectedPill,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.new(0, 3, 0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	Primitives.Corner(activeBar, 999)
	Theme:Bind(activeBar, "BackgroundColor3", "Accent")
	self.ActiveBar = activeBar
	local hoverPill = Primitives.Create("Frame", {
		Name = "HoverPill",
		Parent = item,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	})
	Primitives.Corner(hoverPill, 12)
	Theme:Bind(hoverPill, "BackgroundColor3", "SidebarPill")
	local hoverStroke = Primitives.Stroke(hoverPill, "SidebarPillBorder", 1, 0)
	hoverStroke.Transparency = 1
	self.SelectedPill = selectedPill
	self.SelectedStroke = selectedStroke
	self.HoverPill = hoverPill
	self.HoverStroke = hoverStroke

	self.IconHandle = nil
	self.InitialLabel = nil
	if self.Compact then
		if self.Icon then
			self.IconHandle = Icon.Create({
				Parent = item,
				Icon = self.Icon,
				Size = 19,
				Color = "TextMuted",
				Name = "Icon",
			})
			self.IconHandle.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
			self.IconHandle.Instance.Position = UDim2.fromScale(0.5, 0.5)
			self.IconHandle.Instance.ZIndex = 3
		else
			self.InitialLabel = Primitives.Create("TextLabel", {
				Name = "Initial",
				Parent = item,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Text = string.upper(string.sub(self.Title, 1, 1)),
				TextSize = 15,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 3,
			})
			Theme:Bind(self.InitialLabel, "TextColor3", "TextSecondary")
		end
	else
		if self.Icon then
			self.IconHandle = Icon.Create({
				Parent = item,
				Icon = self.Icon,
				Size = 18,
				Color = "TextMuted",
				Name = "Icon",
			})
			self.IconHandle.Instance.AnchorPoint = Vector2.new(0, 0.5)
			self.IconHandle.Instance.Position = UDim2.new(0, 12, 0.5, 0)
			self.IconHandle.Instance.ZIndex = 3
		end
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = item,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -52, 1, 0),
		Position = UDim2.new(0, self.Icon and 40 or 14, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = self.Title,
		TextSize = 13,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = not self.Compact,
		ZIndex = 3,
	})
	Theme:Bind(label, "TextColor3", "TextSecondary")
	self.TitleLabel = label

	self.BadgePill = nil
	local badgeText = props.Badge or props.Tag
	if badgeText ~= nil and not self.Compact then
		self:_CreateBadge(badgeText)
	end

	local hitbox = Primitives.Create("TextButton", {
		Name = "Hitbox",
		Parent = item,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 10,
	})
	self.Hitbox = hitbox
	hitbox.MouseEnter:Connect(function()
		self._Hovered = true
		self:_ApplyState(false)
	end)
	hitbox.MouseLeave:Connect(function()
		self._Hovered = false
		self:_ApplyState(false)
	end)
	hitbox.Activated:Connect(function()
		if self.Locked then
			if window and window.Notify then
				window:Notify({
					Title = "Tab locked",
					Content = self.LockReason or "This tab is not available.",
					Icon = "lucide:lock",
					Variant = "Warning",
					Duration = 3,
				})
			end
			return
		end
		Haptic.Click()
		window:SelectTab(self)
	end)

	local page = Primitives.Create("Frame", {
		Name = "Page_" .. self.Title,
		Parent = window.Pages,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
	})
	self.Page = page
	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "Scroll",
		Parent = page,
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
		PaddingTop = UDim.new(0, 16),
		PaddingBottom = UDim.new(0, 38),
		PaddingLeft = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 18),
	})
	Primitives.Create("UIListLayout", {
		Parent = scroll,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
	})
	self.Scroll = scroll
	local thumb = Primitives.Create("Frame", {
		Name = "ScrollThumb",
		Parent = page,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -7, 0, 14),
		Size = UDim2.new(0, 4, 0, 40),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.95,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 30,
	})
	Primitives.Corner(thumb, 999)
	Theme:Bind(thumb, "BackgroundColor3", "ScrollThumb")
	self.Thumb = thumb
	self._ThumbToken = 0

	local function UpdateThumb(show)
		local windowHeight = scroll.AbsoluteWindowSize.Y
		local canvasHeight = scroll.AbsoluteCanvasSize.Y
		if windowHeight <= 0 or canvasHeight <= windowHeight + 2 then
			thumb.Visible = false
			return
		end
		local maxScroll = math.max(canvasHeight - windowHeight, 1)
		local ratio = math.clamp(scroll.CanvasPosition.Y / maxScroll, 0, 1)
		local track = math.max(windowHeight - 28, 10)
		local thumbHeight = math.clamp((windowHeight / canvasHeight) * track, 22, track)
		thumb.Visible = true
		thumb.Size = UDim2.new(0, 4, 0, thumbHeight)
		thumb.Position = UDim2.new(1, -7, 0, 14 + ratio * (track - thumbHeight))
		if show then
			self._ThumbToken += 1
			local token = self._ThumbToken
			thumb.BackgroundTransparency = 0.35
			task.delay(0.9, function()
				if self._ThumbToken == token and thumb.Parent then
					Anim.Tween(thumb, 0.3, {
						BackgroundTransparency = 1,
					})
				end
			end)
		end
	end
	self._UpdateThumb = UpdateThumb
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		UpdateThumb(true)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		UpdateThumb(false)
	end)
	scroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
		UpdateThumb(false)
	end)

	if self.Title and self.Title ~= "" then
		local header = Primitives.Create("Frame", {
			Name = "Header",
			Parent = scroll,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 0,
		})
		Primitives.Create("UIListLayout", {
			Parent = header,
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 3),
		})
		local headerTitle = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = header,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = self.Title,
			TextSize = 24,
			FontFace = Fonts.Get("Bold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 1,
		})
		Theme:Bind(headerTitle, "TextColor3", "Text")
		self.HeaderTitle = headerTitle
		if self.Description then
			local headerDesc = Primitives.Create("TextLabel", {
				Name = "Description",
				Parent = header,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = tostring(self.Description),
				TextSize = 13,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = 2,
			})
			Theme:Bind(headerDesc, "TextColor3", "TextSecondary")
			self.HeaderDescription = headerDesc
		end
		local spacer = Primitives.Create("Frame", {
			Name = "Spacer",
			Parent = scroll,
			Size = UDim2.new(1, 0, 0, 2),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		self.HeaderSpacer = spacer
	end

	self._ThemeConnection = Theme.OnChange:Connect(function()
		self:_ApplyState(true)
	end)
	if window then
		window:_Track(self._ThemeConnection)
	end

	for _, pair in methodMap do
		local name, kind = pair[1], pair[2]
		local method = function(tabSelf, properties)
			return tabSelf:_AddTo(tabSelf, kind, properties or {})
		end
		self[name] = method
		self["Create" .. name] = method
	end
	self:_ApplyState(false)
	return self
end

function Tab:_SyncTitleLayout()
	if self.Compact or not self.TitleLabel then
		return
	end
	local left = self.IconHandle and 40 or 14
	local right = self.BadgePill and 46 or 12
	self.TitleLabel.Position = UDim2.new(0, left, 0.5, 0)
	self.TitleLabel.Size = UDim2.new(1, -(left + right), 1, 0)
end

function Tab:_CreateBadge(text)
	if self.Compact then
		return nil
	end
	if self.BadgePill then
		self.BadgePill:SetText(text)
		return self.BadgePill
	end
	local badge = Primitives.Pill({
		Parent = self.Item,
		Text = tostring(text),
		Fill = "AccentSoft",
		Stroke = "AccentBorder",
		TextColor = "Accent",
		Height = 18,
		TextSize = 10,
		PaddingX = 7,
		ZIndex = 4,
	})
	badge.Instance.AnchorPoint = Vector2.new(1, 0.5)
	badge.Instance.Position = UDim2.new(1, -10, 0.5, 0)
	self.BadgePill = badge
	self:_SyncTitleLayout()
	return badge
end

function Tab:_ApplyState(instant)
	local selected = self.Selected and not self.Locked
	local hovered = self._Hovered and not self.Locked
	local selectedFill = Theme:Get("AccentSoft")
	local selectedBorder = Theme:Get("AccentBorder")
	local hoverFill = Theme:Get("SidebarPill")
	local hoverBorder = Theme:Get("SidebarPillBorder")
	local pillTransparency = selected and selectedFill.Transparency or 1
	local strokeTransparency = selected and selectedBorder.Transparency or 1
	local hoverTransparency = (hovered and not selected) and hoverFill.Transparency or 1
	local hoverStrokeTransparency = (hovered and not selected) and hoverBorder.Transparency or 1
	local labelToken = selected and "Text" or (hovered and "Text" or "TextSecondary")
	local iconToken = selected and "Accent" or (hovered and "Text" or "TextMuted")
	if self.Locked then
		labelToken = "TextMuted"
		iconToken = "TextMuted"
	end
	local labelResolved = Theme:Get(labelToken)
	local labelTransparency = math.clamp(labelResolved.Transparency + (self.Locked and 0.25 or 0), 0, 1)
	local function Apply()
		self.SelectedPill.BackgroundTransparency = pillTransparency
		self.SelectedStroke.Transparency = strokeTransparency
		if self.ActiveBar then
			self.ActiveBar.BackgroundTransparency = selected and 0 or 1
			self.ActiveBar.Size = UDim2.new(0, 3, 0, selected and 18 or 0)
		end
		self.HoverPill.BackgroundTransparency = hoverTransparency
		self.HoverStroke.Transparency = hoverStrokeTransparency
		self.TitleLabel.TextColor3 = labelResolved.Color
		self.TitleLabel.TextTransparency = labelTransparency
	end
	if instant then
		Apply()
	else
		Anim.Tween(self.SelectedPill, 0.2, {
			BackgroundTransparency = pillTransparency,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		Anim.Tween(self.SelectedStroke, 0.2, {
			Transparency = strokeTransparency,
		})
		if self.ActiveBar then
			Anim.Tween(self.ActiveBar, 0.24, {
				BackgroundTransparency = selected and 0 or 1,
				Size = UDim2.new(0, 3, 0, selected and 18 or 0),
			}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
		Anim.Tween(self.HoverPill, 0.16, {
			BackgroundTransparency = hoverTransparency,
		})
		Anim.Tween(self.HoverStroke, 0.16, {
			Transparency = hoverStrokeTransparency,
		})
		Anim.Tween(self.TitleLabel, 0.16, {
			TextColor3 = labelResolved.Color,
			TextTransparency = labelTransparency,
		})
	end
	if self.IconHandle then
		self.IconHandle:SetColor(iconToken)
	end
	if self.InitialLabel then
		Theme:Bind(self.InitialLabel, "TextColor3", labelToken)
	end
end

function Tab:_SetSelected(selected, noAnimation)
	selected = selected == true
	if self.Selected == selected then
		if selected and self.Page then
			self.Page.Visible = true
		end
		return
	end
	self.Selected = selected
	if not self.Page then
		return
	end
	self.Page.Visible = selected
	self:_ApplyState(noAnimation == true)
	if selected then
		if noAnimation then
			self.Page.Position = UDim2.fromScale(0, 0)
		else
			self.Page.Position = UDim2.new(0, 0, 0, 8)
			Anim.Tween(self.Page, 0.28, {
				Position = UDim2.new(0, 0, 0, 0),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
		task.defer(function()
			if self.Scroll and self._UpdateThumb then
				self._UpdateThumb(false)
			end
		end)
	end
	self.OnSelect:Fire(selected)
end

function Tab:Select(noAnimation)
	if self.Locked or not self.Page then
		return self
	end
	self.Window:SelectTab(self, noAnimation == true)
	return self
end

function Tab:Deselect(noAnimation)
	self:_SetSelected(false, noAnimation == true)
	return self
end

function Tab:IsSelected()
	return self.Selected
end

function Tab:SetTitle(title)
	self.Title = tostring(title or "Tab")
	self.TitleLabel.Text = self.Title
	if self.HeaderTitle then
		self.HeaderTitle.Text = self.Title
	end
	if self.InitialLabel then
		self.InitialLabel.Text = string.upper(string.sub(self.Title, 1, 1))
	end
	self.Item.Name = "Tab_" .. self.Title
	return self
end

function Tab:SetDescription(description)
	self.Description = description
	if self.HeaderDescription then
		self.HeaderDescription.Text = tostring(description or "")
		self.HeaderDescription.Visible = description ~= nil and description ~= ""
	end
	return self
end

function Tab:SetIcon(icon)
	self.Icon = icon
	if self.IconHandle then
		self.IconHandle:Set(icon)
	elseif icon and not self.Compact then
		self.IconHandle = Icon.Create({
			Parent = self.Item,
			Icon = icon,
			Size = 18,
			Color = "TextMuted",
			Name = "Icon",
		})
		self.IconHandle.Instance.AnchorPoint = Vector2.new(0, 0.5)
		self.IconHandle.Instance.Position = UDim2.new(0, 12, 0.5, 0)
		self.IconHandle.Instance.ZIndex = 3
		self:_SyncTitleLayout()
	end
	self:_ApplyState(true)
	return self
end

function Tab:SetBadge(text)
	if text == nil or text == "" then
		if self.BadgePill then
			self.BadgePill:Destroy()
			self.BadgePill = nil
			self:_SyncTitleLayout()
		end
		return self
	end
	self:_CreateBadge(text)
	return self
end

function Tab:SetEnabled(enabled)
	if enabled then
		return self:Unlock()
	end
	return self:Lock(self.LockReason)
end

function Tab:Lock(reason)
	self.Locked = true
	self.LockReason = reason or self.LockReason or "This tab is locked."
	if self.Selected then
		self.Window:_SelectFallbackTab(self)
	end
	self:_ApplyState(false)
	return self
end

function Tab:Unlock()
	self.Locked = false
	self.LockReason = nil
	self:_ApplyState(false)
	return self
end

function Tab:IsLocked()
	return self.Locked
end

function Tab:SetVisible(visible)
	self.Item.Visible = visible ~= false
	return self
end

function Tab:_RefreshVisibility()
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

function Tab:_AddTo(host, kind, props)
	props = props or {}
	local resolvedKind = ResolveKind(kind)
	local constructor = Elements[resolvedKind]
	if not constructor then
		warn("[FlintUI] Unknown element kind: " .. tostring(kind))
		return nil
	end
	local isRoot = host == self
	local order
	if isRoot then
		order = props.LayoutOrder or (self._NextOrder + 10)
		self._NextOrder = order
	else
		order = props.LayoutOrder or 0
	end
	local parentFrame = isRoot and self.Scroll or host.Parent
	local ctx = {
		Tab = self,
		Window = self.Window,
		Parent = parentFrame,
		Host = host,
		Order = order,
		IsNested = not isRoot,
	}
	local element = constructor(ctx, props)
	if not element then
		return nil
	end
	if isRoot then
		self.Elements[#self.Elements + 1] = element
		self:_RefreshVisibility()
	elseif host._RefreshVisibility then
		host:_RefreshVisibility()
	end
	self.Window.AllElements[#self.Window.AllElements + 1] = {
		Element = element,
		Tab = self,
		Title = element.Title or resolvedKind,
		Content = element.Description or "",
		Kind = resolvedKind,
	}
	return element
end

function Tab:ScrollToElement(element)
	if not element or not element.Instance then
		return self
	end
	local targetY = 0
	local ok, pos = pcall(function()
		return element.Instance.AbsolutePosition.Y - self.Scroll.AbsolutePosition.Y + self.Scroll.CanvasPosition.Y
	end)
	if ok and pos then
		targetY = math.max(0, pos - 70)
	end
	Anim.Tween(self.Scroll, 0.35, {
		CanvasPosition = Vector2.new(self.Scroll.CanvasPosition.X, targetY),
	}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	return self
end

function Tab:GetElements()
	return table.clone(self.Elements)
end

function Tab:Clear()
	for i = #self.Elements, 1, -1 do
		local element = self.Elements[i]
		if element and element.Destroy then
			element:Destroy()
		end
	end
	table.clear(self.Elements)
	if self.Window and self.Window.AllElements then
		for i = #self.Window.AllElements, 1, -1 do
			if self.Window.AllElements[i].Tab == self then
				table.remove(self.Window.AllElements, i)
			end
		end
	end
	self._NextOrder = 0
	return self
end

function Tab:CreateSubTab(props)
	props = props or {}
	local tab = self
	if not self._SubTabs then
		self._SubTabs = {}
		self._SelectedSubTab = nil
		local bar = Primitives.Create("Frame", {
			Name = "SubTabBar",
			Parent = self.Scroll,
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 2,
		})
		Primitives.Corner(bar, 12)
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
		})
		local indicator = Primitives.Create("Frame", {
			Name = "Indicator",
			Parent = track,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.fromScale(0, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		Primitives.Corner(indicator, 9)
		Primitives.GradientFill(indicator, "Accent", "Accent2", 90)
		Primitives.Shadow(indicator, "Accent", 10, 2, 0, 0, 0.55)
		local buttonsRow = Primitives.Create("Frame", {
			Name = "Buttons",
			Parent = track,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
		})
		local pagesHolder = Primitives.Create("Frame", {
			Name = "SubTabPages",
			Parent = self.Scroll,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 3,
		})
		self._SubTabBar = bar
		self._SubTabButtonsRow = buttonsRow
		self._SubTabIndicator = indicator
		self._SubTabPages = pagesHolder
	end

	local titleText = tostring(props.Title or props.Name or ("SubTab " .. tostring(#self._SubTabs + 1)))
	local page = Primitives.Create("Frame", {
		Name = "SubPage_" .. titleText,
		Parent = self._SubTabPages,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
	})
	Primitives.Create("UIListLayout", {
		Parent = page,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})

	local button = Primitives.Create("TextButton", {
		Name = "SubTabBtn_" .. titleText,
		Parent = self._SubTabButtonsRow,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 4,
	})
	local inner = Primitives.Create("Frame", {
		Name = "Inner",
		Parent = button,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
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
	if props.Icon then
		iconHandle = Icon.Create({
			Parent = inner,
			Icon = props.Icon,
			Size = 14,
			Color = "TextSecondary",
			LayoutOrder = 1,
		})
		iconHandle.Instance.ZIndex = 5
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = inner,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = titleText,
		TextSize = 12,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		LayoutOrder = 2,
		ZIndex = 5,
	})
	Theme:Bind(label, "TextColor3", "TextSecondary")

	local subTab = {
		Kind = "SubTab",
		Title = titleText,
		Icon = props.Icon,
		Tab = tab,
		Window = tab.Window,
		Parent = page,
		Page = page,
		ButtonFrame = button,
		TitleLabel = label,
		IconView = iconHandle,
		Elements = {},
		Selected = false,
		OnSelect = Signal.new("SubTabSelect"),
		_NextOrder = 0,
	}

	function subTab:_Add(elementKind, properties)
		properties = properties or {}
		properties.LayoutOrder = properties.LayoutOrder or self._NextOrder
		self._NextOrder += 10
		local element = tab:_AddTo(self, elementKind, properties)
		if element then
			self.Elements[#self.Elements + 1] = element
		end
		return element
	end

	function subTab:_RefreshVisibility()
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

	for _, pair in methodMap do
		local name, kind = pair[1], pair[2]
		local method = function(s, properties)
			return s:_Add(kind, properties or {})
		end
		subTab[name] = method
		subTab["Create" .. name] = method
	end

	local function LayoutSubTabs(animate)
		local count = #tab._SubTabs
		if count == 0 then
			return
		end
		local selectedIdx = 1
		for idx, st in tab._SubTabs do
			st.ButtonFrame.Size = UDim2.new(1 / count, 0, 1, 0)
			st.ButtonFrame.Position = UDim2.new((idx - 1) / count, 0, 0, 0)
			local isSel = st == tab._SelectedSubTab
			if isSel then
				selectedIdx = idx
			end
			local token = isSel and "TextOnAccent" or "TextSecondary"
			Theme:Bind(st.TitleLabel, "TextColor3", token)
			if st.IconView then
				st.IconView:SetColor(token)
			end
		end
		local targetSize = UDim2.new(1 / count, 0, 1, 0)
		local targetPos = UDim2.new((selectedIdx - 1) / count, 0, 0, 0)
		if animate then
			Anim.Tween(tab._SubTabIndicator, 0.22, {
				Size = targetSize,
				Position = targetPos,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			tab._SubTabIndicator.Size = targetSize
			tab._SubTabIndicator.Position = targetPos
		end
	end

	function subTab:Select(noAnimation)
		if tab._SelectedSubTab == self then
			return self
		end
		for _, other in tab._SubTabs do
			other.Selected = other == self
			other.Page.Visible = other == self
		end
		tab._SelectedSubTab = self
		LayoutSubTabs(not noAnimation)
		if not noAnimation then
			Haptic.Click()
		end
		self.OnSelect:Fire(true)
		return self
	end

	button.Activated:Connect(function()
		subTab:Select(false)
	end)

	function subTab:Destroy()
		for _, element in self.Elements do
			if element.Destroy then
				element:Destroy()
			end
		end
		table.clear(self.Elements)
		self.OnSelect:DisconnectAll()
		if self.Page then
			Theme:Cleanup(self.Page)
			if self.Page.Parent then
				self.Page:Destroy()
			end
			self.Page = nil
		end
	end

	tab._SubTabs[#tab._SubTabs + 1] = subTab
	if not tab._SelectedSubTab then
		subTab:Select(true)
	else
		LayoutSubTabs(false)
	end
	return subTab
end

function Tab:SubTab(props)
	return self:CreateSubTab(props)
end

function Tab:Destroy()
	if self._ThemeConnection then
		self._ThemeConnection:Disconnect()
		self._ThemeConnection = nil
	end
	self.OnSelect:DisconnectAll()
	for _, element in self.Elements do
		if element.Destroy then
			element:Destroy()
		end
	end
	table.clear(self.Elements)
	if self._SubTabs then
		for _, subTab in self._SubTabs do
			if subTab.Destroy then
				subTab:Destroy()
			end
		end
		table.clear(self._SubTabs)
		self._SubTabs = nil
		self._SelectedSubTab = nil
	end
	if self.Item then
		Theme:Cleanup(self.Item)
		self.Item:Destroy()
		self.Item = nil
	end
	if self.Page then
		Theme:Cleanup(self.Page)
		self.Page:Destroy()
		self.Page = nil
	end
end

function Tab:Remove()
	self.Window:_RemoveTab(self)
end

return Tab
