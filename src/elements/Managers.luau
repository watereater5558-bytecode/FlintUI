local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Containers = require("./Containers")

local Managers = {}

function Managers.SearchBar(ctx, props)
	props = props or {}
	local window = ctx.Window
	local host = ctx.Host or ctx.Tab
	local filterSiblings = props.Filter ~= false

	local root = Primitives.Create("Frame", {
		Name = "SearchBar",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = ctx.Order,
	})
	Primitives.Corner(root, 12)
	Theme:Bind(root, "BackgroundColor3", "Field")
	local stroke = Primitives.Stroke(root, "FieldBorder", 1, 0)

	local searchIcon = Icon.Create({
		Parent = root,
		Icon = props.Icon or "lucide:search",
		Size = 15,
		Color = "TextMuted",
		Name = "Icon",
	})
	searchIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
	searchIcon.Instance.Position = UDim2.new(0, 12, 0.5, 0)

	local textBox = Primitives.Create("TextBox", {
		Name = "SearchBox",
		Parent = root,
		Size = UDim2.new(1, -68, 1, 0),
		Position = UDim2.new(0, 34, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = props.Placeholder or "Filter elements...",
		PlaceholderColor3 = Color3.new(1, 1, 1),
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 13,
		FontFace = Fonts.Get("Medium"),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
	})
	Theme:Bind(textBox, "TextColor3", "Text")
	Theme:Bind(textBox, "PlaceholderColor3", "Placeholder")

	local clearBtn = Primitives.IconButton({
		Parent = root,
		Icon = "lucide:x",
		Size = 22,
		IconSize = 12,
		Fill = "White",
		FillExtra = 1,
		Stroke = "White",
		StrokeExtra = 1,
		Color = "TextMuted",
		HoverFill = "CardHover",
		HoverColor = "Text",
		Name = "Clear",
	})
	clearBtn.Instance.AnchorPoint = Vector2.new(1, 0.5)
	clearBtn.Instance.Position = UDim2.new(1, -8, 0.5, 0)
	clearBtn.Instance.Visible = false

	local handle = {
		Kind = "SearchBar",
		Instance = root,
		TextBox = textBox,
		Window = window,
		Value = "",
		_UserVisible = true,
		_SectionHidden = false,
	}

	local function ApplyFilter(query)
		handle.Value = query
		clearBtn.Instance.Visible = query ~= ""
		local q = string.lower(Util.Trim(query))
		if filterSiblings and host and host.Elements then
			for _, element in host.Elements do
				if element ~= handle and element.Kind ~= "Section" and element.SetVisible then
					if q == "" then
						element:SetVisible(true)
					else
						local hay = string.lower(
							tostring(element.Title or "")
								.. " "
								.. tostring(element.Description or "")
								.. " "
								.. tostring(element.Kind or "")
						)
						element:SetVisible(string.find(hay, q, 1, true) ~= nil)
					end
				end
			end
		end
		local cb = props.OnChange or props.OnSearch or props.Callback
		if typeof(cb) == "function" then
			Util.SafeCall("SearchBar.OnChange", cb, query)
		end
	end

	textBox:GetPropertyChangedSignal("Text"):Connect(function()
		ApplyFilter(textBox.Text)
	end)
	textBox.Focused:Connect(function()
		Theme:Bind(stroke, "Color", "FieldFocus")
	end)
	textBox.FocusLost:Connect(function()
		Theme:Bind(stroke, "Color", "FieldBorder")
	end)
	clearBtn.Instance.Activated:Connect(function()
		Haptic.Click()
		textBox.Text = ""
		ApplyFilter("")
	end)

	function handle:Set(text)
		textBox.Text = tostring(text or "")
		return self
	end
	function handle:Get()
		return self.Value
	end
	function handle:Clear()
		return self:Set("")
	end
	function handle:ApplyVisible()
		root.Visible = self._UserVisible ~= false and not self._SectionHidden
	end
	function handle:SetVisible(v)
		self._UserVisible = v ~= false
		self:ApplyVisible()
		return self
	end
	function handle:SetSectionHidden(h)
		self._SectionHidden = h == true
		self:ApplyVisible()
		return self
	end
	function handle:SetEnabled(e)
		textBox.TextEditable = e ~= false
		return self
	end
	function handle:Destroy()
		Theme:Cleanup(root)
		if root.Parent then
			root:Destroy()
		end
	end
	if ctx.Parent then
		root.Parent = ctx.Parent
	end
	return handle
end

function Managers.ThemeManager(ctx, props)
	props = props or {}
	local group = Containers.Groupbox(ctx, {
		Title = props.Title or "Theme Manager",
		Icon = props.Icon or "lucide:palette",
		Badge = props.Badge,
		Collapsible = props.Collapsible,
		Collapsed = props.Collapsed,
	})
	group.Kind = "ThemeManager"

	local themeDropdown = group:CreateDropdown({
		Title = "Theme",
		Icon = "lucide:layers",
		Options = Theme:GetThemes(),
		Selected = Theme.Current,
		ForgetState = true,
		OnChange = function(value)
			if value and value ~= "" then
				Theme:SetTheme(value)
			end
		end,
	})

	local accentDropdown = group:CreateDropdown({
		Title = "Accent",
		Icon = "lucide:sparkles",
		Options = Theme:GetAccents(),
		Selected = Theme.AccentName or "Blue",
		ForgetState = true,
		OnChange = function(value)
			if value and value ~= "" then
				Theme:SetAccent(value)
			end
		end,
	})

	local hexInput = group:CreateInput({
		Title = "Custom Accent Hex",
		Placeholder = "#0A84FF",
		Value = "",
		Icon = "lucide:hash",
		ForgetState = true,
		OnChange = function(value)
			local trimmed = Util.Trim(value)
			if trimmed ~= "" then
				Theme:SetAccent(trimmed)
			end
		end,
	})

	group:CreateButton({
		Title = "Toggle Light / Dark",
		Icon = "lucide:sun-moon",
		Variant = "Secondary",
		OnClick = function()
			Theme:ToggleTheme()
		end,
	})

	local conn = Theme.OnChange:Connect(function(newTheme)
		if themeDropdown and themeDropdown.Set then
			themeDropdown:Set(newTheme, true)
		end
		if accentDropdown and accentDropdown.Set and Theme.AccentName then
			accentDropdown:Set(Theme.AccentName, true)
		end
	end)
	if ctx.Window then
		ctx.Window:_Track(conn)
	end

	local origDestroy = group.Destroy
	function group:Destroy()
		if conn then
			conn:Disconnect()
			conn = nil
		end
		origDestroy(self)
	end

	group.ThemeDropdown = themeDropdown
	group.AccentDropdown = accentDropdown
	group.HexInput = hexInput
	return group
end

function Managers.ConfigManager(ctx, props)
	props = props or {}
	local window = ctx.Window
	local group = Containers.Groupbox(ctx, {
		Title = props.Title or "Config Manager",
		Icon = props.Icon or "lucide:save",
		Badge = props.Badge,
		Collapsible = props.Collapsible,
		Collapsed = props.Collapsed,
	})
	group.Kind = "ConfigManager"

	local selectedProfile = ""
	local nameInput = group:CreateInput({
		Title = "Profile Name",
		Placeholder = "default",
		Value = "",
		Icon = "lucide:file-text",
		ForgetState = true,
	})

	local profilesDropdown = group:CreateDropdown({
		Title = "Saved Profiles",
		Icon = "lucide:folder",
		Options = window and window:ListConfigs() or {},
		Placeholder = "Select a profile",
		AllowNone = true,
		ForgetState = true,
		OnChange = function(value)
			selectedProfile = value or ""
		end,
	})

	local function RefreshProfiles()
		if window and profilesDropdown then
			profilesDropdown:Refresh(window:ListConfigs())
		end
	end

	local function ActiveName()
		local typed = Util.Trim(nameInput.Value or "")
		if typed ~= "" then
			return typed
		end
		if selectedProfile ~= "" then
			return selectedProfile
		end
		return nil
	end

	group:CreateButtonGroup({
		Actions = {
			{
				Title = "Save",
				Icon = "lucide:save",
				Style = "Primary",
				OnClick = function()
					if not window then
						return
					end
					local name = ActiveName()
					local ok, err = window:Save(name)
					RefreshProfiles()
					window:Notify({
						Title = ok and "Config Saved" or "Save Failed",
						Content = ok and ("Saved " .. (name or "default config") .. ".") or tostring(err),
						Variant = ok and "Success" or "Danger",
						Duration = 3,
					})
				end,
			},
			{
				Title = "Load",
				Icon = "lucide:download",
				Style = "Secondary",
				OnClick = function()
					if not window then
						return
					end
					local name = ActiveName()
					local ok, err = window:Load(name)
					window:Notify({
						Title = ok and "Config Loaded" or "Load Failed",
						Content = ok and ("Loaded " .. (name or "default config") .. ".") or tostring(err),
						Variant = ok and "Success" or "Warning",
						Duration = 3,
					})
				end,
			},
		},
	})

	group:CreateButtonGroup({
		Actions = {
			{
				Title = "Refresh",
				Icon = "lucide:refresh",
				Style = "Secondary",
				OnClick = function()
					RefreshProfiles()
				end,
			},
			{
				Title = "Delete",
				Icon = "lucide:trash",
				Style = "Danger",
				OnClick = function()
					if not window then
						return
					end
					local name = ActiveName()
					if not name then
						return
					end
					window:DeleteConfig(name)
					selectedProfile = ""
					RefreshProfiles()
					window:Notify({
						Title = "Config Deleted",
						Content = "Removed profile " .. name .. ".",
						Variant = "Info",
						Duration = 3,
					})
				end,
			},
			{
				Title = "Reset",
				Icon = "lucide:rotate-ccw",
				Style = "Ghost",
				OnClick = function()
					if window then
						window:Reset()
						window:Notify({
							Title = "Defaults Restored",
							Content = "All controls reset to default values.",
							Variant = "Info",
							Duration = 3,
						})
					end
				end,
			},
		},
	})

	if window and window.Config then
		group:CreateToggle({
			Title = "Auto Save",
			Icon = "lucide:zap",
			Value = window.Config.AutoSave == true,
			ForgetState = true,
			OnSwitch = function(enabled)
				window.Config.AutoSave = enabled
			end,
		})
	end

	group.NameInput = nameInput
	group.ProfilesDropdown = profilesDropdown
	group.Refresh = RefreshProfiles
	return group
end

return Managers
