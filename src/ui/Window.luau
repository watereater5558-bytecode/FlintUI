local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Config = require("../core/Config")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Pointer = require("../core/Pointer")
local Services = require("../core/Services")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Primitives = require("./Primitives")
local Tab = require("./Tab")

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

function Window.new(library, props)
	props = props or {}
	local self = setmetatable({}, Window)
	self.Library = library
	self.Index = Util.GenerateGUID()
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
	self._NextSidebarOrder = 0
	self._SaveToken = 0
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

	local viewport = Services.Viewport()
	local compactProp = Pick(props, "Compact", "SidebarOnlyIcon", false)
	local responsive = props.Responsive ~= false
	self.Compact = compactProp == true or (responsive and viewport.X < 760)
	self.SidebarWidth = self.Compact and 76 or (props.SidebarWidth or 210)
	self.Radius = props.Radius or 26
	self.MinSize = props.MinSize or Vector2.new(self.Compact and 520 or 600, 420)
	self.MaxSize = props.MaxSize or Vector2.new(1600, 1100)
	local defaultSize = self.Compact and Vector2.new(640, 520) or Vector2.new(820, 560)
	self.Size = props.Size or defaultSize
	self.MinSize = Vector2.new(math.min(self.MinSize.X, self.Size.X), math.min(self.MinSize.Y, self.Size.Y))
	self.Offset = Vector2.new(0, 0)

	self.Index = Util.GenerateGUID()
	local scaleOverride = props.Scale
	function self:_ComputeScale()
		if Util.IsFinite(scaleOverride) then
			return Util.Clamp(scaleOverride, 0.35, 1.3)
		end
		local vp = Services.Viewport()
		local fitX = (vp.X - 20) / self.Size.X
		local fitY = (vp.Y - 20) / self.Size.Y
		return Util.Clamp(math.min(fitX, fitY, 1.12), 0.4, 1.12)
	end
	self.Scale = self:_ComputeScale()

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
	Services.Protect(screenGui)
	screenGui.Parent = props.Parent or Services.Container
	self.ScreenGui = screenGui
	Haptic.SetContainer(screenGui)

	local holder = Primitives.Create("Frame", {
		Name = "Holder",
		Parent = screenGui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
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
	Theme:Bind(base, "BackgroundColor3", "Backdrop")
	Primitives.Gradient(base, "BackdropTop", "BackdropBottom", 120)
	Primitives.Shadow(base, "Shadow", 58, 22, -20, -16, 0.12)
	self.Base = base

	local blobSpecs = {
		{
			token = "AmbientA",
			size = 340,
			from = UDim2.new(-0.10, 0, -0.28, 0),
			to = UDim2.new(0.08, 0, -0.10, 0),
			time = 10,
		},
		{
			token = "AmbientB",
			size = 420,
			from = UDim2.new(0.62, 0, -0.36, 0),
			to = UDim2.new(0.50, 0, -0.18, 0),
			time = 13,
		},
		{
			token = "AmbientC",
			size = 260,
			from = UDim2.new(0.34, 0, 0.58, 0),
			to = UDim2.new(0.46, 0, 0.40, 0),
			time = 11,
		},
	}
	self._BlobTweens = {}
	if not self.ReducedMotion then
		for index, spec in blobSpecs do
			local blob = Primitives.Create("Frame", {
				Name = "Ambient" .. tostring(index),
				Parent = base,
				Position = spec.from,
				Size = UDim2.fromOffset(spec.size, spec.size),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.5,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			})
			Primitives.Corner(blob, 999)
			Theme:Bind(blob, "BackgroundColor3", spec.token)
			local ok, tween = pcall(function()
				local info = TweenInfo.new(spec.time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
				local created = Services.TweenService:Create(blob, info, {
					Position = spec.to,
				})
				created:Play()
				return created
			end)
			if ok then
				self._BlobTweens[#self._BlobTweens + 1] = tween
			end
		end
	end
	Primitives.AddSheen(base, self.Radius, 0.92, 2)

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
		Enabled = false,
		Anonymous = false,
		OnClick = nil,
	}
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
	local userHeight = 64
	local tabScroll = nil
	local userCard = nil
	if userEnabled then
		local player = Services.LocalPlayer
		userCard = Primitives.Create("Frame", {
			Name = "Profile",
			Parent = sidebar,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 10, 1, -8),
			Size = UDim2.new(1, -20, 0, 56),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 12,
		})
		Primitives.Corner(userCard, 14)
		Theme:Bind(userCard, "BackgroundColor3", "SidebarPill")
		Primitives.Stroke(userCard, "SidebarPillBorder", 1, 0)
		local avatar = Primitives.Create("Frame", {
			Name = "Avatar",
			Parent = userCard,
			Size = UDim2.fromOffset(34, 34),
			Position = UDim2.new(0, 10, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 13,
		})
		Primitives.Corner(avatar, 999)
		Theme:Bind(avatar, "BackgroundColor3", "AccentSoft")
		local avatarImage = Primitives.Create("ImageLabel", {
			Name = "Image",
			Parent = avatar,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Crop,
			Visible = false,
			ZIndex = 14,
		})
		Primitives.Corner(avatarImage, 999)
		local avatarFallback = Icon.Create({
			Parent = avatar,
			Icon = "lucide:user",
			Size = 16,
			Color = "Accent",
		})
		avatarFallback.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		avatarFallback.Instance.Position = UDim2.fromScale(0.5, 0.5)
		avatarFallback.Instance.ZIndex = 14
		local nameLabel = Primitives.Create("TextLabel", {
			Name = "DisplayName",
			Parent = userCard,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -64, 0, 18),
			Position = UDim2.new(0, 52, 0, 11),
			Text = anonymous and "Anonymous" or player.DisplayName,
			TextSize = 13,
			FontFace = Fonts.Get("SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 13,
		})
		Theme:Bind(nameLabel, "TextColor3", "Text")
		local handleLabel = Primitives.Create("TextLabel", {
			Name = "Username",
			Parent = userCard,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -64, 0, 16),
			Position = UDim2.new(0, 52, 0, 29),
			Text = anonymous and "@anonymous" or ("@" .. player.Name),
			TextSize = 11,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 13,
		})
		Theme:Bind(handleLabel, "TextColor3", "TextMuted")
		local userHit = Primitives.Create("TextButton", {
			Name = "Hitbox",
			Parent = userCard,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			Active = typeof(userOnClick) == "function",
			ZIndex = 16,
		})
		userHit.Activated:Connect(function()
			if typeof(userOnClick) == "function" then
				Haptic.Click()
				Util.SafeCall("User.OnClick", userOnClick)
			end
		end)
		self.UserCard = userCard
		self.UserAvatar = avatar
		self.UserAvatarImage = avatarImage
		self.UserAvatarFallback = avatarFallback
		self.UserNameLabel = nameLabel
		self.UserHandleLabel = handleLabel
		self.User.Enabled = true
		self.User.Anonymous = anonymous
		self.User.OnClick = userOnClick

		local function LoadAvatar()
			if self.Destroyed or not avatarImage.Parent then
				return
			end
			if self.User.Anonymous then
				avatarImage.Visible = false
				avatarFallback.Instance.Visible = true
				return
			end
			local ok, content = pcall(function()
				return Services.Players:GetUserThumbnailAsync(
					player.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size150x150
				)
			end)
			if ok and typeof(content) == "string" and content ~= "" and not self.User.Anonymous then
				avatarImage.Image = content
				avatarImage.Visible = true
				avatarFallback.Instance.Visible = false
			else
				avatarImage.Visible = false
				avatarFallback.Instance.Visible = true
			end
		end
		task.spawn(LoadAvatar)
		self._LoadUserAvatar = LoadAvatar

		function self.User:SetEnabled(enabled)
			enabled = enabled == true
			self.Enabled = enabled
			userCard.Visible = enabled
			if tabScroll then
				tabScroll.Size = UDim2.new(1, 0, 1, enabled and -(userHeight + 4) or 0)
			end
			return self
		end
		function self.User:SetAnonymous(value)
			value = value == true
			self.Anonymous = value
			nameLabel.Text = value and "Anonymous" or player.DisplayName
			handleLabel.Text = value and "@anonymous" or ("@" .. player.Name)
			LoadAvatar()
			return self
		end
	end

	tabScroll = Primitives.Create("ScrollingFrame", {
		Name = "Tabs",
		Parent = sidebar,
		Position = UDim2.new(0, 0, 0, 6),
		Size = UDim2.new(1, 0, 1, userEnabled and -(userHeight + 4) or 0),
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

	local panel = Primitives.Create("Frame", {
		Name = "Panel",
		Parent = content,
		Position = UDim2.new(0, self.SidebarWidth, 0, 54),
		Size = UDim2.new(1, -self.SidebarWidth - 12, 1, -54 - 12),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 10,
	})
	Primitives.Corner(panel, 20)
	Theme:Bind(panel, "BackgroundColor3", "Panel")
	Primitives.Gradient(panel, "PanelTop", "PanelBottom", 120)
	Primitives.Stroke(panel, "CardBorder", 1, 0)
	Primitives.AddSheen(panel, 20, 0.94, 11)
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
	grip.Instance.ImageTransparency = 0.45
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

	if Pick(props, "Opened", "AutoOpen", true) ~= false then
		task.defer(function()
			if not self.Destroyed and not self.Opened then
				self:Open()
			end
		end)
	end
	table.insert(library.Windows, self)
	library:FocusWindow(self)
	return self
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
	local maxW = math.max(minW, math.min(self.MaxSize.X * self.Scale, vp.X - 24))
	local maxH = math.max(minH, math.min(self.MaxSize.Y * self.Scale, vp.Y - 24))
	return Vector2.new(maxW, maxH)
end

function Window:_ClampOffset()
	local vp = Services.Viewport()
	local halfW = self.Holder.Size.X.Offset / 2
	local halfH = self.Holder.Size.Y.Offset / 2
	local centerX = vp.X / 2
	local centerY = vp.Y / 2
	local minX = 80 - centerX - halfW
	local maxX = vp.X - 80 - centerX + halfW
	local minY = 4 - centerY + halfH
	local maxY = vp.Y - 60 - centerY + halfH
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
				self:_ApplyScreenSize(target.X, target.Y)
			end
			self:_ClampOffset()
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
	if self.Destroyed or self.Opened then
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
	self.Offset = Vector2.new(0, 0)
	self.Holder.Position = UDim2.new(0.5, 0, 0.5, 0)
	return self
end

function Window:ToggleMaximize()
	if self.Maximized then
		self.Maximized = false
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
	self.Offset = Vector2.new(0, 0)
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
	Theme:Bind(card, "BackgroundColor3", "Panel")
	Primitives.Gradient(card, "PanelTop", "PanelBottom", 120)
	Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.AddBlurLayer(card, 22, "Medium", 102)
	Primitives.AddSheen(card, 22, 0.9, 103)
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
	Theme:Bind(card, "BackgroundColor3", "Panel")
	Primitives.Gradient(card, "PanelTop", "PanelBottom", 120)
	Primitives.Stroke(card, "CardBorder", 1, 0)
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
end

function Window:_RebuildSearch(query)
	local results = self.SearchResults
	if not results then
		return
	end
	for _, child in results:GetChildren() do
		if child:IsA("GuiObject") then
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
		entries[#entries + 1] = {
			Tab = entry.Tab,
			Element = entry.Element,
			Kind = entry.Kind,
			Title = entry.Title,
			Content = entry.Content,
			Icon = entry.Element.Icon,
		}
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
		row.Activated:Connect(function()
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
		end)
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
	if self.Config and self.Config.AutoSave then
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
	for _, connection in self._Connections do
		pcall(connection.Disconnect, connection)
	end
	table.clear(self._Connections)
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
