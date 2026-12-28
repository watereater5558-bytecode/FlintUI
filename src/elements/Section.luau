local Anim = require("../core/Anim")
local Capabilities = require("../core/Capabilities")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Signal = require("../core/Signal")
local Theme = require("../core/Theme")

local Section = {}
Section.__index = Section

function Section.new(ctx, props)
	props = props or {}
	local window = ctx.Window
	local tab = ctx.Tab
	local self = setmetatable({
		Kind = "Section",
		Title = props.Title or props.Name or "Section",
		Icon = props.Icon,
		Collapsible = props.Collapsible == true or props.Collapsed == true,
		Collapsed = props.Collapsed == true,
		DefaultValue = props.Collapsed == true,
		Window = window,
		Tab = tab,
		Host = ctx.Host or tab,
		OnChanged = Signal.new("SectionChanged"),
		_UserVisible = true,
		_SectionHidden = false,
	}, Section)
	self.Value = self.Collapsed
	self.value = self.Collapsed
	local initialCollapsed = self.Collapsed
	self.Flag = window:_ResolveFlag(props, self.Title, props.Flag, props.Save)

	local root = Primitives.Create("Frame", {
		Name = "Section_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	self.Instance = root

	local header = Primitives.Create(self.Collapsible and "TextButton" or "Frame", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Active = self.Collapsible,
	})
	self.Header = header
	Primitives.Create("UIPadding", {
		Parent = header,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
	})
	Primitives.Create("UIListLayout", {
		Parent = header,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	if self.Icon then
		local icon = Icon.Create({
			Parent = header,
			Icon = self.Icon,
			Size = 14,
			Color = "TextMuted",
			LayoutOrder = 1,
			Name = "SectionIcon",
		})
		self.IconHandle = icon
	end
	local label = Primitives.Create("TextLabel", {
		Name = "Label",
		Parent = header,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = string.upper(self.Title),
		TextSize = 11,
		FontFace = Fonts.Get("SemiBold"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
	})
	Theme:Bind(label, "TextColor3", "TextMuted")
	self.Label = label
	if self.Collapsible then
		if Capabilities.UIFlexItem then
			local spacer = Primitives.Create("Frame", {
				Name = "Spacer",
				Parent = header,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 1, 0),
				LayoutOrder = 3,
			})
			Primitives.Create("UIFlexItem", {
				Parent = spacer,
				FlexMode = Enum.UIFlexMode.Fill,
			})
		end
		local chevron = Icon.Create({
			Parent = header,
			Icon = "lucide:chevron-down",
			Size = 14,
			Color = "TextMuted",
			LayoutOrder = 4,
			Name = "Chevron",
		})
		chevron.Instance.Rotation = initialCollapsed and 0 or 180
		self.Chevron = chevron
		header.Activated:Connect(function()
			self:Toggle()
		end)
	end
	self:SetCollapsed(initialCollapsed, true, true)
	if self.Collapsible and self.Flag then
		window:_RegisterControl(self, self.Flag)
	end
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return self
end

function Section:SetCollapsed(collapsed, silent, skipRefresh)
	collapsed = collapsed == true
	if self.Collapsed == collapsed and skipRefresh ~= true then
		return self
	end
	self.Collapsed = collapsed
	self.Value = collapsed
	self.value = collapsed
	if self.Chevron then
		Anim.Tween(self.Chevron.Instance, 0.24, {
			Rotation = collapsed and 0 or 180,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
	if not skipRefresh then
		local host = self.Host or self.Tab
		if host and host._RefreshVisibility then
			host:_RefreshVisibility()
		end
	end
	if not silent then
		Haptic.Click()
		self.OnChanged:Fire(collapsed)
		self.Window:_Persist(self)
	end
	return self
end

function Section:Open()
	return self:SetCollapsed(false)
end

function Section:Close()
	return self:SetCollapsed(true)
end

function Section:Toggle()
	return self:SetCollapsed(not self.Collapsed)
end

function Section:IsCollapsed()
	return self.Collapsed
end

function Section:Set(value, silent)
	return self:SetCollapsed(value == true, silent)
end

function Section:Reset()
	return self:SetCollapsed(self.DefaultValue == true, true)
end

function Section:Serialize()
	return self.Collapsed
end

function Section:Deserialize(value)
	return value == true
end

function Section:SetEnabled(enabled)
	self.Collapsible = enabled == true
	return self
end

function Section:SetVisible(visible)
	self._UserVisible = visible ~= false
	self.Instance.Visible = self._UserVisible
	return self
end

function Section:SetSectionHidden(hidden)
	self._SectionHidden = hidden == true
	self.Instance.Visible = self._UserVisible and not self._SectionHidden
	return self
end

function Section:SetTitle(title)
	self.Title = tostring(title)
	self.Label.Text = string.upper(self.Title)
	return self
end

function Section:SetDescription() end
function Section:SetIcon(icon)
	self.Icon = icon
	if self.IconHandle then
		self.IconHandle:Set(icon)
	elseif icon ~= nil and icon ~= "" then
		self.IconHandle = Icon.Create({
			Parent = self.Header,
			Icon = icon,
			Size = 14,
			Color = "TextMuted",
			LayoutOrder = 1,
			Name = "SectionIcon",
		})
	end
	return self
end

function Section:Destroy()
	self._Destroyed = true
	self.OnChanged:DisconnectAll()
	if self.Window and self.Flag and self.Window._Registry[self.Flag] == self then
		self.Window._Registry[self.Flag] = nil
	end
	if self.Instance then
		Theme:Cleanup(self.Instance)
		if self.Instance.Parent then
			self.Instance:Destroy()
		end
	end
end

return Section
