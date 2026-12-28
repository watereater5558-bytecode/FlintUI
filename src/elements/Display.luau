local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Filesystem = require("../core/Filesystem")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Pointer = require("../core/Pointer")
local Primitives = require("../ui/Primitives")
local Services = require("../core/Services")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Base = require("./Base")

local Display = {}

local function AttachVisibility(handle, root)
	handle._UserVisible = true
	handle._SectionHidden = false
	function handle.ApplyVisible()
		root.Visible = handle._UserVisible ~= false and not handle._SectionHidden
	end
	function handle.SetVisible(_, visible)
		handle._UserVisible = visible ~= false
		handle.ApplyVisible()
		return handle
	end
	function handle.SetSectionHidden(_, hidden)
		handle._SectionHidden = hidden == true
		handle.ApplyVisible()
		return handle
	end
	function handle.SetEnabled()
		return handle
	end
	function handle.Lock()
		return handle
	end
	function handle.Unlock()
		return handle
	end
	function handle.IsLocked()
		return false
	end
	return handle
end

function Display.Paragraph(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "Paragraph",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 3),
	})
	local handle = {
		Kind = "Paragraph",
		Instance = root,
		Window = ctx.Window,
	}
	local titleText = props.Title or props.Name
	local bodyText = props.Content or props.Text
	local title = nil
	if titleText then
		local row = Primitives.Create("Frame", {
			Name = "Heading",
			Parent = root,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		Primitives.Create("UIListLayout", {
			Parent = row,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 8),
		})
		local hasIcon = props.Icon ~= nil and props.Icon ~= ""
		if hasIcon then
			local icon = Icon.Create({
				Parent = row,
				Icon = props.Icon,
				Size = 17,
				Color = props.IconColor or "Accent",
				LayoutOrder = 1,
			})
			handle.Icon = icon
		end
		title = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = row,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, hasIcon and -25 or 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(titleText),
			TextSize = props.TextSize or 15,
			FontFace = Fonts.Get("SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = true,
			LayoutOrder = 2,
		})
		if Capabilities.UIFlexItem then
			Primitives.Create("UIFlexItem", {
				Parent = title,
				FlexMode = Enum.UIFlexMode.Fill,
			})
		end
		Theme:Bind(title, "TextColor3", props.TitleColor or "Text")
		handle.TitleLabel = title
	end
	local body = nil
	if bodyText then
		body = Primitives.Create("TextLabel", {
			Name = "Content",
			Parent = root,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(bodyText),
			TextSize = props.ContentSize or 13,
			FontFace = Fonts.Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
		})
		Theme:Bind(body, "TextColor3", props.ContentColor or "TextSecondary")
		handle.BodyLabel = body
	end
	handle.Title = titleText
	handle.Content = bodyText
	function handle.Set(_, text)
		handle.Content = tostring(text or "")
		if handle.BodyLabel then
			handle.BodyLabel.Text = handle.Content
		else
			body = Primitives.Create("TextLabel", {
				Name = "Content",
				Parent = root,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = handle.Content,
				TextSize = 13,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = 2,
			})
			Theme:Bind(body, "TextColor3", "TextSecondary")
			handle.BodyLabel = body
		end
		return handle
	end
	function handle.SetTitle(_, text)
		handle.Title = tostring(text or "")
		if handle.TitleLabel then
			handle.TitleLabel.Text = handle.Title
		end
		return handle
	end
	function handle.SetContent(_, text)
		return handle:Set(text)
	end
	function handle.Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Label(ctx, props)
	props = props or {}
	local text = props.Text or props.Title or "Label"
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = props.Uppercase and string.upper(tostring(text)) or tostring(text),
		TextSize = props.TextSize or 12,
		FontFace = Fonts.Get(props.Weight or "SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = props.TextXAlignment or props.Align or Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = ctx.Order,
	})
	Theme:Bind(label, "TextColor3", props.TextColor or "TextSecondary")
	Primitives.Create("UIPadding", {
		Parent = label,
		PaddingTop = UDim.new(0, props.IsPadding and 4 or 1),
		PaddingBottom = UDim.new(0, props.IsPadding and 4 or 1),
		PaddingLeft = UDim.new(0, props.PaddingX or 4),
		PaddingRight = UDim.new(0, props.PaddingX or 4),
	})
	local handle = {
		Kind = "Label",
		Instance = label,
		LabelFrame = label,
		Window = ctx.Window,
		Text = tostring(text),
	}
	function handle.Set(_, value)
		handle.Text = tostring(value or "")
		label.Text = props.Uppercase and string.upper(handle.Text) or handle.Text
		return handle
	end
	function handle.Destroy()
		if label.Parent then
			label:Destroy()
		end
	end
	AttachVisibility(handle, label)
	if ctx.Parent then
		label.Parent = ctx.Parent
	end
	return handle
