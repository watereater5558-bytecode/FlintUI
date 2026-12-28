local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Config = require("../core/Config")
local Filesystem = require("../core/Filesystem")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Pointer = require("../core/Pointer")
local Services = require("../core/Services")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Primitives = require("./Primitives")
local Tab = require("./Tab")
local Tooltip = require("./Tooltip")

local Window = {}
Window.__index = Window

local kindIcons = {
	Section = "lucide:list",
	Paragraph = "lucide:align-left",
	Label = "lucide:type",
	Divider = "lucide:minus",
	Space = "lucide:move-vertical",
	Badge = "lucide:tag",
	Stat = "lucide:bar-chart-3",
	Progress = "lucide:loader",
	Code = "lucide:code",
	Console = "lucide:terminal",
	Image = "lucide:image",
	Viewport = "lucide:box",
	Button = "lucide:mouse-pointer-click",
	ButtonGroup = "lucide:layout-grid",
	Custom = "lucide:puzzle",
	Toggle = "lucide:toggle-left",
	Checkbox = "lucide:square-check",
	Slider = "lucide:sliders-horizontal",
	Input = "lucide:text-cursor-input",
	Colorpicker = "lucide:palette",
	Keybind = "lucide:keyboard",
	Dropdown = "lucide:chevron-down",
	Accordion = "lucide:chevrons-up-down",
	Group = "lucide:layout-grid",
	HStack = "lucide:columns-2",
	VStack = "lucide:rows-2",
	Segmented = "lucide:sliders-horizontal",
	Chips = "lucide:tag",
	Stepper = "lucide:plus",
	Callout = "lucide:info",
	KeyValue = "lucide:list",
	RangeSlider = "lucide:sliders-horizontal",
	Sparkline = "lucide:activity",
	Groupbox = "lucide:box",
	ScrollingFrame = "lucide:list",
	SearchBar = "lucide:search",
	ConfigManager = "lucide:save",
	ThemeManager = "lucide:palette",
	MultiDropdown = "lucide:chevron-down",
	Textbox = "lucide:text-cursor-input",
	Separator = "lucide:minus",
	Tab = "lucide:app-window",
}

local function Pick(source, primary, secondary, fallback)
	if source[primary] ~= nil then
		return source[primary]
	end
	if secondary and source[secondary] ~= nil then
		return source[secondary]
	end
	return fallback
end

local function ResolveKeyConfig(library, props)
	local config = props.KeySystem
	if config == nil then
		config = library.DefaultKeySystem
	end
	if config == true then
		config = library.DefaultKeySystem
	end
	if typeof(config) ~= "table" then
		return nil
	end
	return config
end

