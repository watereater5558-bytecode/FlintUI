local Haptic = require("../core/Haptic")
local Primitives = require("../ui/Primitives")
local Signal = require("../core/Signal")
local Theme = require("../core/Theme")
local Util = require("../core/Util")

local Base = {}
local inheritedMethods = {
	"SetEnabled",
	"Lock",
	"Unlock",
	"IsLocked",
	"Reset",
	"ApplyVisible",
	"SetVisible",
	"SetSectionHidden",
	"SetTitle",
	"SetDescription",
	"SetIcon",
	"SetTooltip",
	"Destroy",
}

function Base.Init(self, ctx, kind, props, defaultValue, fallbackTitle)
	for _, name in inheritedMethods do
		if self[name] == nil then
			self[name] = Base[name]
		end
	end
	props = props or {}
	self.Kind = kind
	self.Window = ctx.Window
	self.Tab = ctx.Tab
	self.Host = ctx.Host or ctx.Tab
	self._Parent = ctx.Parent
	self.Title = props.Title or props.Name or fallbackTitle or kind
	self.Description = props.Description or props.Content
	self.Icon = props.Icon
	self.TooltipText = props.Tooltip
	self.Enabled = props.Enabled ~= false and props.Locked ~= true and props.Locked ~= "true" and props.Disabled ~= true
	self.LockReason = typeof(props.Locked) == "string" and props.Locked or nil
	self._UserVisible = true
	self._SectionHidden = false
	self.OnChanged = Signal.new(kind .. "Changed")
	self.DefaultValue = defaultValue
	self.Value = defaultValue
	self.value = defaultValue
	self.Callback = props.OnChanged or props.Callback or props.OnChange or props.OnSwitch or props.OnToggle
	self.Flag = self.Window:_ResolveFlag(props, self.Title)
	return self
end

function Base.BuildCard(self, options)
	options = options or {}
	options.Parent = options.Parent or self._Parent
	options.Title = options.Title ~= nil and options.Title or self.Title
	options.Description = options.Description ~= nil and options.Description or self.Description
	options.Icon = options.Icon ~= nil and options.Icon or self.Icon
	local card = Primitives.Card(options)
	self.Card = card
	self.Instance = card.Instance
	self.HoverState = card.HoverState
	if self.TooltipText and self.Window and self.Window.AttachTooltip then
		self._TooltipBinding = self.Window:AttachTooltip(card.Instance, function()
			return self.TooltipText
		end)
	end
	return card
end

function Base.SetTooltip(self, text)
	self.TooltipText = text
	if
		text
		and text ~= ""
		and not self._TooltipBinding
		and self.Instance
		and self.Window
		and self.Window.AttachTooltip
	then
		self._TooltipBinding = self.Window:AttachTooltip(self.Instance, function()
			return self.TooltipText
		end)
	elseif (text == nil or text == "") and self._TooltipBinding then
		self._TooltipBinding.Disconnect()
		self._TooltipBinding = nil
	end
	return self
end

function Base.Notify(self, silent, ...)
	self.value = self.Value
	self.OnChanged:Fire(self.Value, ...)
	if not silent then
		if self.Callback then
			Util.SafeCall(self.Kind .. ".Callback", self.Callback, self.Value, ...)
		end
		if self.Window then
			self.Window:_Persist(self)
		end
	end
end

function Base.Dim(self, dim)
	if not self.Card then
		return
	end
	Primitives.SetDim(self.Card.Title, dim, 0)
	Primitives.SetDim(self.Card.Description, dim, Theme:Get("TextSecondary").Transparency)
	if self.Card.Icon then
		self.Card.Icon:SetColor(dim and "TextMuted" or (self.IconColor or "Accent"))
	end
end

function Base.SetEnabled(self, enabled, reason)
	enabled = enabled == true
	if self.Enabled == enabled and self.LockReason == reason then
		return self
	end
	self.Enabled = enabled
	self.Locked = not enabled
	self.LockReason = reason
	if self.HoverState then
		self.HoverState.disabled = not enabled
		if not enabled and self.HoverState.ApplyHover then
			self.HoverState.ApplyHover(false, true)
		end
	end
	if self.Instance then
		self.Instance.Active = enabled
	end
	Base.Dim(self, not enabled)
	if self.OnEnabledChanged then
		self:OnEnabledChanged(enabled)
	end
	return self
end

function Base.Lock(self, reason)
	return self:SetEnabled(false, reason or "Locked")
end

function Base.Unlock(self)
	return self:SetEnabled(true, nil)
end

function Base.IsLocked(self)
	return not self.Enabled
end

function Base.Reset(self)
	if self.Deserialize and typeof(self.DefaultValue) == "table" then
		self:Set(Util.DeepCopy(self.DefaultValue), true)
	else
		self:Set(self.DefaultValue, true)
	end
	return self
end

function Base.OnChangedConnect(self, callback)
	return self.OnChanged:Connect(callback)
end

function Base.ApplyVisible(self)
	if not self.Instance then
		return
	end
	self.Instance.Visible = self._UserVisible ~= false and not self._SectionHidden
end

function Base.SetVisible(self, visible)
	self._UserVisible = visible ~= false
	Base.ApplyVisible(self)
	return self
end

function Base.SetSectionHidden(self, hidden)
	self._SectionHidden = hidden == true
	Base.ApplyVisible(self)
end

function Base.SetTitle(self, title)
	self.Title = tostring(title)
	if self.Card and self.Card.Title then
		self.Card.Title.Text = self.Title
	end
	return self
end

function Base.SetDescription(self, description)
	self.Description = description
	local text = description ~= nil and tostring(description) or ""
	if self.Card and self.Card.Description then
		self.Card.Description.Text = text
		self.Card.Description.Visible = text ~= ""
	elseif self.Card and self.Card.TitleBlock and text ~= "" then
		local desc = Primitives.Create("TextLabel", {
			Name = "Description",
			Parent = self.Card.TitleBlock,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = text,
			TextSize = 12,
			FontFace = require("../core/Fonts").Get("Regular"),
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			LayoutOrder = 2,
			ZIndex = 2,
		})
		Theme:Bind(desc, "TextColor3", "TextSecondary")
		self.Card.Description = desc
	end
	return self
end

function Base.SetIcon(self, icon)
	self.Icon = icon
	if self.Card and self.Card.Icon then
		self.Card.Icon:Set(icon)
	end
	return self
end

function Base.Destroy(self)
	self._Destroyed = true
	if self._TooltipBinding then
		self._TooltipBinding.Disconnect()
		self._TooltipBinding = nil
	end
	if self.OnChanged then
		self.OnChanged:DisconnectAll()
	end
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

function Base.Register(self)
	if self.Window then
		self.Window:_RegisterControl(self, self.Flag)
	end
	return self
end

function Base.Click()
	Haptic.Click()
end

return Base