end

function Display.Divider(ctx, props)
	props = props or {}
	local vertical = props.Orientation == "Vertical" or props.Direction == "Vertical" or props.Vertical == true
	if vertical then
		local root = Primitives.Create("Frame", {
			Name = "VerticalDivider",
			Size = UDim2.new(0, props.Spacing or 9, 0, props.Height or 28),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = ctx.Order,
		})
		local line = Primitives.Create("Frame", {
			Name = "Line",
			Parent = root,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0, 1, 1, -4),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
		})
		Theme:Bind(line, "BackgroundColor3", "Separator")
		local handle = {
			Kind = "Divider",
			Instance = root,
			Window = ctx.Window,
			Orientation = "Vertical",
		}
		function handle.SetHeight(_, h)
			root.Size = UDim2.new(0, props.Spacing or 9, 0, tonumber(h) or 28)
			return handle
		end
		function handle.Destroy()
			Theme:Cleanup(root)
			if root.Parent then
				root:Destroy()
			end
		end
		AttachVisibility(handle, root)
		if ctx.Parent then
			root.Parent = ctx.Parent
		end
		return handle
	end
	local root = Primitives.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, props.Spacing or 8),
		PaddingBottom = UDim.new(0, props.Spacing or 8),
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
	})
	local handle = {
		Kind = "Divider",
		Instance = root,
		Window = ctx.Window,
		Text = props.Text or "",
	}
	local function MakeLine(order)
		local line = Primitives.Create("Frame", {
			Name = "Line",
			Parent = root,
			Size = UDim2.new(0, 0, 0, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = order,
		})
		Theme:Bind(line, "BackgroundColor3", "Separator")
		if Capabilities.UIFlexItem then
			Primitives.Create("UIFlexItem", {
				Parent = line,
				FlexMode = Enum.UIFlexMode.Fill,
			})
		end
		return line
	end
	local function Build(text)
		for _, child in root:GetChildren() do
			if child:IsA("GuiObject") or child:IsA("UIListLayout") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		Primitives.Create("UIListLayout", {
			Parent = root,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 10),
		})
		text = text or ""
		if props.Line == false then
			return
		end
		if text == "" then
			local line = MakeLine(1)
			line.Size = UDim2.new(1, 0, 0, 1)
			if Capabilities.UIFlexItem then
				local flex = line:FindFirstChildOfClass("UIFlexItem")
				if flex then
					flex:Destroy()
				end
			end
			return
		end
		if Capabilities.UIFlexItem then
			MakeLine(1)
			local label = Primitives.Create("TextLabel", {
				Name = "Text",
				Parent = root,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 0, 16),
				AutomaticSize = Enum.AutomaticSize.X,
				Text = tostring(text),
				TextSize = 11,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				LayoutOrder = 2,
			})
			Theme:Bind(label, "TextColor3", "TextMuted")
			MakeLine(3)
		else
			local label = Primitives.Create("TextLabel", {
				Name = "Text",
				Parent = root,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 16),
				Text = tostring(text),
				TextSize = 11,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				LayoutOrder = 1,
			})
			Theme:Bind(label, "TextColor3", "TextMuted")
		end
	end
	function handle.Set(_, text)
		handle.Text = tostring(text or "")
		Build(handle.Text)
		return handle
	end
	function handle.Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	Build(handle.Text)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Space(ctx, props)
	props = props or {}
	local height = props.Height or 6
	local root = Primitives.Create("Frame", {
		Name = "Space",
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	local handle = {
		Kind = "Space",
		Instance = root,
		Height = height,
		Window = ctx.Window,
	}
	function handle.SetHeight(_, value)
		handle.Height = tonumber(value) or handle.Height
		root.Size = UDim2.new(1, 0, 0, handle.Height)
		return handle
	end
	function handle.Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Image(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "ImageCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", props.Fill or "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Shade(root, 0, 0.08, 90)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	local imageLabel = Primitives.Create("ImageLabel", {
		Name = "Image",
		Parent = root,
		Size = UDim2.new(1, 0, 0, props.Height or 180),
		BackgroundColor3 = Color3.fromRGB(12, 14, 20),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Image = props.Image or props.Source or "",
		ScaleType = props.ScaleType or Enum.ScaleType.Crop,
		ClipsDescendants = true,
		LayoutOrder = 1,
	})
	Primitives.Corner(imageLabel, props.Radius or 12)
	local handle = {
		Kind = "Image",
		Instance = root,
		Image = imageLabel,
		Window = ctx.Window,
		ImageId = props.Image or props.Source or "",
		Height = props.Height or 180,
		AspectRatio = props.AspectRatio,
		Radius = props.Radius or 12,
	}
	local caption = nil
	if props.Caption and props.Caption ~= "" then
		caption = Primitives.Create("TextLabel", {
			Name = "Caption",
			Parent = root,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(props.Caption),
			TextSize = 12,
			FontFace = Fonts.Get("Medium"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			LayoutOrder = 2,
		})
		Theme:Bind(caption, "TextColor3", "TextSecondary")
	end
	local function ApplySize()
		if handle.AspectRatio and handle.AspectRatio > 0 then
			local width = root.AbsoluteSize.X - 12
			if width <= 0 then
				width = 300
			end
			local height = math.max(48, math.round(width / handle.AspectRatio))
			imageLabel.Size = UDim2.new(1, 0, 0, height)
			handle.Height = height
		else
			imageLabel.Size = UDim2.new(1, 0, 0, handle.Height)
		end
	end
	local sizeConn = nil
	if props.AspectRatio then
		sizeConn = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(ApplySize)
	end
	local hitbox = nil
	if typeof(props.OnClick) == "function" then
		hitbox = Primitives.Create("TextButton", {
			Name = "ImageHit",
			Parent = imageLabel,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 5,
		})
		hitbox.Activated:Connect(function()
			Haptic.Click()
			Util.SafeCall("Image.OnClick", props.OnClick, handle)
		end)
	end
	function handle:Set(image)
		self.ImageId = image or ""
		imageLabel.Image = self.ImageId
		return self
	end
	function handle:SetHeight(height)
		self.AspectRatio = nil
		self.Height = tonumber(height) or self.Height
		imageLabel.Size = UDim2.new(1, 0, 0, self.Height)
		return self
	end
	function handle:SetAspectRatio(ratio)
		self.AspectRatio = tonumber(ratio)
		if self.AspectRatio and not sizeConn then
			sizeConn = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(ApplySize)
		end
		ApplySize()
		return self
	end
	function handle:Destroy()
		if sizeConn then
			sizeConn:Disconnect()
			sizeConn = nil
		end
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	ApplySize()
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Badge(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "Badge",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
	})
	local pill = Primitives.Pill({
		Parent = root,
		Text = props.Title or props.Text or "Badge",
		Icon = props.Icon,
		Fill = props.Fill or "AccentSoft",
		Stroke = props.Stroke or "AccentBorder",
		TextColor = props.TextColor or "Accent",
		IconColor = props.IconColor or props.TextColor or "Accent",
		Height = props.Height or 24,
		LayoutOrder = 1,
	})
	local handle = {
		Kind = "Badge",
		Instance = root,
		Pill = pill,
		Window = ctx.Window,
	}
	function handle.SetText(_, text)
		pill:SetText(text)
		return handle
	end
	function handle.SetTitle(_, text)
		pill:SetText(text)
		return handle
	end
	function handle.SetColor(_, fill, stroke, text)
		pill:SetColor(fill, stroke, text)
		return handle
	end
	function handle.SetIcon(_, icon)
		pill:SetIcon(icon)
		return handle
	end
	function handle.Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Stat(ctx, props)
	props = props or {}
	local root = Primitives.Create("Frame", {
		Name = "Stat",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Shade(root, 0, 0.08, 90)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 4),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = root,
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
		Padding = UDim.new(0, 8),
	})
	if props.Icon then
		local badge = Primitives.Create("Frame", {
			Name = "IconBadge",
			Parent = header,
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		Primitives.Corner(badge, 9)
		Theme:Bind(badge, "BackgroundColor3", props.IconBackground or "AccentSoft")
		local icon = Icon.Create({
			Parent = badge,
			Icon = props.Icon,
			Size = 15,
			Color = props.IconColor or "Accent",
		})
		icon.Instance.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Instance.Position = UDim2.fromScale(0.5, 0.5)
	end
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = Capabilities.UIFlexItem and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -40, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(props.Title or props.Name or "Stat"),
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = 2,
	})
	Theme:Bind(title, "TextColor3", "TextSecondary")
	if Capabilities.UIFlexItem then
		Primitives.Create("UIFlexItem", {
			Parent = title,
			FlexMode = Enum.UIFlexMode.Fill,
		})
	end
	local description = nil
	if props.Description then
		description = Primitives.Create("TextLabel", {
			Name = "Description",
			Parent = root,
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
		})
		Theme:Bind(description, "TextColor3", "TextSecondary")
	end
	local valueRow = Primitives.Create("Frame", {
		Name = "ValueRow",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
	})
	Primitives.Create("UIListLayout", {
		Parent = valueRow,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	local valueLabel = Primitives.Create("TextLabel", {
		Name = "Value",
		Parent = valueRow,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = props.ValueSize or 28,
		FontFace = Fonts.Get("Bold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		LayoutOrder = 1,
	})
	Theme:Bind(valueLabel, "TextColor3", props.ValueColor or "Text")
	local valueScale = Primitives.Create("UIScale", {
		Parent = valueLabel,
		Scale = 1,
	})
	local trendLabel = nil
	if props.Trend then
		trendLabel = Primitives.Create("TextLabel", {
			Name = "Trend",
			Parent = valueRow,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = tostring(props.Trend),
			TextSize = 12,
			FontFace = Fonts.Get("SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
		})
		Theme:Bind(trendLabel, "TextColor3", props.TrendColor or "Success")
	end
	local handle = {
		Kind = "Stat",
		Instance = root,
		Window = ctx.Window,
		Value = tonumber(props.Value) or 0,
		Prefix = props.Prefix or "",
		Suffix = props.Suffix or "",
		Format = props.Format,
		Decimals = props.Decimals,
	}
	function handle:_Format(value)
		if typeof(handle.Format) == "function" then
			local ok, formatted = pcall(handle.Format, value)
			if ok and typeof(formatted) == "string" then
				return formatted
			end
		end
		return handle.Prefix .. Util.FormatNumber(value, handle.Decimals) .. handle.Suffix
	end
	function handle.Set(_, value, animate)
		value = tonumber(value) or 0
		handle.Value = value
		valueLabel.Text = handle:_Format(value)
		if animate ~= false then
			valueScale.Scale = 0.94
			Anim.Tween(valueScale, 0.3, {
				Scale = 1,
			}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
		return handle
	end
	function handle.Get()
		return handle.Value
	end
	function handle.SetTitle(_, text)
		title.Text = tostring(text or "")
		return handle
	end
	function handle.SetDescription(_, text)
		if description then
			description.Text = tostring(text or "")
		elseif text ~= nil and text ~= "" then
			description = Primitives.Create("TextLabel", {
				Name = "Description",
				Parent = root,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = tostring(text),
				TextSize = 12,
				FontFace = Fonts.Get("Regular"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = 2,
			})
			Theme:Bind(description, "TextColor3", "TextSecondary")
		end
		return handle
	end
	function handle.SetTrend(_, text, color)
		if trendLabel then
			trendLabel.Text = tostring(text or "")
			trendLabel.Visible = text ~= nil and text ~= ""
			if color then
				Theme:Bind(trendLabel, "TextColor3", color)
			end
		elseif text ~= nil and text ~= "" then
			trendLabel = Primitives.Create("TextLabel", {
				Name = "Trend",
				Parent = valueRow,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 0, 0, 18),
				AutomaticSize = Enum.AutomaticSize.X,
				Text = tostring(text),
				TextSize = 12,
				FontFace = Fonts.Get("SemiBold"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 2,
			})
			Theme:Bind(trendLabel, "TextColor3", color or "Success")
		end
		return handle
	end
	function handle.Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	AttachVisibility(handle, root)
	valueLabel.Text = handle:_Format(handle.Value)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Progress(ctx, props)
	props = props or {}
	local self = setmetatable({}, {
		__index = Base,
	})
	local range = props.Range
	local minValue = props.Min
	local maxValue = props.Max
	if range then
		if minValue == nil then
			minValue = range[1] or range.Min
		end
		if maxValue == nil then
			maxValue = range[2] or range.Max
		end
	end
	local steps = Util.IsFinite(props.Steps) and math.floor(props.Steps) or nil
	if steps and steps < 2 then
		steps = nil
	end
	minValue = Util.IsFinite(minValue) and minValue or 0
	maxValue = Util.IsFinite(maxValue) and maxValue or (steps or 1)
	if maxValue < minValue then
		minValue, maxValue = maxValue, minValue
	end
	local initial = Util.Clamp(Util.IsFinite(props.Value) and props.Value or minValue, minValue, maxValue)
	Base.Init(self, ctx, "Progress", props, initial, "Progress")
	self.Min = minValue
	self.Max = maxValue
	self.Steps = steps
	self.Text = props.Text
	self.Format = props.Format
	self.ShowValue = props.ShowValue ~= false
	self.Indeterminate = props.Indeterminate == true
	self._SweepTween = nil

	local card = Base.BuildCard(self, {
		RightWidth = self.ShowValue and 82 or 0,
		RightHeight = 28,
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Hover = false,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true
	local readout = Primitives.Create("TextLabel", {
		Name = "Readout",
		Parent = card.Right,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		Visible = self.ShowValue,
	})
	Theme:Bind(readout, "TextColor3", "Accent")
	self.Readout = readout
	local track = nil
	local fill = nil
	local stepFills = nil

	function self:_Ratio()
		local span = self.Max - self.Min
		if span <= 0 then
			return 1
		end
		return Util.Clamp((self.Value - self.Min) / span, 0, 1)
	end

	function self:_FilledSteps()
		if not self.Steps then
			return 0
		end
		return math.clamp(math.round(self:_Ratio() * self.Steps), 0, self.Steps)
	end

	function self:_Readout()
		if self.Text ~= nil then
			return tostring(self.Text)
		end
		if typeof(self.Format) == "function" then
			local ok, formatted = pcall(self.Format, self.Value, self.Min, self.Max)
			if ok and typeof(formatted) == "string" then
				return formatted
			end
		end
		if self.Steps then
			return string.format("%d/%d", self:_FilledSteps(), self.Steps)
		end
		if self.Indeterminate then
			return "..."
		end
		return string.format("%d%%", math.round(self:_Ratio() * 100))
	end

	local function BuildSteps()
		track = Primitives.Create("Frame", {
			Name = "Steps",
			Parent = card.Body,
			Size = UDim2.new(1, 0, 0, 8),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
		Primitives.Create("UIListLayout", {
			Parent = track,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 5),
		})
		stepFills = {}
		local count = self.Steps
		for index = 1, count do
			local segment = Primitives.Create("Frame", {
				Name = "Segment",
				Parent = track,
				Size = UDim2.new(1 / count, -(5 * (count - 1)) / count, 1, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				LayoutOrder = index,
			})
			Primitives.Corner(segment, 999)
			Theme:Bind(segment, "BackgroundColor3", "Track")
			local stepFill = Primitives.Create("Frame", {
				Name = "Fill",
				Parent = segment,
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 2,
			})
			Primitives.Corner(stepFill, 999)
			Primitives.GradientFill(stepFill, "Accent", "Accent2", 0)
			stepFills[index] = stepFill
		end
	end

	local function BuildTrack()
		track = Primitives.Create("Frame", {
			Name = "Track",
			Parent = card.Body,
			Size = UDim2.new(1, 0, 0, 8),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		})
		Primitives.Corner(track, 999)
		Theme:Bind(track, "BackgroundColor3", "Track")
		fill = Primitives.Create("Frame", {
			Name = "Fill",
			Parent = track,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		Primitives.Corner(fill, 999)
		Primitives.GradientFill(fill, "Accent", "Accent2", 0)
	end

	if self.Steps then
		BuildSteps()
	else
		BuildTrack()
	end

	function self:_StopSweep()
		if self._SweepTween then
			pcall(function()
				self._SweepTween:Cancel()
			end)
			self._SweepTween = nil
		end
	end

	function self:_StartSweep()
		if not fill then
			return
		end
		self:_StopSweep()
		fill.Size = UDim2.new(0.36, 0, 1, 0)
		fill.Position = UDim2.new(-0.36, 0, 0, 0)
		local ok, tween = pcall(function()
			local info = TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false)
			local created = Services.TweenService:Create(fill, info, {
				Position = UDim2.new(1, 0, 0, 0),
			})
			created:Play()
			return created
		end)
		if ok then
			self._SweepTween = tween
		end
	end

	function self:_ApplyVisual(animate)
		if self.Steps then
			local filled = self:_FilledSteps()
			for index, stepFill in stepFills do
				local on = index <= filled
				if animate then
					Anim.Tween(stepFill, 0.2, {
						BackgroundTransparency = on and 0 or 1,
					})
				else
					stepFill.BackgroundTransparency = on and 0 or 1
				end
			end
		elseif fill then
			if self.Indeterminate then
				self:_StartSweep()
			else
				self:_StopSweep()
				fill.Position = UDim2.new(0, 0, 0, 0)
				local target = UDim2.new(self:_Ratio(), 0, 1, 0)
				if animate then
					Anim.Tween(fill, 0.4, {
						Size = target,
					}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				else
					fill.Size = target
				end
			end
		end
		readout.Text = self:_Readout()
	end

	function self:Set(value, silent)
		value = Util.Clamp(tonumber(value) or self.Min, self.Min, self.Max)
		self.Value = value
		self.value = value
		self:_ApplyVisual(true)
		if not silent then
			self.OnChanged:Fire(value)
		end
		return self
	end

	function self:SetRange(minValue, maxValue)
		minValue = tonumber(minValue) or self.Min
		maxValue = tonumber(maxValue) or self.Max
		if maxValue < minValue then
			minValue, maxValue = maxValue, minValue
		end
		self.Min = minValue
		self.Max = maxValue
		self.Value = Util.Clamp(self.Value, self.Min, self.Max)
		self.value = self.Value
		self:_ApplyVisual(false)
		return self
	end

	function self:SetText(text)
		self.Text = text
		readout.Text = self:_Readout()
		return self
	end

	function self:SetIndeterminate(state)
		if self.Steps then
			return self
		end
		state = state == true
		if self.Indeterminate == state then
			return self
		end
		self.Indeterminate = state
		self:_ApplyVisual(false)
		return self
	end

	function self:Get()
		return self.Value
	end

	function self:GetPercentage()
		return self:_Ratio()
	end

	function self:OnEnabledChanged()
		card.Instance.Active = self.Enabled
	end

	function self:Destroy()
		self:_StopSweep()
		Base.Destroy(self)
	end

	self:_ApplyVisual(false)
	Base.Dim(self, not self.Enabled)
	return self
end

function Display.Code(ctx, props)
	props = props or {}
	local window = ctx.Window
	local root = Primitives.Create("Frame", {
		Name = "Code",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "CodeBg")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 0),
	})
	local handle = {
		Kind = "Code",
		Instance = root,
		Window = window,
		Title = props.Title,
		Code = tostring(props.Code or ""),
		CodeSize = props.CodeSize or 13,
		CanCopy = props.CanCopy ~= false,
		MaxHeight = props.MaxHeight,
	}
	local header = nil
	local copyButton = nil
	if props.Title ~= nil or handle.CanCopy then
		header = Primitives.Create("Frame", {
			Name = "Header",
			Parent = root,
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		})
		local title = Primitives.Create("TextLabel", {
			Name = "Title",
			Parent = header,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -56, 1, 0),
			Position = UDim2.new(0, 14, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Text = tostring(props.Title or "Code"),
			TextSize = 12,
			FontFace = Fonts.Get("SemiBold"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		Theme:Bind(title, "TextColor3", "TextSecondary")
		handle.TitleLabel = title
		if handle.CanCopy then
			copyButton = Primitives.IconButton({
				Parent = header,
				Icon = "lucide:copy",
				Size = 26,
				IconSize = 14,
				Fill = "White",
				FillExtra = 1,
				Stroke = "White",
				StrokeExtra = 1,
				Color = "TextSecondary",
				HoverFill = "CardHover",
				HoverColor = "Text",
				Name = "Copy",
			})
			copyButton.Instance.AnchorPoint = Vector2.new(1, 0.5)
			copyButton.Instance.Position = UDim2.new(1, -8, 0.5, 0)
			handle.CopyButton = copyButton
		end
	end
	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "CodeScroll",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 80),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		ScrollingDirection = Enum.ScrollingDirection.XY,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.new(1, 1, 1),
		ScrollBarImageTransparency = 0.6,
		ClipsDescendants = true,
		LayoutOrder = 2,
	})
	Primitives.Create("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	local label = Primitives.Create("TextLabel", {
		Name = "CodeText",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = handle.Code,
		TextSize = handle.CodeSize,
		FontFace = Fonts.Code(),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = false,
		RichText = false,
	})
	Theme:Bind(label, "TextColor3", "CodeText")
	handle.Scroll = scroll
	handle.CodeLabel = label

	local function Measure()
		local lines = 1
		for _ in string.gmatch(handle.Code, "\n") do
			lines += 1
		end
		local lineHeight = math.floor(handle.CodeSize * 1.5)
		local contentHeight = lines * lineHeight + 26
		local maxHeight = math.max(handle.MaxHeight or 260, 52)
		scroll.Size = UDim2.new(1, 0, 0, math.clamp(contentHeight, 52, maxHeight))
	end

	function handle:SetCode(code)
		self.Code = tostring(code or "")
		label.Text = self.Code
		Measure()
		return self
	end

	function handle:Set(code)
		return self:SetCode(code)
	end

	function handle:SetTitle(title)
		self.Title = title
		if self.TitleLabel then
			self.TitleLabel.Text = tostring(title or "Code")
		end
		return self
	end

	function handle:Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	if copyButton then
		copyButton.OnClick = nil
		copyButton.Instance.Activated:Connect(function()
			if Filesystem.SetClipboard(handle.Code) then
				Haptic.Click()
				copyButton:SetIcon("lucide:check")
				copyButton:SetColor("Success", "Success")
				task.delay(1.3, function()
					if copyButton.Instance and copyButton.Instance.Parent then
						copyButton:SetIcon("lucide:copy")
						copyButton:SetColor("TextSecondary", "Text")
					end
				end)
			end
		end)
	end
	Measure()
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Console(ctx, props)
	props = props or {}
	local window = ctx.Window
	local lines = {}
	local maxLines = math.max(1, math.floor(props.MaxLines or 200))
	local follow = props.Follow ~= false
	local handle = {
		Kind = "Console",
		Instance = nil,
		Window = window,
		Title = props.Title or "Console",
		Description = props.Description,
		Height = props.Height or 130,
		Follow = follow,
		MaxLines = maxLines,
	}
	local root = Primitives.Create("Frame", {
		Name = "Console",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "CodeBg")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 0),
	})
	local header = Primitives.Create("Frame", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	})
	local title = Primitives.Create("TextLabel", {
		Name = "Title",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -96, 1, 0),
		Position = UDim2.new(0, 14, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = handle.Title,
		TextSize = 13,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Theme:Bind(title, "TextColor3", "Text")
	local actions = Primitives.Create("Frame", {
		Name = "Actions",
		Parent = header,
		Size = UDim2.new(0, 80, 0, 28),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	Primitives.Create("UIListLayout", {
		Parent = actions,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 4),
	})
	local copyButton = Primitives.IconButton({
		Parent = actions,
		Icon = "lucide:copy",
		Size = 26,
		IconSize = 14,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextSecondary",
		HoverFill = "CardHover",
		HoverColor = "Text",
		LayoutOrder = 1,
		Name = "Copy",
	})
	local clearButton = Primitives.IconButton({
		Parent = actions,
		Icon = "lucide:trash",
		Size = 26,
		IconSize = 14,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextSecondary",
		HoverFill = "CardHover",
		HoverColor = "Text",
		LayoutOrder = 2,
		Name = "Clear",
	})
	local scroll = Primitives.Create("ScrollingFrame", {
		Name = "ConsoleScroll",
		Parent = root,
		Size = UDim2.new(1, 0, 0, handle.Height),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		ScrollingDirection = Enum.ScrollingDirection.XY,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.new(1, 1, 1),
		ScrollBarImageTransparency = 0.6,
		ClipsDescendants = true,
		LayoutOrder = 2,
	})
	Primitives.Create("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	local label = Primitives.Create("TextLabel", {
		Name = "Output",
		Parent = scroll,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = 12,
		FontFace = Fonts.Code(),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = false,
	})
	Theme:Bind(label, "TextColor3", "CodeText")
	handle.Instance = root
	handle.Scroll = scroll
	handle.Label = label

	local function Render()
		label.Text = #lines > 0 and table.concat(lines, "\n") or " "
		if handle.Follow then
			task.defer(function()
				if scroll.Parent then
					local canvas = scroll.AbsoluteCanvasSize.Y
					local windowSize = scroll.AbsoluteWindowSize.Y
					scroll.CanvasPosition = Vector2.new(0, math.max(0, canvas - windowSize))
				end
			end)
		end
	end

	local function PushRaw(text)
		local normalized = string.gsub(tostring(text or ""), "\r\n", "\n")
		if normalized == "" then
			lines[#lines + 1] = ""
		else
			for line in string.gmatch(normalized .. "\n", "(.-)\n") do
				lines[#lines + 1] = line
			end
		end
		while #lines > handle.MaxLines do
			table.remove(lines, 1)
		end
	end

	function handle:Set(text)
		table.clear(lines)
		PushRaw(text)
		Render()
		return self
	end

	function handle:Append(line)
		PushRaw(line)
		Render()
		return self
	end

	function handle:Clear()
		table.clear(lines)
		Render()
		return self
	end

	function handle:Get()
		return table.concat(lines, "\n")
	end

	function handle:Copy()
		return Filesystem.SetClipboard(self:Get())
	end

	function handle:SetHeight(height)
		self.Height = tonumber(height) or self.Height
		scroll.Size = UDim2.new(1, 0, 0, self.Height)
		return self
	end

	function handle:SetTitle(text)
		self.Title = tostring(text or "")
		title.Text = self.Title
		return self
	end

	function handle:Destroy()
		if root.Parent then
			root:Destroy()
		end
	end
	copyButton.Instance.Activated:Connect(function()
		if handle:Copy() then
			Haptic.Click()
			copyButton:SetIcon("lucide:check")
			copyButton:SetColor("Success", "Success")
			task.delay(1.3, function()
				if copyButton.Instance and copyButton.Instance.Parent then
					copyButton:SetIcon("lucide:copy")
					copyButton:SetColor("TextSecondary", "Text")
				end
			end)
		end
	end)
	clearButton.Instance.Activated:Connect(function()
		Haptic.Click()
		handle:Clear()
	end)
	handle:Set(props.Text or "")
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Display.Viewport(ctx, props)
	props = props or {}
	local window = ctx.Window
	local root = Primitives.Create("Frame", {
		Name = "ViewportCard",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 16)
	Theme:Bind(root, "BackgroundColor3", "Card")
	Primitives.Stroke(root, "CardBorder", 1, 0)
	Primitives.Create("UIPadding", {
		Parent = root,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = root,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	local viewport = Primitives.Create("ViewportFrame", {
		Name = "Viewport",
		Parent = root,
		Size = UDim2.new(1, 0, 0, props.Height or 170),
		BackgroundColor3 = Color3.fromRGB(10, 12, 20),
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		LayoutOrder = 1,
	})
	Primitives.Corner(viewport, 12)
	pcall(function()
		viewport.Ambient = Color3.fromRGB(170, 175, 195)
		viewport.LightColor = Color3.fromRGB(255, 250, 240)
		viewport.LightDirection = Vector3.new(-0.4, -0.8, -0.6)
	end)
	local camera = Instance.new("Camera")
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	local placeholder = Primitives.Create("TextLabel", {
		Name = "Placeholder",
		Parent = viewport,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Text = "No preview object",
		TextSize = 13,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = 0.45,
		ZIndex = 3,
	})
	local handle = {
		Kind = "Viewport",
		Instance = root,
		ViewportFrame = viewport,
		Camera = camera,
		Window = window,
		Height = props.Height or 170,
		Interactive = props.Interactive == true,
		Object = props.Object,
		Yaw = 0.65,
		Pitch = 0.32,
		Center = Vector3.new(0, 0, 0),
		Distance = 6,
	}
	local world = nil
	local function UpdateCamera()
		local direction = Vector3.new(
			math.sin(handle.Yaw) * math.cos(handle.Pitch),
			math.sin(handle.Pitch),
			math.cos(handle.Yaw) * math.cos(handle.Pitch)
		)
		camera.CFrame = CFrame.lookAt(handle.Center + direction * handle.Distance, handle.Center)
	end
	function handle:SetObject(object)
		self.Object = object
		if world then
			world:Destroy()
			world = nil
		end
		if not object then
			placeholder.Visible = true
			return self
		end
		local ok, created = pcall(function()
			local model = Instance.new("WorldModel")
			model.Parent = viewport
			local clone = object:Clone()
			clone.Parent = model
			return model, clone
		end)
		if not ok or not created then
			placeholder.Visible = true
			return self
		end
		world = created
		placeholder.Visible = false
		local okBox, cf, size = pcall(function()
			return world:GetBoundingBox()
		end)
		if okBox and cf and size then
			self.Center = cf.Position
			local radius = math.max(size.X, size.Y, size.Z, 0.5)
			self.Distance = radius * 2.1 + 2
		end
		UpdateCamera()
		return self
	end
	function handle:Focus()
		UpdateCamera()
		return self
	end
	function handle:SetHeight(height)
		self.Height = tonumber(height) or self.Height
		viewport.Size = UDim2.new(1, 0, 0, self.Height)
		return self
	end
	local drag
	function handle:Destroy()
		if drag then
			drag.Disconnect()
		end
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	drag = Pointer.Bind({
		Target = viewport,
		CanStart = function()
			return handle.Interactive
		end,
		Start = function(_, cursor)
			handle._LastCursor = cursor
		end,
		Move = function(cursor)
			if not handle._LastCursor then
				return
			end
			local delta = cursor - handle._LastCursor
			handle._LastCursor = cursor
			handle.Yaw -= delta.X * 0.012
			handle.Pitch = Util.Clamp(handle.Pitch + delta.Y * 0.012, -1.25, 1.25)
			UpdateCamera()
		end,
		End = function()
			handle._LastCursor = nil
		end,
	})
	if window then
		window:_Track({
			Disconnect = function()
				drag.Disconnect()
			end,
		})
	end
	handle:SetObject(props.Object)
	UpdateCamera()
	AttachVisibility(handle, root)
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

return Display