function Window.new(library, props)
	props = props or {}
	local self = setmetatable({}, Window)
	self.Library = library
	self.Index = Util.GenerateGUID()
	self.UniqueId = props.Id or props.UniqueId
	self.Title = tostring(Pick(props, "Title", "name", "FlintUI"))
	self.Subtitle = Pick(props, "Subtitle", "subtitle", "Script Hub")
	self.Author = props.Author
	self.Icon = Pick(props, "Icon", "icon", "lucide:sparkles")
	self.IconColor = props.IconColor or "Accent"
	self.Tabs = {}
	self.AllElements = {}
	self._Registry = {}
	self._Dropdowns = {}
	self._Connections = {}
	self._DialogStack = {}
	self._Dialogs = {}
	self._DialogZ = 100
	self._NextSidebarOrder = 0
	self._SaveToken = 0
	self._Dirty = false
	self._ConfigApplied = false
	self._LoadingConfig = false
	self._LoadedConfig = nil
	self.Opened = false
	self.Destroyed = false
	self.Maximized = false
	self._SearchOpen = false
	self._RecordingKeybind = nil
	self.SelectedTab = nil
	self.ReducedMotion = props.ReducedMotion == true
	self.Draggable = props.Draggable ~= false
	self.Resizable = props.Resizable ~= false
	self.DockEnabled = props.Dock ~= false
	self.DockVisible = false
	self.Key = props.Key or library.Key
	self._KeyConfig = ResolveKeyConfig(library, props)
	self._GatePending = false
	self._OwnedKeySystem = nil

	local viewport = Services.Viewport()
	local compactProp = Pick(props, "Compact", "SidebarOnlyIcon", false)
	local responsive = props.Responsive ~= false
	self.Compact = compactProp == true or (responsive and viewport.X < 760)
	self.SidebarWidth = self.Compact and 72 or (props.SidebarWidth or 196)
	self.Radius = props.Radius or 24
	self.MinSize = props.MinSize or Vector2.new(self.Compact and 480 or 560, self.Compact and 380 or 400)
	self.MaxSize = props.MaxSize or Vector2.new(1500, 1000)
	local defaultSize = self.Compact and Vector2.new(600, 480) or Vector2.new(720, 500)
	self.Size = props.Size or defaultSize
	self.MinSize = Vector2.new(math.min(self.MinSize.X, self.Size.X), math.min(self.MinSize.Y, self.Size.Y))

	self.ProfileWidth = props.ProfileWidth or 224
	self.ProfileGap = props.ProfileGap or 12
	local userProps = Pick(props, "User", "Profile", nil)
	local userEnabled = true
	local anonymous = false
	local userOnClick = nil
	if userProps == false then
		userEnabled = false
	elseif typeof(userProps) == "table" then
		userEnabled = userProps.Enabled ~= false
		anonymous = userProps.Anonymous == true
		userOnClick = userProps.OnClick
	end
	if not Services.LocalPlayer then
		userEnabled = false
	end
	if self.Compact or Pick(props, "ProfilePanel", "profilePanel", true) == false then
		userEnabled = false
	end
	self.ProfileEnabled = userEnabled
	self.ProfileLeft = userEnabled and (self.ProfileWidth + self.ProfileGap) or 0
	self._ProfileAnonymous = anonymous
	self._ProfileOnClick = userOnClick

	local scaleOverride = props.Scale
	self._ScaleOverride = scaleOverride
	function self:_ComputeScale()
		if Util.IsFinite(scaleOverride) then
			return Util.Clamp(scaleOverride, 0.35, 1.3)
		end
		local vp = Services.Viewport()
		local fitX = (vp.X - 24) / (self.Size.X + self.ProfileLeft)
		local fitY = (vp.Y - 24) / self.Size.Y
		return Util.Clamp(math.min(fitX, fitY, 1.08), 0.4, 1.08)
	end
	self.Scale = self:_ComputeScale()
	self.Offset = Vector2.new(self.ProfileLeft * self.Scale / 2, 0)

	if props.Theme then
		Theme:SetTheme(props.Theme)
	end
	local accent = props.Accent or props.AccentColor
	if accent then
		Theme:SetAccent(accent)
	end
	if props.Haptics ~= nil then
		Haptic.SetEnabled(props.Haptics == true)
	end

	local screenGui = Primitives.Create("ScreenGui", {
		Name = "FlintUI_" .. string.sub(self.Index, 1, 8),
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 2000 + #library.Windows * 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = true,
	})
	if library and library.TagScreenGui then
		library:TagScreenGui(screenGui)
	end
	Services.Protect(screenGui)
	screenGui.Parent = props.Parent or Services.Container
	self.ScreenGui = screenGui
	self.Tooltip = Tooltip.new(screenGui)
	Haptic.SetContainer(screenGui)

	local holder = Primitives.Create("Frame", {
		Name = "Holder",
		Parent = screenGui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, self.Offset.X, 0.5, self.Offset.Y),
		Size = UDim2.fromOffset(self.Size.X * self.Scale, self.Size.Y * self.Scale),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = false,
		ZIndex = 10,
	})
	self.Holder = holder
	local stage = Primitives.Create("Frame", {
		Name = "Stage",
		Parent = holder,
		Size = UDim2.fromOffset(self.Size.X, self.Size.Y),
		Position = UDim2.fromScale(0, 0),
		AnchorPoint = Vector2.new(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
	})
	local stageScale = Primitives.Create("UIScale", {
		Parent = stage,
		Scale = self.Scale,
	})
	self.Stage = stage
	self.StageScale = stageScale

	local blurBackdrop = nil
	local blurObject = nil
	if Capabilities.UIBlur and props.GlassBlur ~= false and props.Blur ~= false then
		blurBackdrop = Primitives.Create("Frame", {
			Name = "BlurBackdrop",
			Parent = stage,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 0,
			Active = false,
		})
		Primitives.Corner(blurBackdrop, self.Radius)
		local ok, blur = pcall(Instance.new, "UIBlur")
		if ok and blur then
			local configured = pcall(function()
				blur.Strength = "Heavy"
				blur.Color = Color3.new(1, 1, 1)
				blur.Transparency = 1
				blur.Parent = blurBackdrop
			end)
			if configured then
				blurObject = blur
			end
		end
	end
	self.BlurBackdrop = blurBackdrop
	self.BlurObject = blurObject

	local shell = Primitives.Create(Capabilities.CanvasGroup and "CanvasGroup" or "Frame", {
		Name = "Shell",
		Parent = stage,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
		GroupTransparency = Capabilities.CanvasGroup and 1 or nil,
	})
	local shellScale = Primitives.Create("UIScale", {
		Parent = shell,
		Scale = 0.95,
	})
	self.Shell = shell
	self.ShellScale = shellScale

	local shadowFallback = nil
	if not Capabilities.UIShadow then
		shadowFallback = Primitives.Create("Frame", {
			Name = "ShadowFallback",
			Parent = shell,
			Position = UDim2.new(0, 0, 0, 10),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.72,
			BorderSizePixel = 0,
			ZIndex = 1,
			Active = false,
		})
		Primitives.Corner(shadowFallback, self.Radius)
	end
	self.ShadowFallback = shadowFallback

	local base = Primitives.Create("Frame", {
		Name = "Base",
		Parent = shell,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 2,
	})
	Primitives.Corner(base, self.Radius)
	Primitives.GradientFill(base, "BackdropTop", "BackdropBottom", 125, "Backdrop")
	Primitives.Shadow(base, "Shadow", 58, 22, -20, -16, 0.12)
	self.Base = base

	local function AddBaseGlow(name, token, rotation, keypoints)
		local glow = Primitives.Create("Frame", {
			Name = name,
			Parent = base,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 1,
		})
		Primitives.Corner(glow, self.Radius)
		local gradient = Primitives.Create("UIGradient", {
			Parent = glow,
		})
		Theme:BindGlow(gradient, token, rotation, keypoints)
		return glow
	end
	self._BlobTweens = {}
	AddBaseGlow("GlowAccent", "Accent", 35, {
		{ 0, 0.80 },
		{ 0.42, 0.94 },
		{ 1, 1 },
	})
	AddBaseGlow("GlowAccent2", "Accent2", 215, {
		{ 0, 0.88 },
		{ 0.40, 0.97 },
		{ 1, 1 },
	})
	Primitives.AddSheen(base, self.Radius, 0.92, 2)
	Primitives.TopHighlight(base, 64, 0.52, 3)

	local rim = Primitives.Create("Frame", {
		Name = "Rim",
		Parent = shell,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 80,
	})
	Primitives.Corner(rim, self.Radius)
	Primitives.Stroke(rim, "GlassHighlight", 1.2, 0)
	local edge = Primitives.Create("Frame", {
		Name = "Edge",
		Parent = rim,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 81,
	})
	Primitives.Corner(edge, math.max(self.Radius - 1, 0))
	Primitives.Stroke(edge, "GlassEdge", 1, 0.78)

	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = shell,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
	})
	self.Content = content

	local titlebar = Primitives.Create("Frame", {
		Name = "Titlebar",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 54),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
	})
	self.Titlebar = titlebar

	local traffic = Primitives.Create("Frame", {
		Name = "TrafficLights",
		Parent = titlebar,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 18, 0.5, 0),
		Size = UDim2.fromOffset(62, 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 13,
	})
	local trafficDefs = {
		{
			token = "MacRed",
			glyph = "×",
			action = function()
				self:Close()
			end,
		},
		{
			token = "MacYellow",
			glyph = "−",
			action = function()
				self:Close()
			end,
		},
		{
			token = "MacGreen",
			glyph = "+",
			action = function()
				self:ToggleMaximize()
			end,
		},
	}
	for index, def in trafficDefs do
		local light = Primitives.Create("TextButton", {
			Name = def.token,
			Parent = traffic,
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.fromOffset((index - 1) * 20, 2),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Text = def.glyph,
			FontFace = Fonts.Get("Bold"),
			TextSize = 10,
			TextColor3 = Color3.fromRGB(45, 32, 22),
			TextTransparency = 1,
			AutoButtonColor = false,
			ZIndex = 14,
		})
		Primitives.Corner(light, 999)
		Primitives.Stroke(light, "GlassEdge", 0.6, 0.72)
		Theme:Bind(light, "BackgroundColor3", def.token)
		light.MouseEnter:Connect(function()
			Anim.Tween(light, 0.12, {
				TextTransparency = 0.15,
			})
		end)
		light.MouseLeave:Connect(function()
			Anim.Tween(light, 0.12, {
				TextTransparency = 1,
			})
		end)
		light.Activated:Connect(function()
			Haptic.Click()
			def.action()
		end)
	end

	local titleGroup = Primitives.Create("Frame", {
		Name = "TitleGroup",
		Parent = titlebar,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = self.Compact and UDim2.fromOffset(140, 24) or UDim2.new(0, 0, 0, 26),
		AutomaticSize = self.Compact and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
	})
	Primitives.Create("UIListLayout", {
		Parent = titleGroup,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
	})
	local titleIcon = Icon.Create({
		Parent = titleGroup,
		Icon = self.Icon,
		Size = 18,
		Color = self.IconColor,
		LayoutOrder = 1,
		Name = "TitleIcon",
	})
	self.TitleIcon = titleIcon
	local titleLabel = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = titleGroup,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = self.Compact and UDim2.new(1, -26, 1, 0) or UDim2.new(0, 0, 1, 0),
		AutomaticSize = self.Compact and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		Text = self.Title,
		TextSize = 14,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = 2,
		ZIndex = 12,
	})
	Theme:Bind(titleLabel, "TextColor3", "Text")
	self.TitleLabel = titleLabel
	local subtitleLabel = nil
	if not self.Compact and self.Subtitle and self.Subtitle ~= "" then
		subtitleLabel = Primitives.Create("TextLabel", {
			Name = "Subtitle",
			Parent = titleGroup,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = tostring(self.Subtitle),
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			LayoutOrder = 3,
			ZIndex = 12,
		})
		Theme:Bind(subtitleLabel, "TextColor3", "TextMuted")
	end
	self.SubtitleLabel = subtitleLabel

	local rightActions = Primitives.Create("Frame", {
		Name = "Actions",
		Parent = titlebar,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.new(0, 0, 0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 13,
	})
	Primitives.Create("UIListLayout", {
		Parent = rightActions,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
	})
	local tagsFrame = Primitives.Create("Frame", {
		Name = "Tags",
		Parent = rightActions,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 14,
	})
	Primitives.Create("UIListLayout", {
		Parent = tagsFrame,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
	})
	self.TagsFrame = tagsFrame

	local themeButton = nil
	if Pick(props, "ShowSearch", "Search", true) ~= false then
		local searchButton = Primitives.IconButton({
			Parent = rightActions,
			Icon = "lucide:search",
			Size = 28,
			IconSize = 15,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextSecondary",
			HoverFill = "CardHover",
			HoverStroke = "CardBorderHover",
			HoverColor = "Text",
			LayoutOrder = 2,
			Name = "Search",
			OnClick = function()
				self:OpenSearch()
			end,
		})
		searchButton.Instance.ZIndex = 14
		self.SearchButton = searchButton
	end
	if Pick(props, "ShowThemeToggle", "ThemeToggle", true) ~= false then
		themeButton = Primitives.IconButton({
			Parent = rightActions,
			Icon = "lucide:sun",
			Size = 28,
			IconSize = 15,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextSecondary",
			HoverFill = "CardHover",
			HoverStroke = "CardBorderHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			Name = "Theme",
			OnClick = function()
				Theme:ToggleTheme()
			end,
		})
		themeButton.Instance.ZIndex = 14
		self.ThemeButton = themeButton
	end
	local function SyncThemeIcon()
		if not themeButton then
			return
		end
		local isLight = string.find(string.lower(Theme.Current), "light", 1, true) ~= nil
		themeButton:SetIcon(isLight and "lucide:moon" or "lucide:sun")
	end
	SyncThemeIcon()
	self:_Track(Theme.OnChange:Connect(SyncThemeIcon))

	local dragArea = Primitives.Create("Frame", {
		Name = "DragArea",
		Parent = titlebar,
		Position = UDim2.new(0, 92, 0, 0),
		Size = UDim2.new(1, -(92 + (self.Compact and 74 or 138)), 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 8,
	})
	self.DragArea = dragArea

	local sidebar = Primitives.Create("Frame", {
		Name = "Sidebar",
		Parent = content,
		Position = UDim2.new(0, 0, 0, 54),
		Size = UDim2.new(0, self.SidebarWidth, 1, -54 - 12),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 11,
	})
	self.Sidebar = sidebar

	self.User = {
		Enabled = self.ProfileEnabled,
		Anonymous = self._ProfileAnonymous,
		OnClick = self._ProfileOnClick,
	}

	local tabScroll = Primitives.Create("ScrollingFrame", {
		Name = "Tabs",
		Parent = sidebar,
		Position = UDim2.new(0, 0, 0, 6),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 11,
	})
	Primitives.Create("UIPadding", {
		Parent = tabScroll,
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	})
	Primitives.Create("UIListLayout", {
		Parent = tabScroll,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 4),
	})
	self.TabScroll = tabScroll

	local showFooter = Pick(props, "ShowFooter", "Footer", true) ~= false
	local footerHeight = showFooter and 26 or 0
	local panel = Primitives.Create("Frame", {
		Name = "Panel",
		Parent = content,
		Position = UDim2.new(0, self.SidebarWidth, 0, 54),
		Size = UDim2.new(1, -self.SidebarWidth - 12, 1, -54 - 12 - (showFooter and footerHeight + 6 or 0)),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 10,
	})
	Primitives.Corner(panel, 20)
	Primitives.GradientFill(panel, "PanelTop", "PanelBottom", 125, "Panel")
	Primitives.Stroke(panel, "CardBorder", 1, 0)
	Primitives.AddSheen(panel, 20, 0.92, 11)
	Primitives.TopHighlight(panel, 48, 0.52, 12)
	self.Panel = panel
	local pages = Primitives.Create("Frame", {
		Name = "Pages",
		Parent = panel,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
	})
	self.Pages = pages

	if showFooter then
		local footer = Primitives.Create("Frame", {
			Name = "StatusFooter",
			Parent = content,
			Position = UDim2.new(0, self.SidebarWidth, 1, -footerHeight - 10),
			Size = UDim2.new(1, -self.SidebarWidth - 12, 0, footerHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 12,
		})
		local statusLeft = Primitives.Create("Frame", {
			Name = "Left",
			Parent = footer,
			Size = UDim2.new(0.6, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
		Primitives.Create("UIListLayout", {
			Parent = statusLeft,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
		})
		local statusDot = Primitives.Create("Frame", {
			Name = "Dot",
			Parent = statusLeft,
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		Primitives.Corner(statusDot, 999)
		Theme:Bind(statusDot, "BackgroundColor3", "Success")
		local footerText = Primitives.Create("TextLabel", {
			Name = "StatusText",
			Parent = statusLeft,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = "FlintUI v" .. tostring(library.Version or "1.2.0"),
			TextSize = 11,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
		})
		Theme:Bind(footerText, "TextColor3", "TextMuted")
		self.FooterLabel = footerText

		local toggleKeyHint = props.ToggleKey
		if toggleKeyHint == nil then
			toggleKeyHint = Enum.KeyCode.RightShift
		end
		if toggleKeyHint ~= false then
			local keyPill = Primitives.Pill({
				Parent = footer,
				Text = Util.KeyName(Util.NormalizeKey(toggleKeyHint)) .. " to toggle",
				Fill = "Card",
				Stroke = "CardBorder",
				TextColor = "TextMuted",
				Height = 20,
				TextSize = 10,
				PaddingX = 8,
				ZIndex = 13,
			})
			keyPill.Instance.AnchorPoint = Vector2.new(1, 0.5)
			keyPill.Instance.Position = UDim2.new(1, -2, 0.5, 0)
			self.FooterKeyPill = keyPill
		end
		self.StatusFooter = footer
	end
	self:_BuildProfilePanel()

	local dock = Primitives.Create("TextButton", {
		Name = "Dock",
		Parent = screenGui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.new(0, 0, 0, 46),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 200,
	})
	Primitives.Corner(dock, 999)
	Theme:Bind(dock, "BackgroundColor3", "Dock")
	Primitives.Stroke(dock, "GlassHighlight", 1.2, 0)
	Primitives.Shadow(dock, "Shadow", 28, 10, -8, -8, 0.35)
	local dockScale = Primitives.Create("UIScale", {
		Parent = dock,
		Scale = Util.Clamp(self.Scale, 0.82, 1.05),
	})
	Primitives.Create("UIPadding", {
		Parent = dock,
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 18),
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = dock,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 9),
	})
	local dockIcon = Icon.Create({
		Parent = dock,
		Icon = self.Icon,
		Size = 18,
		Color = "Accent",
		LayoutOrder = 1,
	})
	dockIcon.Instance.ZIndex = 203
	local dockTitle = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = dock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = self.Title,
		TextSize = 14,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
		ZIndex = 203,
	})
	Theme:Bind(dockTitle, "TextColor3", "Text")
	local dockHint = Primitives.Create("TextLabel", {
		Name = "Hint",
		Parent = dock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "Click to open",
		TextSize = 12,
		FontFace = Fonts.Get("Regular"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 3,
		ZIndex = 203,
	})
	Theme:Bind(dockHint, "TextColor3", "TextMuted")
	dock.MouseEnter:Connect(function()
		Anim.Scale(dockScale, Util.Clamp(self.Scale, 0.82, 1.05) * 1.05, 0.18)
	end)
	dock.MouseLeave:Connect(function()
		Anim.Scale(dockScale, Util.Clamp(self.Scale, 0.82, 1.05), 0.18)
	end)
	dock.Activated:Connect(function()
		Haptic.Click()
		self:Open()
	end)
	self.Dock = dock
	self.DockScale = dockScale
	self.DockIcon = dockIcon
	self.DockTitle = dockTitle

	local resizeHandle = Primitives.Create("Frame", {
		Name = "ResizeHandle",
		Parent = stage,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(26, 26),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		Visible = self.Resizable,
		ZIndex = 90,
	})
	local grip = Icon.Create({
		Parent = resizeHandle,
		Icon = "lucide:move-diagonal",
		Size = 14,
		Color = "TextMuted",
	})
	grip.Instance.AnchorPoint = Vector2.new(1, 1)
	grip.Instance.Position = UDim2.new(1, -5, 1, -5)
	self.ResizeHandle = resizeHandle
	self.ResizeGrip = grip

	self.Flags = setmetatable({}, {
		__index = function(_, flag)
			local element = self._Registry[flag]
			return element and element.Value
		end,
		__newindex = function(_, flag, value)
			local element = self._Registry[flag]
			if element and element.Set then
				element:Set(value)
			else
				warn("[FlintUI] No control is registered with flag '" .. tostring(flag) .. "'")
			end
		end,
		__iter = function()
			local flag
			return function()
				local element
				flag, element = next(self._Registry, flag)
				if flag then
					return flag, element.Value
				end
				return nil
			end
		end,
	})

	Config.Init(self, Pick(props, "Config", "configuration", nil) or {})
	if self.Config.AutoLoad then
		Config.Read(self)
	end

	self:_WireDrag(dragArea)
	self:_WireResize(resizeHandle)
	self:_WireGlobalInput(props)
	self:_WireViewport()

	table.insert(library.Windows, self)
	library:FocusWindow(self)
	self:_Track(library.KeyChanged:Connect(function(key)
		self:_SetProfileKey(key)
	end))
	if self._KeyConfig and not library.KeySystemUnlocked then
		self:_StartKeyGate(self._KeyConfig)
	end
	if not self._GatePending and Pick(props, "Opened", "AutoOpen", true) ~= false then
		task.defer(function()
			if not self.Destroyed and not self.Opened then
				self:Open()
			end
		end)
	end
	return self
end

function Window:_ProfileInfoCard(parent, options)
	local card = Primitives.Create("Frame", {
		Name = "Profile_" .. tostring(options.Label),
		Parent = parent,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = options.LayoutOrder,
		ZIndex = 6,
	})
	Primitives.Corner(card, 12)
	Theme:Bind(card, "BackgroundColor3", "Card", 0.02)
	Primitives.Stroke(card, "CardBorder", 1, 0.02)
	Primitives.Create("UIPadding", {
		Parent = card,
		PaddingTop = UDim.new(0, 9),
		PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 9),
		PaddingRight = UDim.new(0, 9),
	})
	Primitives.Create("UIListLayout", {
		Parent = card,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 9),
	})
	local badge = Primitives.Create("Frame", {
		Name = "IconBadge",
		Parent = card,
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 7,
	})
	Primitives.Corner(badge, 8)
	Theme:Bind(badge, "BackgroundColor3", "AccentSoft", 0.02)
	local icon = Icon.Create({
		Parent = badge,
		Icon = options.Icon,
		Size = 14,
		Color = "Accent",
		Name = "Icon",
	})
	icon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	icon.Instance.ZIndex = 8
	local textBlock = Primitives.Create("Frame", {
		Name = "Text",
		Parent = card,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -80, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 7,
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
		Padding = UDim.new(0, 1),
	})
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = textBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = string.upper(tostring(options.Label)),
		TextSize = 10,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 7,
	})
	Theme:Bind(label, "TextColor3", "TextMuted")
	local valueLabel = Primitives.Create("TextLabel", {
		Name = "Value",
		Parent = textBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(options.Value or ""),
		TextSize = options.Code and 11 or 12,
		FontFace = options.Code and Fonts.Code() or Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 7,
	})
	Theme:Bind(valueLabel, "TextColor3", options.ValueColor or "Text")
	local currentValue = tostring(options.Value or "")
	local copyButton = nil
	if options.Copyable ~= false then
		copyButton = Primitives.IconButton({
			Parent = card,
			Icon = "lucide:copy",
			Size = 24,
			IconSize = 13,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverStroke = "CardBorderHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			Name = "Copy",
			ZIndex = 7,
		})
		copyButton.Instance.Activated:Connect(function()
			if currentValue == "" or currentValue == "Hidden" or currentValue == "Unavailable" then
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
		Instance = card,
		ValueLabel = valueLabel,
		CopyButton = copyButton,
	}
	function handle:SetValue(value)
		currentValue = tostring(value or "")
		valueLabel.Text = currentValue
		return self
	end
	return handle
