local Anim = require("../core/Anim")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Base = require("./Base")

local Input = {}
Input.__index = Input

function Input.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Input)
	local initial = tostring(props.Value or props.CurrentValue or "")
	Base.Init(self, ctx, "Input", props, initial, "Input")
	self.IconColor = props.IconColor or "Accent"
	self.Numeric = props.Numeric == true or props.Number == true or props.Min ~= nil or props.Max ~= nil
	self.Min = props.Min
	self.Max = props.Max
	self.MaxLength = props.MaxLength
	self.Pattern = props.Pattern
	self.Validate = props.Validate
	self.Placeholder = props.Placeholder or ""
	self.MultiLine = props.MultiLine == true
	self.ClearOnFocus = props.ClearOnFocus == true
	self.Password = props.Password == true
	self.ShowPassword = false
	self.Focused = false
	self.HasError = false

	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Body = true,
		BodyVisible = false,
	})
	card.Body.Visible = true
	Primitives.Create("UIListLayout", {
		Parent = card.Body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})
	local fieldHeight = self.MultiLine and 84 or 42
	local field = Primitives.Create("Frame", {
		Name = "Field",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, fieldHeight),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ClipsDescendants = false,
	})
	Primitives.Corner(field, 12)
	Theme:Bind(field, "BackgroundColor3", "Field")
	local stroke = Primitives.Stroke(field, "FieldBorder", 1, 0)
	local fieldScale = Primitives.Create("UIScale", {
		Parent = field,
		Scale = 1,
	})
	local textOffset = 13
	if props.InputIcon then
		local leading = Icon.Create({
			Parent = field,
			Icon = props.InputIcon,
			Size = 16,
			Color = "TextMuted",
			Name = "LeadingIcon",
		})
		leading.Instance.AnchorPoint = Vector2.new(0, 0.5)
		leading.Instance.Position = UDim2.new(0, 13, 0.5, 0)
		leading.Instance.ZIndex = 3
		textOffset = 38
		self.LeadingIcon = leading
	end
	local rightReserve = 13
	if self.Password and not self.MultiLine then
		rightReserve = 38
	end
	local textBox = Primitives.Create("TextBox", {
		Name = "TextBox",
		Parent = field,
		Size = UDim2.new(1, -textOffset - rightReserve, 1, self.MultiLine and -16 or 0),
		Position = UDim2.new(0, textOffset, 0, self.MultiLine and 8 or 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = (self.Password and not self.ShowPassword) and string.rep("•", #initial) or initial,
		PlaceholderText = self.Placeholder,
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 14,
		FontFace = Fonts.Get("Medium"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = self.MultiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
		TextWrapped = self.MultiLine,
		MultiLine = self.MultiLine,
		ClearTextOnFocus = self.ClearOnFocus,
		TextEditable = self.Enabled,
		ClipsDescendants = true,
		ZIndex = 3,
	})
	Theme:Bind(textBox, "TextColor3", "Text")
	Theme:Bind(textBox, "PlaceholderColor3", "Placeholder")
	self.Field = field
	self.Stroke = stroke
	self.FieldScale = fieldScale
	self.TextBox = textBox

	local function DisplayText(raw)
		if self.Password and not self.ShowPassword and not self.Focused then
			return string.rep("•", utf8.len(raw) or #raw)
		end
		return raw
	end

	if self.Password and not self.MultiLine then
		local eyeButton = Primitives.IconButton({
			Parent = field,
			Icon = "lucide:eye-off",
			Size = 26,
			IconSize = 14,
			Fill = "White",
			FillExtra = 1,
			Stroke = "White",
			StrokeExtra = 1,
			Color = "TextMuted",
			HoverFill = "CardHover",
			HoverColor = "Text",
			Name = "TogglePassword",
			ZIndex = 5,
			OnClick = function(btn)
				self.ShowPassword = not self.ShowPassword
				btn:SetIcon(self.ShowPassword and "lucide:eye" or "lucide:eye-off")
				textBox.Text = DisplayText(self.Value)
			end,
		})
		eyeButton.Instance.AnchorPoint = Vector2.new(1, 0.5)
		eyeButton.Instance.Position = UDim2.new(1, -7, 0.5, 0)
		self.PasswordButton = eyeButton
	end

	local errorLabel = Primitives.Create("TextLabel", {
		Name = "Error",
		Parent = card.Body,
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
		LayoutOrder = 2,
	})
	Theme:Bind(errorLabel, "TextColor3", "Danger")
	self.ErrorLabel = errorLabel

	local function ApplyStroke()
		local token = "FieldBorder"
		local thickness = 1
		local extra = 0
		if self.HasError then
			token = "Danger"
			thickness = 1.6
		elseif self.Focused then
			token = "FieldFocus"
			thickness = 1.6
		end
		if not self.Enabled then
			extra = 0.25
		end
		local resolved = Theme:Get(token)
		Anim.Tween(stroke, 0.16, {
			Color = resolved.Color,
			Transparency = math.clamp(resolved.Transparency + extra, 0, 1),
			Thickness = thickness,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end

	function self:_ShowError(message)
		if message == nil or message == "" then
			self.HasError = false
			errorLabel.Visible = false
			errorLabel.Text = ""
			ApplyStroke()
			return
		end
		self.HasError = true
		errorLabel.Text = tostring(message)
		errorLabel.Visible = true
		ApplyStroke()
	end

	function self:_Validate(text)
		text = tostring(text or "")
		if self.Numeric then
			local number = tonumber(Util.Trim(text))
			if not number or not Util.IsFinite(number) then
				return nil, "Enter a valid number."
			end
			if Util.IsFinite(self.Min) and number < self.Min then
				return nil, "Minimum value is " .. tostring(self.Min) .. "."
			end
			if Util.IsFinite(self.Max) and number > self.Max then
				return nil, "Maximum value is " .. tostring(self.Max) .. "."
			end
			text = Util.TrimNumber(number, 6)
		end
		if Util.IsFinite(self.MaxLength) and self.MaxLength > 0 then
			local length = utf8.len(text)
			if not length or length > self.MaxLength then
				return nil, "Maximum length is " .. tostring(self.MaxLength) .. " characters."
			end
		end
		if typeof(self.Pattern) == "string" and self.Pattern ~= "" then
			local ok, matched = pcall(string.match, text, self.Pattern)
			if not ok or not matched then
				return nil, "Invalid format."
			end
		end
		if typeof(self.Validate) == "function" then
			local ok, accepted, reason = pcall(self.Validate, text)
			if not ok then
				return nil, "Validation failed."
			end
			if accepted ~= true then
				return nil, typeof(reason) == "string" and reason ~= "" and reason or "Invalid value."
			end
		end
		return text, nil
	end

	function self:_FlashError()
		Haptic.Error()
		fieldScale.Scale = 0.975
		Anim.Tween(fieldScale, 0.3, {
			Scale = 1,
		}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end

	function self:_Commit(text, enterPressed)
		local valid, reason = self:_Validate(text)
		if not valid then
			self:_ShowError(reason)
			textBox.Text = DisplayText(self.Value)
			self:_FlashError()
			return false, reason
		end
		self:_ShowError(nil)
		local changed = valid ~= self.Value
		self.Value = valid
		self.value = valid
		textBox.Text = DisplayText(valid)
		if changed then
			Haptic.Click()
			Base.Notify(self, false, enterPressed == true)
		end
		return true, nil
	end

	function self:Set(value, silent)
		local valid, reason = self:_Validate(value)
		if not valid then
			if not silent then
				self:_ShowError(reason)
				self:_FlashError()
			end
			return false, reason
		end
		self:_ShowError(nil)
		local changed = valid ~= self.Value
		self.Value = valid
		self.value = valid
		textBox.Text = DisplayText(valid)
		if changed or not silent then
			Base.Notify(self, silent, false)
		end
		return true, nil
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		return self.Value
	end

	function self:Deserialize(value)
		return tostring(value or "")
	end

	function self:OnEnabledChanged(enabled)
		textBox.TextEditable = enabled
		textBox.Active = enabled
		ApplyStroke()
	end

	function self:Destroy()
		Base.Destroy(self)
	end

	textBox.Focused:Connect(function()
		if not self.Enabled then
			return
		end
		self.Focused = true
		if self.Password and not self.ShowPassword then
			textBox.Text = self.Value
		end
		ApplyStroke()
		if self.HasError then
			self:_ShowError(nil)
		end
	end)
	textBox.FocusLost:Connect(function(enterPressed)
		self.Focused = false
		if not self.Enabled then
			ApplyStroke()
			return
		end
		self:_Commit(textBox.Text, enterPressed == true)
		ApplyStroke()
	end)
	self:_ShowError(nil)
	ApplyStroke()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Input
