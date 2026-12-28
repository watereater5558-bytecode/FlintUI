local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Services = require("../core/Services")
local Theme = require("../core/Theme")
local Util = require("../core/Util")

local Notification = {}
Notification.__index = Notification

local variants = {
	Info = { soft = "InfoSoft", color = "Info", icon = "lucide:info" },
	Success = { soft = "SuccessSoft", color = "Success", icon = "lucide:check-circle" },
	Warning = { soft = "WarningSoft", color = "Warning", icon = "lucide:triangle-alert" },
	Error = { soft = "DangerSoft", color = "Danger", icon = "lucide:x-circle" },
	Danger = { soft = "DangerSoft", color = "Danger", icon = "lucide:x-circle" },
	Accent = { soft = "AccentSoft", color = "Accent", icon = "lucide:sparkles" },
}

function Notification.new(library, options)
	options = options or {}
	local self = setmetatable({}, Notification)
	self.Library = library
	self.Live = {}
	self.NextId = 0
	self.MaxLive = options.MaxLive or 5
	local vp = Services.Viewport()
	local effectiveWidth = math.min(options.Width or 352, math.max(vp.X - 32, 260))
	self.Width = effectiveWidth
	self.Gap = options.Gap or 10
	self.TopOffset = options.TopOffset or 56

	local screenGui = Primitives.Create("ScreenGui", {
		Name = "FlintUI_Notifications",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = options.DisplayOrder or 5000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = true,
	})
	if library and library.TagScreenGui then
		library:TagScreenGui(screenGui)
	end
	Services.Protect(screenGui)
	screenGui.Parent = Services.Container
	self.ScreenGui = screenGui

	local container = Primitives.Create("Frame", {
		Name = "Stack",
		Parent = screenGui,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 0, self.TopOffset),
		Size = UDim2.new(0, self.Width, 1, -self.TopOffset - 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 10,
	})
	Primitives.Create("UIListLayout", {
		Parent = container,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, self.Gap),
	})
	self.Container = container
	return self
end