end

function Window:_LoadProfileAvatar()
	local player = Services.LocalPlayer
	local image = self.ProfileAvatarImage
	local fallback = self.ProfileAvatarFallback
	if not player or not image then
		return
	end
	if self.User and self.User.Anonymous then
		image.Visible = false
		fallback.Instance.Visible = true
		return
	end
	task.spawn(function()
		local ok, content = pcall(function()
			return Services.Players:GetUserThumbnailAsync(
				player.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size420x420
			)
		end)
		if self.Destroyed or not image.Parent then
			return
		end
		if self.User and self.User.Anonymous then
			image.Visible = false
			fallback.Instance.Visible = true
			return
		end
		if ok and typeof(content) == "string" and content ~= "" then
			image.Image = content
			image.Visible = true
			fallback.Instance.Visible = false
		else
			image.Visible = false
			fallback.Instance.Visible = true
		end
	end)
end

function Window:_RefreshProfile()
	local player = Services.LocalPlayer
	if not player or not self.ProfilePanel then
		return
	end
	local anon = self.User and self.User.Anonymous == true
	self.ProfileNameLabel.Text = anon and "Anonymous" or player.DisplayName
	self.ProfileHandleLabel.Text = anon and "@anonymous" or ("@" .. player.Name)
	self.ProfileUserIdCard:SetValue(anon and "Hidden" or tostring(player.UserId))
	self.ProfileHwidCard:SetValue(anon and "Hidden" or Util.GetHWID())
	local key = self.Key
	local showKey = not anon and typeof(key) == "string" and key ~= ""
	self.ProfileKeyCard.Instance.Visible = showKey
	if showKey then
		self.ProfileKeyCard:SetValue(key)
	end
	self:_LoadProfileAvatar()
end

function Window:_SetProfileKey(key)
	self.Key = key
	if self.ProfilePanel then
		self:_RefreshProfile()
	end
