local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Filesystem = require("../core/Filesystem")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("./Primitives")
local Services = require("../core/Services")
local Signal = require("../core/Signal")
local Theme = require("../core/Theme")
local Util = require("../core/Util")

local KeySystem = {}
KeySystem.__index = KeySystem

function KeySystem.new(library, props)
	props = props or {}
	local self = setmetatable({}, KeySystem)
	self.Library = library
	self.Title = props.Title or "FlintUI"
	self.Author = props.Author
	self.Body = props.Body or "Enter your license key to continue."
	self.Icon = props.Icon or "lucide:shield-check"
	self.IconColor = props.IconColor or "Accent"
	self.Placeholder = props.Placeholder or "Enter your key"
	self.ButtonTitle = props.ButtonTitle or "Unlock"
	self.Footer = props.Footer or "FlintUI Key System"
	self.GetKey = props.GetKey
	self.OnKey = props.OnKey
	self.Validate = props.Validate
	self.OnSuccess = props.OnSuccess or props.OnUnlock
	self.OnFail = props.OnFail
	self.OnClose = props.OnClose
	self.RememberValue = props.RememberKey == true or props.Remember == true
	self.KeyPath = props.KeyPath or "FlintUI/key.txt"
	self.MaxAttempts = math.max(1, math.floor(props.MaxAttempts or 5))
	self.Cooldown = tonumber(props.Cooldown) or 15
	self.KeepOpenOnSuccess = props.KeepOpenOnSuccess == true
	self.Unlocked = false
	self.Closed = false
	self.Destroyed = false
	self.Checking = false
	self.Attempts = 0
	self.LockUntil = 0
	self.UnlockedSignal = Signal.new("KeySystemUnlocked")
	self.Keys = {}
	local rawKeys = props.Keys or props.Key
	if typeof(rawKeys) == "string" then
		self.Keys = { rawKeys }
	elseif typeof(rawKeys) == "table" then
		for _, key in rawKeys do
			self.Keys[#self.Keys + 1] = tostring(key)
		end
	end
	if props.Theme then
		Theme:SetTheme(props.Theme)
	end
	if props.Accent then
		Theme:SetAccent(props.Accent)
	end
	if props.Haptics ~= nil then
		Haptic.SetEnabled(props.Haptics == true)
	end

	local viewport = Services.Viewport()
	local cardWidth = math.min(props.Width or 430, math.max(viewport.X - 32, 300))

	local screenGui = Primitives.Create("ScreenGui", {
		Name = "FlintUI_KeySystem",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = props.DisplayOrder or 9000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = true,
	})
	if library and library.TagScreenGui then
		library:TagScreenGui(screenGui)
	end
	Services.Protect(screenGui)
	screenGui.Parent = props.Parent or Services.Container
	self.ScreenGui = screenGui
	Haptic.SetContainer(screenGui)

	local backdrop = Primitives.Create("Frame", {
		Name = "Backdrop",
		Parent = screenGui,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 1,
	})
	self.Backdrop = backdrop
	local dimTarget = props.DimTransparency or 0.5

	local blurLayer = nil
	local blurObject = nil
	if Capabilities.UIBlur and props.Blur ~= false then
		blurLayer = Primitives.Create("Frame", {
			Name = "BlurLayer",
			Parent = backdrop,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 2,
		})
		local ok, blur = pcall(Instance.new, "UIBlur")
		if ok and blur then
			local configured = pcall(function()
				blur.Strength = "Heavy"
				blur.Color = Color3.new(1, 1, 1)
				blur.Transparency = 1
				blur.Parent = blurLayer
			end)
			if configured then
				blurObject = blur
			end
		end
	end
	self.BlurObject = blurObject

	local function AddBackdropGlow(name, token, rotation, keypoints)
		local glow = Primitives.Create("Frame", {
			Name = name,
			Parent = backdrop,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 1,
		})
		local gradient = Primitives.Create("UIGradient", {
			Parent = glow,
		})
		Theme:BindGlow(gradient, token, rotation, keypoints)
		return glow
	end
	self._BlobTweens = {}
	AddBackdropGlow("GlowAccent", "Accent", 30, {
		{ 0, 0.78 },
		{ 0.48, 0.94 },
		{ 1, 1 },
	})
	AddBackdropGlow("GlowAccent2", "Accent2", 210, {
		{ 0, 0.86 },
		{ 0.42, 0.96 },
		{ 1, 1 },
	})

	local card = Primitives.Create("Frame", {
		Name = "Card",
		Parent = backdrop,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(cardWidth, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Active = true,
		ZIndex = 5,
	})
	Primitives.Corner(card, 26)
	Theme:Bind(card, "BackgroundColor3", "Panel")
	Primitives.Gradient(card, "PanelTop", "PanelBottom", 120)
	Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.AddBlurLayer(card, 26, "Heavy", 5)
	Primitives.AddSheen(card, 26, 0.9, 6)
	Primitives.TopHighlight(card, 48, 0.55, 7)
	Primitives.Shadow(card, "Shadow", 58, 22, -16, -14, 0.12)
	local cardScale = Primitives.Create("UIScale", {
		Parent = card,
		Scale = 0.92,
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 8,
	})
	Primitives.Create("UIPadding", {
		Parent = content,
		PaddingTop = UDim.new(0, 26),
		PaddingBottom = UDim.new(0, 22),
		PaddingLeft = UDim.new(0, 26),
		PaddingRight = UDim.new(0, 26),
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 14),
	})
	self.Card = card
	self.CardScale = cardScale
	self.Content = content

	local topbar = Primitives.Create("Frame", {
		Name = "Topbar",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 9,
	})
	Primitives.Create("UIListLayout", {
		Parent = topbar,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 12),
	})
	local badge = Primitives.Create("Frame", {
		Name = "IconBadge",
		Parent = topbar,
		Size = UDim2.fromOffset(52, 52),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 10,
	})
	Primitives.Corner(badge, 16)
	Theme:Bind(badge, "BackgroundColor3", "AccentSoft")
	Primitives.Stroke(badge, "AccentBorder", 1, 0.4)
	local badgeIcon = Icon.Create({
		Parent = badge,
		Icon = self.Icon,
		Size = 26,
		Color = self.IconColor,
	})
	badgeIcon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	badgeIcon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	badgeIcon.Instance.ZIndex = 11
	local titleBlock = Primitives.Create("Frame", {
		Name = "TitleBlock",
		Parent = topbar,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -130, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 10,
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
	local titleLabel = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = titleBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(self.Title),
		TextSize = 22,
		FontFace = Fonts.Get("Bold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 10,
	})
	Theme:Bind(titleLabel, "TextColor3", "Text")
	if self.Author and self.Author ~= "" then
		local authorLabel = Primitives.Create("TextLabel", {
			Name = "Author",
			Parent = titleBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(self.Author),
			TextSize = 12,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 10,
		})
		Theme:Bind(authorLabel, "TextColor3", "TextMuted")
	end
	if props.CanClose ~= false then
		local closeButton = Primitives.IconButton({
			Parent = topbar,
			Icon = "lucide:x",
			Size = 28,
			IconSize = 14,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverStroke = "CardBorderHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			ZIndex = 10,
			Name = "Close",
			OnClick = function()
				self:Close()
			end,
		})
		self.CloseButton = closeButton
	end

	local thumbnail = props.Thumbnail
	local thumbnailImage = nil
	if typeof(thumbnail) == "string" then
		thumbnailImage = thumbnail
	elseif typeof(thumbnail) == "table" and thumbnail.Enabled ~= false and thumbnail.Image then
		thumbnailImage = thumbnail.Image
	end
	if thumbnailImage then
		local thumbFrame = Primitives.Create("Frame", {
			Name = "Thumbnail",
			Parent = content,
			Size = UDim2.new(1, 0, 0, (typeof(thumbnail) == "table" and thumbnail.Height) or 140),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			LayoutOrder = 2,
			ZIndex = 9,
		})
		Primitives.Corner(thumbFrame, 16)
		local image = Primitives.Create("ImageLabel", {
			Name = "Image",
			Parent = thumbFrame,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = thumbnailImage,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 10,
		})
		Primitives.Corner(image, 16)
		Primitives.Stroke(thumbFrame, "CardBorder", 1, 0)
	end

	if self.Body and self.Body ~= "" then
		local bodyLabel = Primitives.Create("TextLabel", {
			Name = "Body",
			Parent = content,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(self.Body),
			TextSize = 13,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 3,
			ZIndex = 9,
		})
		Theme:Bind(bodyLabel, "TextColor3", "TextSecondary")
	end

	local field = Primitives.Create("Frame", {
		Name = "KeyField",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 4,
		ZIndex = 9,
	})
	Primitives.Corner(field, 14)
	Theme:Bind(field, "BackgroundColor3", "Field")
	local fieldStroke = Primitives.Stroke(field, "FieldBorder", 1, 0)
	local fieldIcon = Icon.Create({
		Parent = field,
		Icon = "lucide:key-round",
		Size = 18,
		Color = "TextMuted",
	})
	fieldIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
	fieldIcon.Instance.Position = UDim2.new(0, 14, 0.5, 0)
	fieldIcon.Instance.ZIndex = 10
	local keyBox = Primitives.Create("TextBox", {
		Name = "KeyBox",
		Parent = field,
		Size = UDim2.new(1, -56, 1, 0),
		Position = UDim2.new(0, 42, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = self.Placeholder,
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 15,
		FontFace = Fonts.Get("Medium"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		ZIndex = 10,
	})
	Theme:Bind(keyBox, "TextColor3", "Text")
	Theme:Bind(keyBox, "PlaceholderColor3", "Placeholder")
	self.Field = field
	self.FieldStroke = fieldStroke
	self.KeyBox = keyBox

	local status = Primitives.Create("TextLabel", {
		Name = "Status",
		Parent = content,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		TextSize = 12,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Visible = false,
		LayoutOrder = 5,
		ZIndex = 9,
	})
	self.Status = status

	local getKeyValue = self.GetKey
	local optionsRow = Primitives.Create("Frame", {
		Name = "Options",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 6,
		ZIndex = 9,
	})
	Primitives.Create("UIListLayout", {
		Parent = optionsRow,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 8),
	})
	local rememberHit = Primitives.Create("TextButton", {
		Name = "Remember",
		Parent = optionsRow,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 1, 0)
			or UDim2.new(1, getKeyValue ~= nil and -118 or 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 1,
		ZIndex = 10,
	})
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = rememberHit,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	local rememberBox = Primitives.Create("Frame", {
		Name = "Box",
		Parent = rememberHit,
		Size = UDim2.fromOffset(22, 22),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 11,
	})
	Primitives.Corner(rememberBox, 7)
	Primitives.Stroke(rememberBox, "SwitchBorder", 1, 0)
	local rememberCheck = Icon.Create({
		Parent = rememberBox,
		Icon = "lucide:check",
		Size = 13,
		Color = "TextOnAccent",
	})
	rememberCheck.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	rememberCheck.Instance.Position = UDim2.fromScale(0.5, 0.5)
	rememberCheck.Instance.ZIndex = 12
	local rememberLabel = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = rememberHit,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -30, 1, 0),
		Position = UDim2.new(0, 30, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = "Remember this key on this device",
		TextSize = 12,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 11,
	})
	Theme:Bind(rememberLabel, "TextColor3", "TextSecondary")
	self.RememberBox = rememberBox
	self.RememberCheck = rememberCheck
	self.RememberHit = rememberHit

	local getKeyButton = nil
	if getKeyValue ~= nil then
		getKeyButton = Primitives.Button({
			Parent = optionsRow,
			Title = props.GetKeyTitle or "Get Key",
			Icon = "lucide:external-link",
			Style = "Ghost",
			Height = 28,
			IconSize = 14,
			TextSize = 12,
			Radius = 9,
			PaddingX = 8,
			LayoutOrder = 2,
			OnClick = function()
				local value = getKeyValue
				if typeof(value) == "function" then
					local ok, result = pcall(value)
					value = ok and result or nil
				end
				if typeof(value) ~= "string" or value == "" then
					self:_SetStatus("No key link is configured.", "Danger")
					return
				end
				if Filesystem.SetClipboard(value) then
					Haptic.Click()
					self:_SetStatus("Key link copied to clipboard.", "Success")
				else
					self:_SetStatus("Clipboard unavailable. Key: " .. value, "Accent")
				end
			end,
		})
		getKeyButton.Instance.ZIndex = 10
	end
	self.GetKeyButton = getKeyButton

	local submitButton = Primitives.Button({
		Parent = content,
		Title = self.ButtonTitle,
		Icon = "lucide:lock-open",
		Style = "Primary",
		FullWidth = true,
		Height = 48,
		TextSize = 15,
		IconSize = 17,
		Radius = 14,
		LayoutOrder = 7,
		ZIndex = 9,
		OnClick = function()
			self:Submit()
		end,
	})
	self.SubmitButton = submitButton

	local footer = Primitives.Create("TextLabel", {
		Name = "Footer",
		Parent = content,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(self.Footer),
		TextSize = 11,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		LayoutOrder = 8,
		ZIndex = 9,
	})
	Theme:Bind(footer, "TextColor3", "TextMuted")

	local function ApplyRememberVisual()
		local on = self.RememberValue == true
		Theme:Bind(rememberBox, "BackgroundColor3", on and "Accent" or "SwitchOff")
		rememberCheck.Instance.Visible = on
	end
	self._ApplyRememberVisual = ApplyRememberVisual

	local function ApplyFieldStroke(token, thickness)
		local resolved = Theme:Get(token)
		Anim.Tween(fieldStroke, 0.16, {
			Color = resolved.Color,
			Transparency = resolved.Transparency,
			Thickness = thickness or 1,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
	self._ApplyFieldStroke = ApplyFieldStroke

	function self:_SetStatus(message, token)
		if message == nil or message == "" then
			status.Visible = false
			status.Text = ""
			return
		end
		Theme:Bind(status, "TextColor3", token or "TextSecondary")
		status.Text = tostring(message)
		status.Visible = true
	end

	function self:_Shake()
		local token = {}
		self._ShakeToken = token
		task.spawn(function()
			local offsets = { 10, -8, 6, -4, 2, 0 }
			for _, offset in offsets do
				if self._ShakeToken ~= token or self.Destroyed then
					return
				end
				Anim.Tween(card, 0.045, {
					Position = UDim2.new(0.5, offset, 0.5, 0),
				}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				task.wait(0.045)
			end
			if not self.Destroyed then
				card.Position = UDim2.fromScale(0.5, 0.5)
			end
		end)
	end

	function self:_ValidateKey(key)
		if typeof(self.Validate) == "function" then
			local ok, accepted, message = pcall(self.Validate, key)
			if not ok then
				return false, "Verification failed. Try again."
			end
			if accepted == true or accepted == key then
				return true, nil
			end
			return false, typeof(message) == "string" and message ~= "" and message or nil
		end
		if typeof(self.OnKey) == "function" then
			local ok, accepted, message = pcall(self.OnKey, key)
			if not ok then
				return false, "Verification failed. Try again."
			end
			if accepted == true then
				return true, nil
			end
			return false, typeof(message) == "string" and message ~= "" and message or nil
		end
		for _, valid in self.Keys do
			if key == tostring(valid) then
				return true, nil
			end
		end
		return false, nil
	end

	function self:_Cooldown()
		local token = {}
		self._CooldownToken = token
		task.spawn(function()
			while not self.Destroyed and self._CooldownToken == token and os.clock() < self.LockUntil do
				local remaining = math.max(1, math.ceil(self.LockUntil - os.clock()))
				self:_SetStatus("Too many attempts. Try again in " .. tostring(remaining) .. "s.", "Danger")
				self.SubmitButton:SetEnabled(false)
				self.SubmitButton:SetTitle("Locked")
				task.wait(0.35)
			end
			if not self.Destroyed and self._CooldownToken == token and not self.Unlocked then
				self.SubmitButton:SetEnabled(true)
				self.SubmitButton:SetTitle(self.ButtonTitle)
				self:_SetStatus("You can try again now.", "Accent")
				self:_ApplyFieldStroke("FieldBorder", 1)
			end
		end)
	end

	function self:_Fail(key, message)
		self.Checking = false
		self.SubmitButton:SetEnabled(true)
		self.SubmitButton:SetTitle(self.ButtonTitle)
		Haptic.Error()
		self:_Shake()
		ApplyFieldStroke("Danger", 1.6)
		self.Attempts += 1
		local remaining = math.max(0, self.MaxAttempts - self.Attempts)
		local defaultMsg = remaining > 0
				and string.format("Invalid key. %d attempt%s left.", remaining, remaining == 1 and "" or "s")
			or "Invalid key. Check the key and try again."
		self:_SetStatus(message or defaultMsg, "Danger")
		if typeof(self.OnFail) == "function" then
			Util.SafeCall("KeySystem.OnFail", self.OnFail, key, message)
		end
		if self.Attempts >= self.MaxAttempts then
			self.Attempts = 0
			self.LockUntil = os.clock() + self.Cooldown
			self:_Cooldown()
		end
	end

	function self:_PublishKey(key)
		self.Key = key
		if self.Library then
			self.Library.Key = key
			self.Library.KeySystemUnlocked = true
			if self.Library.KeyChanged then
				self.Library.KeyChanged:Fire(key)
			end
		end
	end

	function self:_Success(key)
		self.Checking = false
		self.Unlocked = true
		self.Closed = false
		self:_PublishKey(key)
		self.SubmitButton:SetEnabled(false)
		self.SubmitButton:SetTitle("Unlocked")
		self.SubmitButton:SetIcon("lucide:check")
		self.SubmitButton:SetStyle("Success")
		keyBox.TextEditable = false
		rememberHit.Active = false
		self:_SetStatus("Key accepted. Welcome!", "Success")
		ApplyFieldStroke("Success", 1.6)
		Haptic.Success()
		if self.RememberValue then
			Filesystem.Write(self.KeyPath, key)
		else
			Filesystem.Delete(self.KeyPath)
		end
		if typeof(self.OnSuccess) == "function" then
			Util.SafeCall("KeySystem.OnSuccess", self.OnSuccess, key)
		end
		self.UnlockedSignal:Fire(key)
		if not self.KeepOpenOnSuccess then
			task.delay(0.65, function()
				if not self.Destroyed and self.Unlocked then
					self:_HideScreen()
				end
			end)
		end
	end

	function self:_HideScreen()
		Anim.Tween(backdrop, 0.24, {
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		if self.BlurObject then
			pcall(function()
				Anim.Tween(self.BlurObject, 0.24, {
					Transparency = 1,
				})
			end)
		end
		Anim.Scale(cardScale, 0.92, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.25, function()
			if not self.Destroyed and self.Unlocked and self.ScreenGui then
				self.ScreenGui.Enabled = false
			end
		end)
	end

	function self:Submit()
		if self.Destroyed or self.Unlocked or self.Checking then
			return self
		end
		if os.clock() < self.LockUntil then
			self:_SetStatus(
				"Too many attempts. Try again in " .. tostring(math.ceil(self.LockUntil - os.clock())) .. "s.",
				"Danger"
			)
			return self
		end
		local key = Util.Trim(keyBox.Text)
		if key == "" then
			Haptic.Error()
			self:_Shake()
			self:_SetStatus("Enter a key first.", "Danger")
			ApplyFieldStroke("Danger", 1.6)
			return self
		end
		self.Checking = true
		self.SubmitButton:SetEnabled(false)
		self.SubmitButton:SetTitle("Checking...")
		self:_SetStatus("Verifying your key...", "Accent")
		ApplyFieldStroke("Accent", 1.6)
		task.spawn(function()
			local ok, message = self:_ValidateKey(key)
			if self.Destroyed then
				return
			end
			if ok then
				self:_Success(key)
			else
				self:_Fail(key, message)
			end
		end)
		return self
	end

	function self:_AnimateIn()
		if self.Destroyed or self.Unlocked then
			return
		end
		Anim.Tween(backdrop, 0.3, {
			BackgroundTransparency = dimTarget,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		if self.BlurObject then
			pcall(function()
				Anim.Tween(self.BlurObject, 0.35, {
					Transparency = 0,
				}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end)
		end
		Anim.Scale(cardScale, 1, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Haptic.Notify()
		task.delay(0.2, function()
			if not self.Destroyed and not self.Unlocked and self.ScreenGui and self.ScreenGui.Enabled then
				pcall(function()
					keyBox:CaptureFocus()
				end)
			end
		end)
	end

	function self:Open()
		if self.Destroyed or self.Unlocked then
			return self
		end
		self.Closed = false
		if self.ScreenGui then
			self.ScreenGui.Enabled = true
		end
		self:_AnimateIn()
		return self
	end

	function self:Close()
		if self.Destroyed or self.Closed then
			return self
		end
		self.Closed = true
		if self.ScreenGui then
			self.ScreenGui.Enabled = false
		end
		if not self.Unlocked then
			self.UnlockedSignal:Fire(nil)
		end
		if typeof(self.OnClose) == "function" then
			Util.SafeCall("KeySystem.OnClose", self.OnClose)
		end
		return self
	end

	function self:SetKey(key)
		keyBox.Text = tostring(key or "")
		return self
	end

	function self:Reset()
		self.Attempts = 0
		self.LockUntil = 0
		self.Checking = false
		if not self.Unlocked then
			self.SubmitButton:SetEnabled(true)
			self.SubmitButton:SetTitle(self.ButtonTitle)
			self:_SetStatus(nil)
			ApplyFieldStroke("FieldBorder", 1)
		end
		return self
	end

	function self:Wait()
		if self.Unlocked then
			return true
		end
		self.UnlockedSignal:Wait()
		return self.Unlocked
	end

	function self:Destroy()
		if self.Destroyed then
			return
		end
		self.Destroyed = true
		for _, tween in self._BlobTweens do
			pcall(function()
				tween:Cancel()
			end)
		end
		table.clear(self._BlobTweens)
		if not self.Unlocked then
			self.UnlockedSignal:Fire(nil)
		end
		self.UnlockedSignal:DisconnectAll()
		if self.ScreenGui then
			Theme:Cleanup(self.ScreenGui)
			self.ScreenGui:Destroy()
			self.ScreenGui = nil
		end
		self.Library:_RemoveKeySystem(self)
	end

	rememberHit.Activated:Connect(function()
		if self.Unlocked or self.Destroyed then
			return
		end
		self.RememberValue = not self.RememberValue
		Haptic.Click()
		ApplyRememberVisual()
	end)
	keyBox.Focused:Connect(function()
		ApplyFieldStroke("Accent", 1.6)
	end)
	keyBox.FocusLost:Connect(function(enterPressed)
		if self.Unlocked or self.Destroyed then
			return
		end
		if enterPressed then
			self:Submit()
		elseif not self.Checking then
			ApplyFieldStroke("FieldBorder", 1)
		end
	end)

	ApplyRememberVisual()
	ApplyFieldStroke("FieldBorder", 1)
	task.defer(function()
		self:_AnimateIn()
	end)

	if props.AutoRemember ~= false then
		local stored = Filesystem.Read(self.KeyPath)
		if typeof(stored) == "string" and Util.Trim(stored) ~= "" then
			task.spawn(function()
				local key = Util.Trim(stored)
				local ok = self:_ValidateKey(key)
				if self.Destroyed then
					return
				end
				if ok then
					self.RememberValue = true
					self.Unlocked = true
					self:_PublishKey(key)
					if self.ScreenGui then
						self.ScreenGui.Enabled = false
					end
					ApplyRememberVisual()
					if typeof(self.OnSuccess) == "function" then
						Util.SafeCall("KeySystem.OnSuccess", self.OnSuccess, key)
					end
					self.UnlockedSignal:Fire(key)
				else
					Filesystem.Delete(self.KeyPath)
					self.RememberValue = false
					ApplyRememberVisual()
				end
			end)
		end
	end
	return self
end

return KeySystem