function Notification:Push(props, _sourceWindow)
	props = props or {}
	local controller = self
	self.NextId += 1
	local id = self.NextId
	local variant = variants[props.Variant or props.Type or "Accent"] or variants.Accent
	local titleText = props.Title or props.Name or "Notification"
	local contentText = props.Content or props.Description or props.Subtitle
	local duration = props.Duration
	if duration == nil then
		duration = contentText and math.clamp(#tostring(contentText) * 0.055 + 3.5, 3.5, 8) or 4
	end
	duration = tonumber(duration) or 4
	local persistent = duration <= 0
	local canClose = props.CanClose ~= false

	local slot = Primitives.Create("Frame", {
		Name = "Notification_" .. tostring(id),
		Parent = self.Container,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = id,
	})
	local useCanvas = Capabilities.CanvasGroup
	local card = Primitives.Create(useCanvas and "CanvasGroup" or "Frame", {
		Name = "Card",
		Parent = slot,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		GroupTransparency = useCanvas and 1 or nil,
	})
	Primitives.Corner(card, 18)
	Theme:Bind(card, "BackgroundColor3", "Panel")
	Primitives.Stroke(card, "CardBorder", 1, 0)
	Primitives.Shade(card, 0, 0.06, 90)
	local cardZ = card.ZIndex or 1
	Primitives.AddSheen(card, 18, 0.92, cardZ + 1)
	Primitives.TopHighlight(card, 28, 0.62, cardZ + 2)
	Primitives.AddBlurLayer(card, 18, "Medium", cardZ)
	local accentStrip = Primitives.Create("Frame", {
		Name = "AccentStrip",
		Parent = card,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(0, 3, 1, -24),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	Primitives.Corner(accentStrip, 999)
	Theme:Bind(accentStrip, "BackgroundColor3", props.Color or variant.color)
	local cardScale = Primitives.Create("UIScale", {
		Parent = card,
		Scale = 0.94,
	})
	local content = Primitives.Create("Frame", {
		Name = "Content",
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	Primitives.Create("UIPadding", {
		Parent = content,
		PaddingTop = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, persistent and 14 or 17),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	Primitives.Create("UIListLayout", {
		Parent = content,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 4,
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 10),
	})
	local iconToken = props.Color or variant.color
	local softToken = props.Background or variant.soft
	if typeof(iconToken) == "Color3" then
		softToken = props.Background or iconToken
	end
	local badge = Primitives.Create("Frame", {
		Name = "IconBadge",
		Parent = header,
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 5,
	})
	Primitives.Corner(badge, 11)
	Theme:Bind(badge, "BackgroundColor3", softToken, 0)
	if typeof(iconToken) == "Color3" then
		Theme:Bind(badge, "BackgroundColor3", iconToken, 0.82)
	end
	local icon = Icon.Create({
		Parent = badge,
		Icon = props.Icon or variant.icon,
		Size = 18,
		Color = iconToken,
		Name = "Icon",
	})
	icon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	icon.Instance.ZIndex = 6

	local textBlock = Primitives.Create("Frame", {
		Name = "Text",
		Parent = header,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -74, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 5,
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
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = textBlock,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(titleText),
		TextSize = 14,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 1,
		ZIndex = 5,
	})
	Theme:Bind(title, "TextColor3", "Text")
	local description = nil
	if contentText and contentText ~= "" then
		description = Primitives.Create("TextLabel", {
			Name = "Content",
			Parent = textBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(contentText),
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

	local handle = {
		ID = id,
		Title = titleText,
		Content = contentText,
		Instance = slot,
		Card = card,
		Closed = false,
		Hovered = false,
		_Duration = duration,
		_Persistent = persistent,
		_ProgressTween = nil,
		_CloseConnection = nil,
	}
	if canClose then
		local closeButton = Primitives.IconButton({
			Parent = header,
			Icon = "lucide:x",
			Size = 24,
			IconSize = 13,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverColor = "Text",
			LayoutOrder = 3,
			Name = "Close",
			OnClick = function()
				handle:Hide()
			end,
		})
		closeButton.Instance.ZIndex = 6
	end

	if props.Actions and #props.Actions > 0 then
		local actionsFrame = Primitives.Create("Frame", {
			Name = "Actions",
			Parent = content,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			ZIndex = 4,
		})
		Primitives.Create("UIListLayout", {
			Parent = actionsFrame,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 6),
		})
		local count = #props.Actions
		for index, action in props.Actions do
			local button = Primitives.Button({
				Parent = actionsFrame,
				Title = action.Title or "Action",
				Icon = action.Icon,
				Style = action.Style or action.Variant or "Secondary",
				Size = UDim2.new(1 / count, -(6 * (count - 1)) / count, 0, 32),
				Height = 32,
				IconSize = 14,
				TextSize = 12,
				LayoutOrder = index,
				OnClick = function()
					if typeof(action.OnClick) == "function" then
						Util.SafeCall("Notification.Action", action.OnClick, handle)
					end
					if action.Close ~= false and action.KeepOpen ~= true then
						handle:Hide()
					end
				end,
			})
			button.Instance.ZIndex = 5
		end
	end

	if not persistent then
		local bar = Primitives.Create("Frame", {
			Name = "Duration",
			Parent = card,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 2.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 8,
		})
		Theme:Bind(bar, "BackgroundColor3", iconToken)
		Primitives.Gradient(bar, iconToken, "Accent2", 0)
		local ok, tween = pcall(function()
			local info = TweenInfo.new(duration, Enum.EasingStyle.Linear)
			local created = Services.TweenService:Create(bar, info, {
				Size = UDim2.new(0, 0, 0, 2.5),
			})
			created:Play()
			return created
		end)
		if ok then
			handle._ProgressTween = tween
		end
	end

	function handle:_DestroySlot()
		if slot.Parent then
			Theme:Cleanup(slot)
			slot:Destroy()
		end
		local index = table.find(controller.Live, handle)
		if index then
			table.remove(controller.Live, index)
		end
	end

	function handle:Hide()
		if self.Closed then
			return
		end
		self.Closed = true
		if self._ProgressTween then
			pcall(function()
				self._ProgressTween:Cancel()
			end)
		end
		if useCanvas then
			Anim.Tween(card, 0.22, {
				GroupTransparency = 1,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		else
			Anim.Tween(card, 0.22, {
				BackgroundTransparency = 1,
			})
		end
		Anim.Scale(cardScale, 0.94, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.22, function()
			handle:_DestroySlot()
		end)
		return handle
	end
	function handle:Dismiss()
		return handle:Hide()
	end

	card.MouseEnter:Connect(function()
		handle.Hovered = true
		if handle._ProgressTween then
			pcall(function()
				handle._ProgressTween:Pause()
			end)
		end
	end)
	card.MouseLeave:Connect(function()
		handle.Hovered = false
		if handle._ProgressTween and not handle.Closed then
			pcall(function()
				handle._ProgressTween:Play()
			end)
		end
	end)

	table.insert(self.Live, handle)
	while #self.Live > self.MaxLive do
		local oldest = self.Live[1]
		if oldest == handle then
			break
		end
		oldest:Hide()
		table.remove(self.Live, 1)
	end

	if useCanvas then
		Anim.Tween(card, 0.34, {
			GroupTransparency = 0,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
	Anim.Scale(cardScale, 1, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	Haptic.Notify()

	if not persistent then
		task.spawn(function()
			local remaining = duration
			while remaining > 0 and not handle.Closed do
				local dt = task.wait(0.05)
				if not handle.Hovered then
					remaining -= dt
				end
			end
			if not handle.Closed then
				handle:Hide()
			end
		end)
	end
	return handle
end

function Notification:Toast(props, sourceWindow)
	props = props or {}
	local toast = table.clone(props)
	toast.Title = props.Title or "Toast"
	toast.Content = props.Content or props.Subtitle
	toast.Duration = props.Duration or 3
	return self:Push(toast, sourceWindow)
end

function Notification:Clear()
	for index = #self.Live, 1, -1 do
		local handle = self.Live[index]
		if handle and not handle.Closed then
			handle:Hide()
		end
	end
	table.clear(self.Live)
end

function Notification:Destroy()
	self:Clear()
	if self.ScreenGui then
		Theme:Cleanup(self.ScreenGui)
		self.ScreenGui:Destroy()
		self.ScreenGui = nil
	end
end

return Notification