end

function Window:_OnKeyUnlocked(key)
	self._GatePending = false
	self:_SetProfileKey(key or self.Library.Key or self.Key)
	if not self.Destroyed then
		self:Open()
	end
end

function Window:_StartKeyGate(config)
	if self.Destroyed or not config then
		return
	end
	local cfg = table.clone(config)
	if cfg.CanClose == nil then
		cfg.CanClose = false
	end
	self._GatePending = true
	local keySystem = self.Library._GateKeySystem
	if not keySystem or keySystem.Destroyed or (keySystem.Closed and not keySystem.Unlocked) then
		keySystem = self.Library:KeySystem(cfg)
		self.Library._GateKeySystem = keySystem
	end
	self._OwnedKeySystem = keySystem
	if keySystem.Unlocked then
		self:_OnKeyUnlocked(keySystem.Key or self.Library.Key or "")
		return
	end
	self:_Track(keySystem.UnlockedSignal:Connect(function(key)
		if key ~= nil then
			self:_OnKeyUnlocked(key)
		end
	end))
end

function Window:_BuildProfilePanel()
	if not self.ProfileEnabled then
		return
	end
	local player = Services.LocalPlayer
	if not player then
		return
	end
	local windowSelf = self
	local width = self.ProfileWidth
	local radius = self.Radius
	local useCanvas = Capabilities.CanvasGroup
	local panel = Primitives.Create(useCanvas and "CanvasGroup" or "Frame", {
		Name = "ProfilePanel",
		Parent = self.Stage,
		Position = UDim2.new(0, -(width + self.ProfileGap), 0, 0),
		Size = UDim2.new(0, width, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		Visible = true,
		ZIndex = 3,
		GroupTransparency = 0,
	})
	Primitives.Corner(panel, radius)
	Primitives.AddGradientBackground(panel, radius, "PanelTop", "PanelBottom", 125, "Panel", 0)
	Primitives.Stroke(panel, "CardBorder", 1, 0)
	Primitives.Shadow(panel, "Shadow", 46, 18, -12, -12, 0.16)
	local glow = Primitives.Create("Frame", {
		Name = "ProfileGlow",
		Parent = panel,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	})
	Primitives.Corner(glow, radius)
	local glowGradient = Primitives.Create("UIGradient", {
		Parent = glow,
	})
	Theme:BindGlow(glowGradient, "Accent", 35, {
		{ 0, 0.86 },
		{ 0.45, 0.96 },
		{ 1, 1 },
	})
	Primitives.AddSheen(panel, radius, 0.92, 2)
	Primitives.TopHighlight(panel, 44, 0.58, 3)
	local profileScale = Primitives.Create("UIScale", {
		Parent = panel,
		Scale = 0.95,
	})
	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "ProfileScroll",
		Parent = panel,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 5,
	})
	Primitives.Create("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, 16),
		PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = scroll,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 11),
	})

	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = scroll,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 6,
	})
	local headerLabel = Primitives.Create("TextLabel", {
		Name = "Heading",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -62, 1, 0),
		Text = "ACCOUNT",
		TextSize = 10,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 6,
	})
	Theme:Bind(headerLabel, "TextColor3", "TextMuted")
	local status = Primitives.Create("Frame", {
		Name = "Status",
		Parent = header,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	Primitives.Corner(status, 999)
	Theme:Bind(status, "BackgroundColor3", "SuccessSoft", 0.02)
	Primitives.Create("UIPadding", {
		Parent = status,
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	})
	Primitives.Create("UIListLayout", {
		Parent = status,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
	})
	local dot = Primitives.Create("Frame", {
		Name = "Dot",
		Parent = status,
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 7,
	})
	Primitives.Corner(dot, 999)
	Theme:Bind(dot, "BackgroundColor3", "Success")
	local statusLabel = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = status,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "Online",
		TextSize = 10,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		LayoutOrder = 2,
		ZIndex = 7,
	})
	Theme:Bind(statusLabel, "TextColor3", "Success")

	local avatarWrap = Primitives.Create("Frame", {
		Name = "Avatar",
		Parent = scroll,
		Size = UDim2.fromOffset(84, 84),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = 2,
		ZIndex = 6,
	})
	Primitives.Corner(avatarWrap, 999)
	Theme:Bind(avatarWrap, "BackgroundColor3", "AccentSoft", 0.04)
	Primitives.Stroke(avatarWrap, "AccentBorder", 1.5, 0.1)
	Primitives.Shadow(avatarWrap, "Accent", 22, 4, 0, 0, 0.45)
	local avatarClip = Primitives.Create("Frame", {
		Name = "AvatarClip",
		Parent = avatarWrap,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(74, 74),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 7,
	})
	Primitives.Corner(avatarClip, 999)
	local avatarImage = Primitives.Create("ImageLabel", {
		Name = "Image",
		Parent = avatarClip,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScaleType = Enum.ScaleType.Crop,
		Visible = false,
		ZIndex = 7,
	})
	Primitives.Corner(avatarImage, 999)
	local avatarFallback = Icon.Create({
		Parent = avatarWrap,
		Icon = "lucide:user",
		Size = 32,
		Color = "Accent",
		Name = "AvatarFallback",
	})
	avatarFallback.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	avatarFallback.Instance.Position = UDim2.fromScale(0.5, 0.5)
	avatarFallback.Instance.ZIndex = 7
	if typeof(self._ProfileOnClick) == "function" then
		local avatarHit = Primitives.Create("TextButton", {
			Name = "Hitbox",
			Parent = avatarWrap,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 9,
		})
		avatarHit.Activated:Connect(function()
			Haptic.Click()
			Util.SafeCall("Profile.OnClick", self._ProfileOnClick)
		end)
	end
	local nameLabel = Primitives.Create("TextLabel", {
		Name = "DisplayName",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = player.DisplayName,
		TextSize = 19,
		FontFace = Fonts.Get("Bold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		LayoutOrder = 3,
		ZIndex = 6,
	})
	Theme:Bind(nameLabel, "TextColor3", "Text")
	local handleLabel = Primitives.Create("TextLabel", {
		Name = "Username",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "@" .. player.Name,
		TextSize = 12,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		LayoutOrder = 4,
		ZIndex = 6,
	})
	Theme:Bind(handleLabel, "TextColor3", "TextMuted")
	local divider = Primitives.Create("Frame", {
		Name = "Divider",
		Parent = scroll,
		Size = UDim2.new(1, -8, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 5,
		ZIndex = 6,
	})
	Theme:Bind(divider, "BackgroundColor3", "Separator")

	self.ProfilePanel = panel
	self.ProfileScroll = scroll
	self.ProfileScale = profileScale
	self.ProfileAvatarImage = avatarImage
	self.ProfileAvatarFallback = avatarFallback
	self.ProfileNameLabel = nameLabel
	self.ProfileHandleLabel = handleLabel
	self.ProfileUserIdCard = self:_ProfileInfoCard(scroll, {
		Icon = "lucide:id-card",
		Label = "User ID",
		Value = tostring(player.UserId),
		LayoutOrder = 6,
	})
	self.ProfileHwidCard = self:_ProfileInfoCard(scroll, {
		Icon = "lucide:fingerprint",
		Label = "HWID",
		Value = Util.GetHWID(),
		Code = true,
		LayoutOrder = 7,
	})
	self.ProfileKeyCard = self:_ProfileInfoCard(scroll, {
		Icon = "lucide:key-round",
		Label = "License Key",
		Value = "",
		Code = true,
		LayoutOrder = 8,
	})
	self.ProfileKeyCard.Instance.Visible = false
	local footer = Primitives.Create("TextLabel", {
		Name = "Footer",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "FlintUI Profile",
		TextSize = 10,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 9,
		ZIndex = 6,
	})
	Theme:Bind(footer, "TextColor3", "TextMuted")

	function self.User:SetEnabled(enabled)
		enabled = enabled == true and windowSelf.ProfilePanel ~= nil
		self.Enabled = enabled
		windowSelf.ProfileEnabled = enabled
		windowSelf.ProfileLeft = enabled and (windowSelf.ProfileWidth + windowSelf.ProfileGap) or 0
		if windowSelf.ProfilePanel then
			windowSelf.ProfilePanel.Visible = enabled
			windowSelf.ProfilePanel.GroupTransparency = 0
			if enabled then
				windowSelf.ProfileScale.Scale = 1
			end
		end
		if windowSelf._ClampOffset then
			windowSelf:_ClampOffset()
		end
		return self
	end
	function self.User:SetAnonymous(value)
		value = value == true
		self.Anonymous = value
		windowSelf:_RefreshProfile()
		return self
	end
	local customRowOrder = 20
	function self.User:AddRow(options)
		options = options or {}
		customRowOrder += 1
		return windowSelf:_ProfileInfoCard(scroll, {
			Icon = options.Icon or "lucide:info",
			Label = options.Label or "Info",
			Value = tostring(options.Value or ""),
			Code = options.Code == true,
			Copyable = options.Copyable ~= false,
			ValueColor = options.ValueColor,
			LayoutOrder = customRowOrder,
		})
	end
	self:_RefreshProfile()
end

function Window:_Track(connection)
	if connection and connection.Disconnect then
		self._Connections[#self._Connections + 1] = connection
	end
	return connection
end

function Window:_ComputeMaxScreenSize()
	local vp = Services.Viewport()
	local minW = self.MinSize.X * self.Scale
	local minH = self.MinSize.Y * self.Scale
	local reserve = (self.ProfileEnabled and not self.Maximized) and self.ProfileLeft or 0
	local maxW = math.max(minW, math.min(self.MaxSize.X * self.Scale, vp.X - 24 - reserve * self.Scale))
	local maxH = math.max(minH, math.min(self.MaxSize.Y * self.Scale, vp.Y - 24))
	return Vector2.new(maxW, maxH)
end

function Window:_ClampOffset()
	local vp = Services.Viewport()
	local reserve = (self.ProfilePanel and self.ProfilePanel.Visible and not self.Maximized) and self.ProfileLeft or 0
	local halfW = (self.Holder.Size.X.Offset + reserve * self.Scale) / 2
	local halfH = self.Holder.Size.Y.Offset / 2
	local centerX = vp.X / 2
	local centerY = vp.Y / 2
	local margin = 10
	local sideShift = reserve * self.Scale / 2
	local minX = margin - centerX + halfW + sideShift
	local maxX = vp.X - margin - centerX + halfW + sideShift
	local minY = margin - centerY + halfH
	local maxY = vp.Y - margin - centerY + halfH
	if minX > maxX then
		minX, maxX = 0, 0
	end
	if minY > maxY then
		minY, maxY = 0, 0
	end
	self.Offset = Vector2.new(Util.Clamp(self.Offset.X, minX, maxX), Util.Clamp(self.Offset.Y, minY, maxY))
	if self.Holder then
		self.Holder.Position = UDim2.new(0.5, self.Offset.X, 0.5, self.Offset.Y)
	end
end

function Window:_ApplyScreenSize(screenWidth, screenHeight)
	screenWidth = math.max(screenWidth, 160)
	screenHeight = math.max(screenHeight, 120)
	self.Holder.Size = UDim2.fromOffset(screenWidth, screenHeight)
	self.Stage.Size = UDim2.fromOffset(screenWidth / self.Scale, screenHeight / self.Scale)
	self.Size = Vector2.new(screenWidth / self.Scale, screenHeight / self.Scale)
end

function Window:SetSize(size)
	if typeof(size) ~= "Vector2" then
		return self
	end
	local screenW = Util.Clamp(size.X * self.Scale, self.MinSize.X * self.Scale, self:_ComputeMaxScreenSize().X)
	local screenH = Util.Clamp(size.Y * self.Scale, self.MinSize.Y * self.Scale, self:_ComputeMaxScreenSize().Y)
	self:_ApplyScreenSize(screenW, screenH)
	self.Maximized = false
	if self.ProfilePanel and self.ProfileEnabled then
		self.ProfilePanel.Visible = true
		self.ProfilePanel.GroupTransparency = 0
		self.ProfileScale.Scale = 1
	end
	self:_ClampOffset()
	return self
end

function Window:_WireDrag(dragArea)
	local drag = Pointer.Bind({
		Target = dragArea,
		CanStart = function()
			return self.Draggable and not self.Maximized and not self.Destroyed
		end,
		Start = function(_, cursor)
			self._DragStartCursor = cursor
			self._DragStartOffset = self.Offset
			self._DragMoved = false
		end,
		Move = function(cursor)
			if not self._DragStartCursor then
				return
			end
			local delta = cursor - self._DragStartCursor
			if delta.Magnitude > 3 then
				self._DragMoved = true
			end
			self.Offset = self._DragStartOffset + delta
			self:_ClampOffset()
		end,
		End = function()
			if self._DragMoved then
				self._DragStartCursor = nil
				return
			end
			self._DragStartCursor = nil
			local now = os.clock()
			if self._LastTitleClick and now - self._LastTitleClick < 0.34 then
				self._LastTitleClick = nil
				self:ToggleMaximize()
			else
				self._LastTitleClick = now
			end
		end,
	})
	self:_Track({
		Disconnect = function()
			drag.Disconnect()
		end,
	})
end

function Window:_WireResize(handle)
	local resize = Pointer.Bind({
		Target = handle,
		CanStart = function()
			return self.Resizable and not self.Maximized and not self.Destroyed
		end,
		Start = function(_, cursor)
			self._ResizeStartCursor = cursor
			self._ResizeStartSize = Vector2.new(self.Holder.Size.X.Offset, self.Holder.Size.Y.Offset)
			self._ResizeStartOffset = self.Offset
		end,
		Move = function(cursor)
			if not self._ResizeStartCursor then
				return
			end
			local delta = cursor - self._ResizeStartCursor
			local maxScreen = self:_ComputeMaxScreenSize()
			local newW = Util.Clamp(self._ResizeStartSize.X + delta.X, self.MinSize.X * self.Scale, maxScreen.X)
			local newH = Util.Clamp(self._ResizeStartSize.Y + delta.Y, self.MinSize.Y * self.Scale, maxScreen.Y)
			self:_ApplyScreenSize(newW, newH)
			self.Offset = self._ResizeStartOffset
				+ Vector2.new((newW - self._ResizeStartSize.X) / 2, (newH - self._ResizeStartSize.Y) / 2)
			self:_ClampOffset()
		end,
		End = function()
			self._ResizeStartCursor = nil
		end,
	})
	self:_Track({
		Disconnect = function()
			resize.Disconnect()
		end,
	})
end

function Window:_WireGlobalInput(props)
	local userInput = Services.UserInputService
	local toggleKey = props.ToggleKey
	if toggleKey == nil then
		toggleKey = Enum.KeyCode.RightShift
	end
	if toggleKey ~= false then
		toggleKey = Util.NormalizeKey(toggleKey)
	end
	self.ToggleKey = toggleKey ~= false and toggleKey or nil
	local escapeConnection = userInput.InputBegan:Connect(function(input, _processed)
		if self.Destroyed or input.KeyCode ~= Enum.KeyCode.Escape then
			return
		end
		if not self.Opened and not self._SearchOpen then
			return
		end
		if self._SearchOpen then
			self:CloseSearch()
			return
		end
		local top = self._DialogStack[#self._DialogStack]
		if top and top.Opened then
			top:Close()
		end
	end)
	self:_Track(escapeConnection)
	if self.ToggleKey then
		local toggleConnection = userInput.InputBegan:Connect(function(input, processed)
			if processed or self.Destroyed then
				return
			end
			if input.KeyCode ~= self.ToggleKey then
				return
			end
			if self._RecordingKeybind then
				return
			end
			local focused = userInput:GetFocusedTextBox()
			if focused then
				return
			end
			if self.Opened then
				self:Close()
			else
				self:Open()
			end
		end)
		self:_Track(toggleConnection)
	end
end

function Window:_WireViewport()
	local camera = Services.Workspace and Services.Workspace.CurrentCamera
	if camera then
		local connection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if self.Destroyed then
				return
			end
			if self.Maximized then
				local target =
					Vector2.new(math.max(Services.Viewport().X - 24, 320), math.max(Services.Viewport().Y - 24, 240))
				self.Offset = Vector2.new(0, 0)
				self.Holder.Position = UDim2.new(0.5, 0, 0.5, 0)
				self:_ApplyScreenSize(target.X, target.Y)
			else
				if not Util.IsFinite(self._ScaleOverride) then
					local newScale = self:_ComputeScale()
					if math.abs(newScale - self.Scale) > 0.01 then
						local baseSize = Vector2.new(self.Size.X, self.Size.Y)
						self.Scale = newScale
						if self.StageScale then
							self.StageScale.Scale = newScale
						end
						if self.DockScale then
							self.DockScale.Scale = Util.Clamp(newScale, 0.82, 1.05)
						end
						self.Holder.Size = UDim2.fromOffset(baseSize.X * newScale, baseSize.Y * newScale)
					end
				end
				self:_ClampOffset()
			end
		end)
		self:_Track(connection)
	end
end

function Window:_NextTabOrder()
	self._NextSidebarOrder += 10
	return self._NextSidebarOrder
end

function Window:_ResolveFlag(props, title, explicitFlag, saveProp)
	props = props or {}
	local flag = explicitFlag
	if flag == nil then
		flag = props.Flag
	end
	if flag == false then
		return nil
	end
	if flag == nil then
		if props.Save == false or props.ForgetState == true or saveProp == false then
			return nil
		end
		flag = Util.DeriveFlag(title)
	end
	return self:_UniqueFlag(tostring(flag))
end

function Window:_UniqueFlag(base)
	local candidate = base
	local index = 2
	while self._Registry[candidate] ~= nil do
		candidate = base .. "_" .. tostring(index)
		index += 1
	end
	return candidate
end

function Window:_RegisterControl(element, flag)
	if self.Destroyed or not element or not flag then
		return
	end
	if typeof(flag) ~= "string" or flag == "" then
		return
	end
	self._Registry[flag] = element
	element.Flag = flag
	if self._LoadedConfig and self._LoadedConfig[flag] ~= nil and not element._ConfigApplied then
		if self._ConfigApplied then
			task.defer(function()
				if self.Destroyed or element._ConfigApplied then
					return
				end
				local value = self._LoadedConfig[flag]
				local ok, decoded = pcall(element.Deserialize, element, value)
				if ok then
					element:Set(decoded)
				end
				element._ConfigApplied = true
			end)
		else
			task.defer(function()
				self:_ApplyLoadedConfig()
			end)
		end
	elseif not self._ConfigApplied then
		task.defer(function()
			self:_ApplyLoadedConfig()
		end)
	end
end

function Window:_ApplyLoadedConfig()
	if self._ConfigApplied or self.Destroyed then
		return
	end
	self._ConfigApplied = true
	if not self._LoadedConfig then
		return
	end
	Config.Apply(self, self._LoadedConfig)
end

function Window:_Persist(_element)
	if self._LoadingConfig or self.Destroyed then
		return
	end
	Config.ScheduleSave(self)
end

function Window:_CloseDropdowns(except)
	for dropdown in self._Dropdowns do
		if dropdown ~= except and dropdown._IsOpen then
			dropdown:_CloseMenu()
		end
	end
end

function Window:_FindKeybind(key, except)
	for _, element in self._Registry do
		if element ~= except and element.Kind == "Keybind" and element.Value == key then
			return element
		end
	end
	return nil
end

function Window:CreateTab(props)
	props = props or {}
	local tab = Tab.new(self, props)
	table.insert(self.Tabs, tab)
	if not self.SelectedTab and not tab.Locked and tab.Item.Visible then
		self:SelectTab(tab, true)
	end
	return tab
end

function Window:Tab(props)
	return self:CreateTab(props)
end

function Window:CreateSection(props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "RailSection_" .. tostring(props.Title or props.Name or "Section"),
		Parent = self.TabScroll,
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = self:_NextTabOrder(),
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	if not self.Compact and props.Icon then
		Icon.Create({
			Parent = root,
			Icon = props.Icon,
			Size = 12,
			Color = "TextMuted",
			LayoutOrder = 1,
		})
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = root,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = string.upper(tostring(props.Title or props.Name or "Section")),
		TextSize = 10,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		LayoutOrder = 2,
		Visible = not self.Compact,
	})
	Theme:Bind(label, "TextColor3", "TextMuted")
	local handle = {
		Instance = root,
		Label = label,
	}
	function handle:SetTitle(title)
		self.Title = tostring(title)
		label.Text = string.upper(self.Title)
		return self
	end
	function handle:Remove()
		if root.Parent then
			root:Destroy()
		end
	end
	return handle
end

function Window:Tag(props)
	props = props or {}
	local pill = Primitives.Pill({
		Parent = self.TagsFrame,
		Text = props.Title or props.Text or "Tag",
		Icon = props.Icon,
		Fill = props.Fill or props.Color or "AccentSoft",
		Stroke = props.Stroke or "AccentBorder",
		TextColor = props.TextColor or "Accent",
		IconColor = props.IconColor or props.TextColor or "Accent",
		Height = 22,
		TextSize = 10,
		PaddingX = 8,
		LayoutOrder = props.LayoutOrder,
	})
	local handle = {
		Instance = pill.Instance,
		Pill = pill,
	}
	function handle:SetTitle(title)
		pill:SetText(title)
		return self
	end
	function handle:SetText(title)
		pill:SetText(title)
		return self
	end
	function handle:SetColor(fill, stroke, text)
		pill:SetColor(fill, stroke, text)
		return self
	end
	function handle:SetIcon(icon)
		pill:SetIcon(icon)
		return self
	end
	function handle:Remove()
		pill:Destroy()
	end
	return handle
end

function Window:SelectTab(tabOrName, noAnimation)
	local target = tabOrName
	if typeof(target) == "string" then
		for _, tab in self.Tabs do
			if tab.Title == target or tab.Index == target then
				target = tab
				break
			end
		end
	end
	if typeof(target) ~= "table" or target.Window ~= self then
		return self
	end
	if target.Locked then
		return self
	end
	if self.SelectedTab == target then
		target:_SetSelected(true, true)
		return self
	end
	for _, tab in self.Tabs do
		if tab ~= target and tab.Selected then
			tab:_SetSelected(false, noAnimation == true)
		end
	end
	target:_SetSelected(true, noAnimation == true)
	self.SelectedTab = target
	return self
end

function Window:Navigate(tab)
	return self:SelectTab(tab)
end

function Window:_SelectFallbackTab(excluded)
	for _, tab in self.Tabs do
		if tab ~= excluded and not tab.Locked and tab.Item and tab.Item.Visible then
			self.SelectedTab = nil
			self:SelectTab(tab, true)
			return
		end
	end
	self.SelectedTab = nil
end

function Window:_RemoveTab(tab)
	local index = table.find(self.Tabs, tab)
	if index then
		table.remove(self.Tabs, index)
	end
	if self.SelectedTab == tab then
		self.SelectedTab = nil
		self:_SelectFallbackTab(tab)
	end
	for i = #self.AllElements, 1, -1 do
		if self.AllElements[i].Tab == tab then
			table.remove(self.AllElements, i)
		end
	end
	for flag, element in self._Registry do
		if element.Tab == tab then
			self._Registry[flag] = nil
		end
	end
	tab:Destroy()
end

function Window:Open(instant)
	if self.Destroyed or self.Opened or self._GatePending then
		return self
	end
	self.Opened = true
	self.Holder.Visible = true
	if self.Dock then
		self.Dock.Visible = false
	end
	self.DockVisible = false
	self.Library:FocusWindow(self)
	self:_ClampOffset()
	local reduced = instant == true or self.ReducedMotion
	if Capabilities.CanvasGroup then
		if reduced then
			self.Shell.GroupTransparency = 0
		else
			self.Shell.GroupTransparency = 1
			Anim.Tween(self.Shell, 0.3, {
				GroupTransparency = 0,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
	end
	if self.BlurObject then
		pcall(function()
			Anim.Tween(self.BlurObject, 0.3, {
				Transparency = 0,
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end)
	end
	if reduced then
		self.ShellScale.Scale = 1
	else
		self.ShellScale.Scale = 0.94
		Anim.Scale(self.ShellScale, 1, 0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end
	if self.ProfilePanel and self.ProfileEnabled then
		self.ProfilePanel.GroupTransparency = 0
		if reduced then
			self.ProfileScale.Scale = 1
		else
			self.ProfileScale.Scale = 0.95
			Anim.Scale(self.ProfileScale, 1, 0.44, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end
	return self
end

function Window:Close(instant)
	if self.Destroyed then
		return self
	end
	if not self.Opened and not self.Holder.Visible then
		return self
	end
	self.Opened = false
	self._DragStartCursor = nil
	self._ResizeStartCursor = nil
	self:_CloseDropdowns(nil)
	if self._SearchOpen then
		self:CloseSearch()
	end
	local reduced = instant == true or self.ReducedMotion
	local function Finish()
		if self.Opened or self.Destroyed then
			return
		end
		self.Holder.Visible = false
		if self.DockEnabled and self.Dock then
			self.Dock.Visible = true
			self.DockVisible = true
			self.DockScale.Scale = 0.85
			Anim.Scale(
				self.DockScale,
				Util.Clamp(self.Scale, 0.82, 1.05),
				0.32,
				Enum.EasingStyle.Back,
				Enum.EasingDirection.Out
			)
		end
	end
	if self.BlurObject then
		pcall(function()
			Anim.Tween(self.BlurObject, 0.24, {
				Transparency = 1,
			})
		end)
	end
	if self.ProfilePanel then
		self.ProfilePanel.GroupTransparency = 0
		if reduced then
			self.ProfileScale.Scale = 0.95
		else
			Anim.Scale(self.ProfileScale, 0.95, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end
	if reduced then
		if Capabilities.CanvasGroup then
			self.Shell.GroupTransparency = 1
		end
		Finish()
	else
		if Capabilities.CanvasGroup then
			Anim.Tween(self.Shell, 0.22, {
				GroupTransparency = 1,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
		Anim.Scale(self.ShellScale, 0.95, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.24, Finish)
	end
	return self
end

function Window:Toggle()
	if self.Opened then
		return self:Close()
	end
	return self:Open()
end

function Window:Minimize()
	return self:Close()
end

function Window:Center()
	local reserve = (self.ProfilePanel and self.ProfilePanel.Visible and not self.Maximized) and self.ProfileLeft or 0
	self.Offset = Vector2.new(reserve * self.Scale / 2, 0)
	self.Holder.Position = UDim2.new(0.5, self.Offset.X, 0.5, self.Offset.Y)
	return self
end

function Window:ToggleMaximize()
	if self.Maximized then
		self.Maximized = false
		if self.ProfilePanel and self.ProfileEnabled then
			self.ProfilePanel.Visible = true
			self.ProfilePanel.GroupTransparency = 0
			self.ProfileScale.Scale = 1
		end
		local restored = self._RestoreSize or self.Size
		local restoredOffset = self._RestoreOffset or Vector2.new(0, 0)
		self:_ApplyScreenSize(restored.X * self.Scale, restored.Y * self.Scale)
		self.Offset = restoredOffset
		self:_ClampOffset()
		return self
	end
	self._RestoreSize = Vector2.new(self.Size.X, self.Size.Y)
	self._RestoreOffset = Vector2.new(self.Offset.X, self.Offset.Y)
	local target = Vector2.new(math.max(Services.Viewport().X - 24, 320), math.max(Services.Viewport().Y - 24, 240))
	self.Maximized = true
	if self.ProfilePanel then
		self.ProfilePanel.Visible = false
	end
	self.Offset = Vector2.new(0, 0)
	self.Holder.Position = UDim2.new(0.5, 0, 0.5, 0)
	self:_ApplyScreenSize(target.X, target.Y)
	return self
end

function Window:Maximize()
	if not self.Maximized then
		return self:ToggleMaximize()
	end
	return self
end

function Window:Restore()
	if self.Maximized then
		return self:ToggleMaximize()
	end
	return self
end

function Window:SetTitle(title)
	self.Title = tostring(title or "FlintUI")
	if self.TitleLabel then
		self.TitleLabel.Text = self.Title
	end
	if self.DockTitle then
		self.DockTitle.Text = self.Title
	end
	return self
end

function Window:SetSubtitle(subtitle)
	self.Subtitle = tostring(subtitle or "")
	if self.SubtitleLabel then
		self.SubtitleLabel.Text = self.Subtitle
		self.SubtitleLabel.Visible = self.Subtitle ~= ""
	elseif not self.Compact and self.Subtitle ~= "" and self.TitleLabel and self.TitleLabel.Parent then
		local sub = Primitives.Create("TextLabel", {
			Name = "Subtitle",
			Parent = self.TitleLabel.Parent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = self.Subtitle,
			TextSize = 12,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			LayoutOrder = 3,
			ZIndex = 12,
		})
		Theme:Bind(sub, "TextColor3", "TextMuted")
		self.SubtitleLabel = sub
	end
	return self
end

function Window:SetIcon(icon)
	self.Icon = icon
	if self.TitleIcon then
		self.TitleIcon:Set(icon)
	end
	if self.DockIcon then
		self.DockIcon:Set(icon)
	end
	return self
end

function Window:SetTheme(name)
	Theme:SetTheme(name)
	return self
end

function Window:SetAccent(accent)
	Theme:SetAccent(accent)
	return self
end

function Window:Get(flag)
	local element = self._Registry[flag]
	return element and element.Value
end

function Window:Set(flag, value)
	local element = self._Registry[flag]
	if not element or not element.Set then
		return false
	end
	element:Set(value)
	return true
end

function Window:Save(name)
	local ok, err = Config.Save(self, name)
	return ok, err
end

function Window:Load(name)
	return Config.Load(self, name)
end

function Window:Reset()
	return Config.Reset(self)
end

function Window:ListConfigs()
	return Config.List(self)
end

function Window:DeleteConfig(name)
	return Config.Delete(self, name)
end

function Window:Notify(props)
	return self.Library:Notify(props, self)
end

function Window:Toast(props)
	return self.Library:Toast(props, self)
end

function Window:AttachTooltip(target, text)
	if self.Tooltip and target then
		return self.Tooltip:Attach(target, text)
	end
	return nil
end

function Window:Dialog(props)
	props = props or {}
	local width = props.Width or 390
	local overlay = Primitives.Create("Frame", {
		Name = "DialogOverlay",
		Parent = self.Stage,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 100,
	})
	Primitives.Corner(overlay, self.Radius)
	local backdrop = Primitives.Create("TextButton", {
		Name = "Backdrop",
		Parent = overlay,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 100,
	})
	Primitives.Corner(backdrop, self.Radius)
	local card = Primitives.Create("Frame", {
		Name = "DialogCard",
		Parent = overlay,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(width, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 102,
	})
	Primitives.Corner(card, 22)
	Primitives.GradientFill(card, "PanelTop", "PanelBottom", 125, "Panel")
	Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.AddBlurLayer(card, 22, "Medium", 102)
	Primitives.AddSheen(card, 22, 0.9, 103)
	Primitives.TopHighlight(card, 40, 0.5, 103)
	Primitives.Shadow(card, "Shadow", 48, 18, -12, -10, 0.2)
	local cardScale = Primitives.Create("UIScale", {
		Parent = card,
		Scale = 0.92,
	})
	local body = Primitives.Create("Frame", {
		Name = "Body",
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 104,
	})
	Primitives.Create("UIPadding", {
		Parent = body,
		PaddingTop = UDim.new(0, 22),
		PaddingBottom = UDim.new(0, 22),
		PaddingLeft = UDim.new(0, 22),
		PaddingRight = UDim.new(0, 22),
	})
	Primitives.Create("UIListLayout", {
		Parent = body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 12),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = body,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 105,
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 12),
	})
	local badge = Primitives.Create("Frame", {
		Name = "IconBadge",
		Parent = header,
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 106,
	})
	Primitives.Corner(badge, 12)
	Theme:Bind(badge, "BackgroundColor3", "AccentSoft")
	local badgeIcon = Icon.Create({
		Parent = badge,
		Icon = props.Icon or "lucide:sparkles",
		Size = 19,
		Color = props.IconColor or "Accent",
	})
	badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	badgeIcon.Instance.ZIndex = 107
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -50, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(props.Title or "Dialog"),
		TextSize = 17,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 2,
		ZIndex = 106,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = title,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	Theme:Bind(title, "TextColor3", "Text")
	local message = nil
	if props.Content and props.Content ~= "" then
		message = Primitives.Create("TextLabel", {
			Name = "Content",
			Parent = body,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(props.Content),
			TextSize = 13,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 105,
		})
		Theme:Bind(message, "TextColor3", "TextSecondary")
	end

	local dialog = {
		Window = self,
		Instance = overlay,
		Card = card,
		Opened = false,
		Title = props.Title or "Dialog",
		Content = props.Content,
		Actions = props.Actions or {},
		Dismissable = props.Dismissable ~= false,
	}
	local actions = dialog.Actions
	if #actions > 0 then
		local vertical = props.ActionsDirection == "Vertical" or props.ActionsDirection == "vertical"
		local actionsFrame = Primitives.Create("Frame", {
			Name = "Actions",
			Parent = body,
			Size = UDim2.new(1, 0, 0, 40),
			AutomaticSize = vertical and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 3,
			ZIndex = 105,
		})
		Primitives.Create("UIListLayout", {
			Parent = actionsFrame,
			FillDirection = vertical and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 8),
		})
		local count = #actions
		for index, action in actions do
			local style = action.Style or action.Variant
			if not style then
				if action.Danger then
					style = "Danger"
				elseif index == count then
					style = "Primary"
				else
					style = "Secondary"
				end
			end
			local size
			if vertical then
				size = UDim2.new(1, 0, 0, 40)
			else
				size = UDim2.new(1 / count, -(8 * (count - 1)) / count, 0, 40)
			end
			Primitives.Button({
				Parent = actionsFrame,
				Title = action.Title or "OK",
				Icon = action.Icon,
				Style = style,
				Size = size,
				Height = 40,
				LayoutOrder = index,
				OnClick = function(buttonHandle)
					if typeof(action.OnClick) == "function" then
						Util.SafeCall("Dialog.Action", action.OnClick, dialog, buttonHandle)
					end
					if action.Close ~= false and action.KeepOpen ~= true then
						dialog:Close()
					end
				end,
			})
		end
	end

	function dialog:Open()
		if self.Opened or self.Window.Destroyed then
			return self
		end
		self.Opened = true
		self.Window._DialogZ += 5
		local baseZ = self.Window._DialogZ
		overlay.ZIndex = baseZ
		backdrop.ZIndex = baseZ
		card.ZIndex = baseZ + 2
		overlay.Visible = true
		self.Window._Dialogs[self] = true
		local stack = self.Window._DialogStack
		local existing = table.find(stack, self)
		if existing then
			table.remove(stack, existing)
		end
		stack[#stack + 1] = self
		Anim.Tween(backdrop, 0.22, {
			BackgroundTransparency = 0.45,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		cardScale.Scale = 0.92
		Anim.Scale(cardScale, 1, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Haptic.Notify()
		return self
	end
	function dialog:Close(destroy)
		if not self.Opened then
			if destroy then
				self:Destroy()
			end
			return self
		end
		self.Opened = false
		self.Window._Dialogs[self] = nil
		local stack = self.Window._DialogStack
		local index = table.find(stack, self)
		if index then
			table.remove(stack, index)
		end
		Anim.Tween(backdrop, 0.2, {
			BackgroundTransparency = 1,
		})
		Anim.Scale(cardScale, 0.94, 0.2)
		task.delay(0.2, function()
			if not self.Opened and overlay.Parent then
				overlay.Visible = false
				if destroy then
					overlay:Destroy()
				end
			end
		end)
		return self
	end
	function dialog:Destroy()
		if self.Window._Dialogs[self] then
			self.Window._Dialogs[self] = nil
		end
		local stack = self.Window._DialogStack
		local index = table.find(stack, self)
		if index then
			table.remove(stack, index)
		end
		if overlay.Parent then
			overlay:Destroy()
		end
	end
	backdrop.Activated:Connect(function()
		if dialog.Dismissable then
			dialog:Close()
		end
	end)
	if props.Open ~= false then
		dialog:Open()
	end
	return dialog
end

function Window:Popup(props)
	return self:Dialog(props)
end

function Window:Confirm(props)
	props = props or {}
	local dialog
	local actions = {
		{
			Title = props.CancelTitle or "Cancel",
			Style = "Secondary",
			OnClick = function()
				if typeof(props.OnCancel) == "function" then
					Util.SafeCall("Confirm.OnCancel", props.OnCancel)
				end
			end,
		},
		{
			Title = props.ConfirmTitle or "Confirm",
			Style = props.Danger and "Danger" or "Primary",
			OnClick = function()
				if typeof(props.OnConfirm) == "function" then
					Util.SafeCall("Confirm.OnConfirm", props.OnConfirm)
				end
			end,
		},
	}
	dialog = self:Dialog({
		Title = props.Title or "Are you sure?",
		Content = props.Content,
		Icon = props.Icon or "lucide:triangle-alert",
		IconColor = props.IconColor or (props.Danger and "Danger" or "Accent"),
		Actions = actions,
		Dismissable = props.Dismissable ~= false,
		Width = props.Width,
	})
	return dialog
end

function Window:Alert(props)
	props = props or {}
	return self:Dialog({
		Title = props.Title or "Notice",
		Content = props.Content,
		Icon = props.Icon or "lucide:info",
		IconColor = props.IconColor or "Accent",
		Width = props.Width,
		Actions = {
			{
				Title = props.ButtonTitle or "OK",
				Style = "Primary",
			},
		},
	})
end

function Window:_EnsureSearch()
	if self.SearchOverlay then
		return
	end
	local overlay = Primitives.Create("Frame", {
		Name = "SearchOverlay",
		Parent = self.Stage,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 120,
	})
	Primitives.Corner(overlay, self.Radius)
	local backdrop = Primitives.Create("TextButton", {
		Name = "Backdrop",
		Parent = overlay,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 120,
	})
	Primitives.Corner(backdrop, self.Radius)
	backdrop.Activated:Connect(function()
		self:CloseSearch()
	end)
	local card = Primitives.Create("Frame", {
		Name = "SearchCard",
		Parent = overlay,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -48, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 122,
	})
	Primitives.Corner(card, 22)
	Primitives.GradientFill(card, "PanelTop", "PanelBottom", 125, "Panel")
	Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.TopHighlight(card, 40, 0.5, 123)
	Primitives.Shadow(card, "Shadow", 46, 18, -10, -10, 0.2)
	local cardScale = Primitives.Create("UIScale", {
		Parent = card,
		Scale = 0.96,
	})
	Primitives.Create("UIPadding", {
		Parent = card,
		PaddingTop = UDim.new(0, 16),
		PaddingBottom = UDim.new(0, 16),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 124,
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local field = Primitives.Create("Frame", {
		Name = "SearchField",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 125,
	})
	Primitives.Corner(field, 12)
	Theme:Bind(field, "BackgroundColor3", "Field")
	Primitives.Stroke(field, "FieldFocus", 1.4, 0.1)
	local searchIcon = Icon.Create({
		Parent = field,
		Icon = "lucide:search",
		Size = 17,
		Color = "TextMuted",
	})
	searchIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Instance.Position = UDim2.new(0, 14, 0.5, 0)
	searchIcon.Instance.ZIndex = 126
	local searchBox = Primitives.Create("TextBox", {
		Name = "SearchBox",
		Parent = field,
		Size = UDim2.new(1, -48, 1, 0),
		Position = UDim2.new(0, 40, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = "Search tabs, controls, and settings...",
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 14,
		FontFace = Fonts.Get("Medium"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		ZIndex = 126,
	})
	Theme:Bind(searchBox, "TextColor3", "Text")
	Theme:Bind(searchBox, "PlaceholderColor3", "Placeholder")
	local results = Primitives.Create("ScrollingFrame", {
		Name = "Results",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.new(1, 1, 1),
		ScrollBarImageTransparency = 0.55,
		ClipsDescendants = true,
		LayoutOrder = 2,
		ZIndex = 125,
	})
	Primitives.Create("UIListLayout", {
		Parent = results,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 4),
	})
	self.SearchOverlay = overlay
	self.SearchBackdrop = backdrop
	self.SearchCard = card
	self.SearchCardScale = cardScale
	self.SearchBox = searchBox
	self.SearchResults = results

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self:_RebuildSearch(searchBox.Text)
	end)
	searchBox.FocusLost:Connect(function(enterPressed)
		if enterPressed and self._SearchOpen and self._TopSearchAction then
			self._TopSearchAction()
		end
	end)
end

function Window:_RebuildSearch(query)
	local results = self.SearchResults
	if not results then
		return
	end
	self._TopSearchAction = nil
	for _, child in results:GetChildren() do
		if child:IsA("GuiObject") then
			Theme:Cleanup(child)
			child:Destroy()
		end
	end
	query = string.lower(Util.Trim(query or ""))
	local entries = {}
	for _, tab in self.Tabs do
		if tab.Item and tab.Item.Visible then
			entries[#entries + 1] = {
				Tab = tab,
				Kind = "Tab",
				Title = tab.Title,
				Content = tab.Description or "",
				Icon = tab.Icon,
			}
		end
	end
	for _, entry in self.AllElements do
		if entry.Element and not entry.Element._Destroyed then
			entries[#entries + 1] = {
				Tab = entry.Tab,
				Element = entry.Element,
				Kind = entry.Kind,
				Title = entry.Title,
				Content = entry.Content,
				Icon = entry.Element.Icon,
			}
		end
	end
	local filtered = {}
	for _, entry in entries do
		local haystack = string.lower(
			tostring(entry.Title or "")
				.. " "
				.. tostring(entry.Content or "")
				.. " "
				.. tostring(entry.Kind or "")
				.. " "
				.. tostring(entry.Tab.Title or "")
		)
		if query == "" or string.find(haystack, query, 1, true) then
			filtered[#filtered + 1] = entry
			if #filtered >= 40 then
				break
			end
		end
	end
	local rowHeight = 44
	if #filtered == 0 then
		local empty = Primitives.Create("TextLabel", {
			Name = "Empty",
			Parent = results,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 56),
			Text = "No matching controls",
			TextSize = 13,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		})
		Theme:Bind(empty, "TextColor3", "TextMuted")
		results.Size = UDim2.new(1, 0, 0, 56)
		return
	end
	for index, entry in filtered do
		local row = Primitives.Create("TextButton", {
			Name = "Result_" .. tostring(index),
			Parent = results,
			Size = UDim2.new(1, 0, 0, rowHeight),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = index,
			ZIndex = 126,
		})
		Primitives.Corner(row, 11)
		local badge = Primitives.Create("Frame", {
			Name = "Badge",
			Parent = row,
			Size = UDim2.fromOffset(28, 28),
			Position = UDim2.new(0, 8, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 127,
		})
		Primitives.Corner(badge, 9)
		Theme:Bind(badge, "BackgroundColor3", "AccentSoft")
		local badgeIcon = Icon.Create({
			Parent = badge,
			Icon = entry.Icon or kindIcons[entry.Kind] or "lucide:circle",
			Size = 15,
			Color = "Accent",
		})
		badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
		badgeIcon.Instance.ZIndex = 128
		local titleLabel = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = row,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -200, 1, 0),
			Position = UDim2.new(0, 46, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Text = tostring(entry.Title or "Untitled"),
			TextSize = 13,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 127,
		})
		Theme:Bind(titleLabel, "TextColor3", "Text")
		local meta = Primitives.Create("TextLabel", {
			Name = "Meta",
			Parent = row,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 140, 1, 0),
			Position = UDim2.new(1, -12, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Text = entry.Tab.Title .. "  ·  " .. entry.Kind,
			TextSize = 11,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 127,
		})
		Theme:Bind(meta, "TextColor3", "TextMuted")
		row.MouseEnter:Connect(function()
			local fill = Theme:Get("CardHover")
			Anim.Tween(row, 0.12, {
				BackgroundColor3 = fill.Color,
				BackgroundTransparency = math.clamp(fill.Transparency + 0.02, 0, 1),
			})
		end)
		row.MouseLeave:Connect(function()
			Anim.Tween(row, 0.12, {
				BackgroundTransparency = 1,
			})
		end)
		local function ActivateEntry()
			if entry.Tab.Locked then
				self:Notify({
					Title = "Tab locked",
					Content = entry.Tab.LockReason or "This tab is not available.",
					Icon = "lucide:lock",
					Variant = "Warning",
					Duration = 3,
				})
				return
			end
			self:CloseSearch()
			self:SelectTab(entry.Tab)
			if entry.Element then
				task.defer(function()
					if entry.Tab and entry.Tab.ScrollToElement then
						entry.Tab:ScrollToElement(entry.Element)
					end
				end)
			end
		end
		if index == 1 then
			self._TopSearchAction = ActivateEntry
		end
		row.Activated:Connect(ActivateEntry)
	end
	results.Size = UDim2.new(1, 0, 0, math.min(#filtered * (rowHeight + 4), 320))
end

function Window:OpenSearch()
	if self.Destroyed then
		return self
	end
	self:_EnsureSearch()
	self._SearchOpen = true
	self.SearchOverlay.Visible = true
	self.SearchBox.Text = ""
	self:_RebuildSearch("")
	self.SearchCardScale.Scale = 0.96
	Anim.Scale(self.SearchCardScale, 1, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	task.defer(function()
		if self.SearchBox and self.SearchBox.Parent then
			self.SearchBox:CaptureFocus()
		end
	end)
	return self
end

function Window:CloseSearch()
	if not self._SearchOpen then
		return self
	end
	self._SearchOpen = false
	if self.SearchBox then
		pcall(function()
			self.SearchBox:ReleaseFocus()
		end)
	end
	if self.SearchOverlay then
		self.SearchOverlay.Visible = false
	end
	return self
end

function Window:Search()
	return self:OpenSearch()
end

function Window:Destroy()
	if self.Destroyed then
		return self
	end
	self.Destroyed = true
	self.Opened = false
	if self.Config and self.Config.AutoSave and self._Dirty then
		pcall(Config.Save, self)
	end
	for _, tween in self._BlobTweens do
		pcall(function()
			tween:Cancel()
		end)
	end
	table.clear(self._BlobTweens)
	local tabs = table.clone(self.Tabs)
	for _, tab in tabs do
		tab:Destroy()
	end
	table.clear(self.Tabs)
	table.clear(self.AllElements)
	table.clear(self._Registry)
	table.clear(self._Dropdowns)
	table.clear(self._DialogStack)
	table.clear(self._Dialogs)
	if self._OwnedKeySystem and not self._OwnedKeySystem.Unlocked and not self._OwnedKeySystem.Destroyed then
		local shared = false
		for _, other in self.Library.Windows do
			if other ~= self and other._OwnedKeySystem == self._OwnedKeySystem and not other.Destroyed then
				shared = true
				break
			end
		end
		if not shared then
			pcall(self._OwnedKeySystem.Destroy, self._OwnedKeySystem)
			if self.Library._GateKeySystem == self._OwnedKeySystem then
				self.Library._GateKeySystem = nil
			end
		end
	end
	for _, connection in self._Connections do
		pcall(connection.Disconnect, connection)
	end
	table.clear(self._Connections)
	if self.Tooltip then
		pcall(self.Tooltip.Destroy, self.Tooltip)
		self.Tooltip = nil
	end
	if self.ScreenGui then
		Theme:Cleanup(self.ScreenGui)
		self.ScreenGui:Destroy()
		self.ScreenGui = nil
	end
	self.Library:_RemoveWindow(self)
end

function Window:Unload()
	return self:Destroy()
end

return Window
