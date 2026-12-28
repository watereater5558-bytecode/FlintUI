local Anim = require("../core/Anim")
local Fonts = require("../core/Fonts")
local Haptic = require("../core/Haptic")
local Icon = require("../core/Icon")
local Primitives = require("../ui/Primitives")
local Theme = require("../core/Theme")
local Util = require("../core/Util")
local Base = require("./Base")

local Dropdown = {}
Dropdown.__index = Dropdown

local ROW_HEIGHT = 34
local ROW_GAP = 3
local LIST_PADDING = 4

local function NormalizeOptions(options)
	local result = {}
	if typeof(options) ~= "table" then
		return result
	end
	for _, option in options do
		if typeof(option) == "string" then
			result[#result + 1] = {
				Value = option,
				Title = option,
			}
		elseif typeof(option) == "table" then
			local value = option.Value
			if value == nil then
				value = option.Title or option.Name or option[1]
			end
			if value ~= nil then
				value = tostring(value)
				result[#result + 1] = {
					Value = value,
					Title = tostring(option.Title or option.Name or value),
					Icon = option.Icon,
					Description = option.Description,
				}
			end
		end
	end
	return result
end

local function CopySelection(value, multi)
	if multi then
		local result = {}
		local seen = {}
		if typeof(value) == "table" then
			for _, item in value do
				local text = tostring(item)
				if not seen[text] then
					seen[text] = true
					result[#result + 1] = text
				end
			end
		elseif value ~= nil and value ~= "" then
			result[1] = tostring(value)
		end
		return result
	end
	if typeof(value) == "table" then
		value = value[1]
	end
	if value == nil then
		return ""
	end
	return tostring(value)
end

function Dropdown.new(ctx, props)
	props = props or {}
	local self = setmetatable({}, Dropdown)
	local multi = props.Multi == true or props.MultiSelect == true or props.IsMulti == true
	local options = NormalizeOptions(props.Options or {})
	local initial = CopySelection(props.Selected ~= nil and props.Selected or props.Value, multi)
	Base.Init(self, ctx, "Dropdown", props, initial, "Dropdown")
	self.IconColor = props.IconColor or "Accent"
	self.Multi = multi
	self.AllowNone = props.AllowNone == true or multi
	self.Options = options
	self.Placeholder = props.Placeholder or "Select an option"
	self._IsOpen = false
	self.MaxVisible = math.max(1, math.floor(props.MaxVisible or 5))
	self.Searchable = props.Searchable == true
		or props.IsSearchBar == true
		or (#options > 6 and props.Searchable ~= false)
	self.SearchText = ""
	self._Rows = {}

	local card = Base.BuildCard(self, {
		Title = self.Title,
		Description = self.Description,
		Icon = self.Icon,
		LayoutOrder = ctx.Order,
		Body = true,
		BodyVisible = true,
	})
	card.Body.Visible = true
	Primitives.Create("UIListLayout", {
		Parent = card.Body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 6),
	})

	local trigger = Primitives.Create("TextButton", {
		Name = "Trigger",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 1,
		ZIndex = 3,
	})
	Primitives.Corner(trigger, 12)
	Theme:Bind(trigger, "BackgroundColor3", "Field")
	local triggerStroke = Primitives.Stroke(trigger, "FieldBorder", 1, 0)
	local selectedLabel = Primitives.Create("TextLabel", {
		Name = "Selected",
		Parent = trigger,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -52, 1, 0),
		Position = UDim2.new(0, 14, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = self.Placeholder,
		TextSize = 14,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	})
	Theme:Bind(selectedLabel, "TextColor3", "Placeholder")
	local chevron = Icon.Create({
		Parent = trigger,
		Icon = "lucide:chevron-down",
		Size = 16,
		Color = "TextMuted",
		Name = "Chevron",
	})
	chevron.Instance.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Instance.Position = UDim2.new(1, -14, 0.5, 0)
	chevron.Instance.ZIndex = 5
	self.Trigger = trigger
	self.TriggerStroke = triggerStroke
	self.SelectedLabel = selectedLabel
	self.Chevron = chevron

	local menu = Primitives.Create("Frame", {
		Name = "Menu",
		Parent = card.Body,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		LayoutOrder = 2,
		ZIndex = 6,
	})
	Primitives.Corner(menu, 12)
	Theme:Bind(menu, "BackgroundColor3", "Menu")
	Primitives.Stroke(menu, "MenuBorder", 1, 0)
	local menuScale = Primitives.Create("UIScale", {
		Parent = menu,
		Scale = 1,
	})
	Primitives.Create("UIPadding", {
		Parent = menu,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	})
	Primitives.Create("UIListLayout", {
		Parent = menu,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 6),
	})
	self.Menu = menu
	self.MenuScale = menuScale

	local searchWrap = nil
	local searchBox = nil
	local function EnsureSearch()
		if searchWrap then
			return
		end
		searchWrap = Primitives.Create("Frame", {
			Name = "Search",
			Parent = menu,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 7,
		})
		Primitives.Corner(searchWrap, 9)
		Theme:Bind(searchWrap, "BackgroundColor3", "Field")
		Primitives.Stroke(searchWrap, "FieldBorder", 1, 0)
		local searchIcon = Icon.Create({
			Parent = searchWrap,
			Icon = "lucide:search",
			Size = 14,
			Color = "TextMuted",
			Name = "SearchIcon",
		})
		searchIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
		searchIcon.Instance.Position = UDim2.new(0, 10, 0.5, 0)
		searchIcon.Instance.ZIndex = 8
		searchBox = Primitives.Create("TextBox", {
			Name = "SearchBox",
			Parent = searchWrap,
			Size = UDim2.new(1, -38, 1, 0),
			Position = UDim2.new(0, 30, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			PlaceholderText = "Search options...",
			PlaceholderColor3 = Color3.new(1, 1, 1),
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 12,
			FontFace = Fonts.Get("Medium"),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ClearTextOnFocus = false,
			ZIndex = 8,
		})
		Theme:Bind(searchBox, "TextColor3", "Text")
		Theme:Bind(searchBox, "PlaceholderColor3", "Placeholder")
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			self.SearchText = searchBox.Text
			if self._IsOpen then
				self:_RebuildRows(true)
			end
		end)
		self.SearchWrap = searchWrap
		self.SearchBox = searchBox
	end
	if self.Searchable then
		EnsureSearch()
	end
	self.SearchWrap = searchWrap
	self.SearchBox = searchBox

	local list = Primitives.Create("ScrollingFrame", {
		Name = "Options",
		Parent = menu,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT + LIST_PADDING),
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
		ZIndex = 7,
	})
	Primitives.Create("UIListLayout", {
		Parent = list,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, ROW_GAP),
	})
	Primitives.Create("UIPadding", {
		Parent = list,
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 4),
	})
	self.List = list

	local function IsSelected(value)
		if self.Multi then
			return table.find(self.Value, value) ~= nil
		end
		return self.Value == value
	end

	local function FindOption(value)
		for _, option in self.Options do
			if option.Value == value then
				return option
			end
		end
		return nil
	end

	function self:_FilteredOptions()
		local query = string.lower(Util.Trim(self.SearchText))
		if query == "" then
			return self.Options
		end
		local filtered = {}
		for _, option in self.Options do
			if
				string.find(string.lower(option.Title), query, 1, true)
				or string.find(string.lower(option.Value), query, 1, true)
			then
				filtered[#filtered + 1] = option
			end
		end
		return filtered
	end

	function self:_Layout(rowsCount, animate)
		local contentHeight = rowsCount > 0 and (rowsCount * ROW_HEIGHT + (rowsCount - 1) * ROW_GAP + LIST_PADDING)
			or ROW_HEIGHT
		local maxHeight = self.MaxVisible * ROW_HEIGHT + (self.MaxVisible - 1) * ROW_GAP + LIST_PADDING
		local listHeight = math.min(contentHeight, maxHeight)
		local searchHeight = self.Searchable and 40 or 0
		local totalHeight = 12 + searchHeight + listHeight
		if animate then
			Anim.Tween(menu, 0.18, {
				Size = UDim2.new(1, 0, 0, totalHeight),
			}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			menu.Size = UDim2.new(1, 0, 0, totalHeight)
		end
		list.Size = UDim2.new(1, 0, 0, listHeight)
	end

	function self:_RefreshDisplay()
		local titles = {}
		if self.Multi then
			for _, value in self.Value do
				local option = FindOption(value)
				titles[#titles + 1] = option and option.Title or value
			end
		elseif self.Value ~= "" then
			local option = FindOption(self.Value)
			titles[1] = option and option.Title or self.Value
		end
		if #titles == 0 then
			selectedLabel.Text = self.Placeholder
			Theme:Bind(selectedLabel, "TextColor3", "Placeholder")
		elseif self.Multi and #titles > 2 then
			selectedLabel.Text = titles[1] .. ", " .. titles[2] .. " +" .. tostring(#titles - 2)
			Theme:Bind(selectedLabel, "TextColor3", "Text")
		else
			selectedLabel.Text = table.concat(titles, ", ")
			Theme:Bind(selectedLabel, "TextColor3", "Text")
		end
	end

	function self:_RebuildRows(animateHeight, preserveScroll)
		local prevScroll = preserveScroll and list.CanvasPosition or nil
		for _, child in list:GetChildren() do
			if child:IsA("GuiObject") then
				Theme:Cleanup(child)
				child:Destroy()
			end
		end
		table.clear(self._Rows)
		local filtered = self:_FilteredOptions()
		if #filtered == 0 then
			local empty = Primitives.Create("TextLabel", {
				Name = "Empty",
				Parent = list,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, -6, 0, ROW_HEIGHT),
				Text = "No options found",
				TextSize = 12,
				FontFace = Fonts.Get("Medium"),
				TextColor3 = Color3.new(1, 1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				LayoutOrder = 1,
			})
			Theme:Bind(empty, "TextColor3", "TextMuted")
			self:_Layout(0, animateHeight)
			return
		end
		for index, option in filtered do
			local selected = IsSelected(option.Value)
			local hasDesc = option.Description ~= nil and option.Description ~= ""
			local rowHeight = hasDesc and (ROW_HEIGHT + 12) or ROW_HEIGHT
			local row = Primitives.Create("TextButton", {
				Name = "Option_" .. option.Value,
				Parent = list,
				Size = UDim2.new(1, 0, 0, rowHeight),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = index,
				ZIndex = 8,
			})
			Primitives.Corner(row, 9)
			if selected then
				Theme:Bind(row, "BackgroundColor3", "AccentSoft")
			end
			local leftOffset = 10
			if option.Icon then
				local optionIcon = Icon.Create({
					Parent = row,
					Icon = option.Icon,
					Size = 16,
					Color = selected and "Accent" or "TextSecondary",
					Name = "Icon",
				})
				optionIcon.Instance.AnchorPoint = Vector2.new(0, 0.5)
				optionIcon.Instance.Position = UDim2.new(0, 10, 0.5, 0)
				optionIcon.Instance.ZIndex = 10
				leftOffset = 32
			end
			if hasDesc then
				local title = Primitives.Create("TextLabel", {
					Name = "Title",
					Parent = row,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, -leftOffset - 34, 0, 18),
					Position = UDim2.new(0, leftOffset, 0, 6),
					Text = option.Title,
					TextSize = 13,
					FontFace = Fonts.Get("Medium"),
					TextColor3 = Color3.new(1, 1, 1),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 10,
				})
				Theme:Bind(title, "TextColor3", selected and "Accent" or "Text")
				local desc = Primitives.Create("TextLabel", {
					Name = "Description",
					Parent = row,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, -leftOffset - 34, 0, 14),
					Position = UDim2.new(0, leftOffset, 0, 24),
					Text = tostring(option.Description),
					TextSize = 11,
					FontFace = Fonts.Get("Regular"),
					TextColor3 = Color3.new(1, 1, 1),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 10,
				})
				Theme:Bind(desc, "TextColor3", "TextMuted")
			else
				local title = Primitives.Create("TextLabel", {
					Name = "Title",
					Parent = row,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, -leftOffset - 34, 1, 0),
					Position = UDim2.new(0, leftOffset, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					Text = option.Title,
					TextSize = 13,
					FontFace = Fonts.Get("Medium"),
					TextColor3 = Color3.new(1, 1, 1),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 10,
				})
				Theme:Bind(title, "TextColor3", selected and "Accent" or "Text")
			end
			if selected then
				local check = Icon.Create({
					Parent = row,
					Icon = "lucide:check",
					Size = 15,
					Color = "Accent",
					Name = "Check",
				})
				check.Instance.AnchorPoint = Vector2.new(1, 0.5)
				check.Instance.Position = UDim2.new(1, -10, 0.5, 0)
				check.Instance.ZIndex = 10
			end
			row.MouseEnter:Connect(function()
				if selected then
					return
				end
				local fill = Theme:Get("CardHover")
				Anim.Tween(row, 0.12, {
					BackgroundColor3 = fill.Color,
					BackgroundTransparency = math.clamp(fill.Transparency + 0.02, 0, 1),
				})
			end)
			row.MouseLeave:Connect(function()
				if selected then
					return
				end
				local fill = Theme:Get("White")
				Anim.Tween(row, 0.12, {
					BackgroundColor3 = fill.Color,
					BackgroundTransparency = 1,
				})
			end)
			row.Activated:Connect(function()
				self:_Choose(option.Value)
			end)
			self._Rows[#self._Rows + 1] = row
		end
		self:_Layout(#filtered, animateHeight)
		if prevScroll then
			task.defer(function()
				if list.Parent then
					list.CanvasPosition = prevScroll
				end
			end)
		end
	end

	local function ApplyTriggerStroke(open)
		local token = open and "AccentBorder" or "FieldBorder"
		local resolved = Theme:Get(token)
		Anim.Tween(triggerStroke, 0.16, {
			Color = resolved.Color,
			Transparency = resolved.Transparency,
			Thickness = open and 1.5 or 1,
		})
	end

	function self:_OpenMenu()
		if not self.Enabled or self._IsOpen then
			return
		end
		if self.Window then
			self.Window:_CloseDropdowns(self)
		end
		self._IsOpen = true
		menu.Visible = true
		self.SearchText = ""
		if searchBox then
			searchBox.Text = ""
		end
		self:_RebuildRows(false)
		menuScale.Scale = 0.97
		Anim.Scale(menuScale, 1, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Anim.Tween(chevron.Instance, 0.2, {
			Rotation = 180,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		ApplyTriggerStroke(true)
		Haptic.Click()
	end

	function self:_CloseMenu()
		if not self._IsOpen then
			return
		end
		self._IsOpen = false
		menu.Visible = false
		self.SearchText = ""
		if searchBox then
			searchBox.Text = ""
		end
		Anim.Tween(chevron.Instance, 0.2, {
			Rotation = 0,
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		ApplyTriggerStroke(false)
	end
	self.OpenMenu = self._OpenMenu
	self.CloseMenu = self._CloseMenu

	function self:_Choose(value)
		if not self.Enabled then
			return
		end
		Haptic.Click()
		if self.Multi then
			local nextValue = table.clone(self.Value)
			local index = table.find(nextValue, value)
			if index then
				table.remove(nextValue, index)
			else
				nextValue[#nextValue + 1] = value
			end
			self.Value = nextValue
			self.value = nextValue
			self:_RefreshDisplay()
			self:_RebuildRows(true, true)
			Base.Notify(self, false)
		else
			local nextValue = value
			if self.AllowNone and self.Value == value then
				nextValue = ""
			end
			self:_CloseMenu()
			if nextValue ~= self.Value then
				self.Value = nextValue
				self.value = nextValue
				self:_RefreshDisplay()
				Base.Notify(self, false)
			end
		end
	end

	function self:Open()
		self:_OpenMenu()
		return self
	end

	function self:Close()
		self:_CloseMenu()
		return self
	end

	function self:Set(value, silent)
		if self.Multi then
			local nextValue = CopySelection(value, true)
			local pruned = {}
			for _, item in nextValue do
				if FindOption(item) then
					pruned[#pruned + 1] = item
				end
			end
			local changed = #pruned ~= #self.Value
			if not changed then
				for index, item in pruned do
					if self.Value[index] ~= item then
						changed = true
						break
					end
				end
			end
			self.Value = pruned
			self.value = pruned
			self:_RefreshDisplay()
			if self._IsOpen then
				self:_RebuildRows(true)
			end
			if changed or not silent then
				Base.Notify(self, silent)
			end
		else
			local nextValue = CopySelection(value, false)
			if nextValue ~= "" and not FindOption(nextValue) then
				nextValue = ""
			end
			local changed = nextValue ~= self.Value
			self.Value = nextValue
			self.value = nextValue
			self:_RefreshDisplay()
			if self._IsOpen then
				self:_RebuildRows(true)
			end
			if changed or not silent then
				Base.Notify(self, silent)
			end
		end
		return self
	end

	function self:Select(value, silent)
		return self:Set(value, silent)
	end

	function self:Refresh(options)
		self.Options = NormalizeOptions(options)
		local shouldSearch = props.Searchable == true
			or props.IsSearchBar == true
			or (#self.Options > 6 and props.Searchable ~= false)
		if shouldSearch then
			EnsureSearch()
		end
		self.Searchable = shouldSearch and searchWrap ~= nil
		if searchWrap then
			searchWrap.Visible = self.Searchable
		end
		if self.Multi then
			local pruned = {}
			for _, value in self.Value do
				if FindOption(value) then
					pruned[#pruned + 1] = value
				end
			end
			self.Value = pruned
			self.value = pruned
		elseif self.Value ~= "" and not FindOption(self.Value) then
			self.Value = ""
			self.value = ""
		end
		self:_RefreshDisplay()
		if self._IsOpen then
			self:_RebuildRows(true)
		end
		return self
	end

	function self:Clear(silent)
		if self.Multi then
			return self:Set({}, silent)
		end
		return self:Set("", silent)
	end

	function self:Get()
		return self.Value
	end

	function self:Serialize()
		if self.Multi then
			return table.clone(self.Value)
		end
		return self.Value
	end

	function self:Deserialize(value)
		if self.Multi then
			return CopySelection(value, true)
		end
		return CopySelection(value, false)
	end

	function self:OnEnabledChanged(enabled)
		trigger.Active = enabled
		if not enabled then
			self:_CloseMenu()
		end
	end

	function self:Destroy()
		if self.Window and self.Window._Dropdowns then
			self.Window._Dropdowns[self] = nil
		end
		self:_CloseMenu()
		Base.Destroy(self)
	end

	trigger.Activated:Connect(function()
		if not self.Enabled then
			return
		end
		if self._IsOpen then
			self:_CloseMenu()
		else
			self:_OpenMenu()
		end
	end)
	trigger.MouseEnter:Connect(function()
		if self.Enabled and not self._IsOpen then
			local accent = Theme:Get("AccentBorder")
			Anim.Tween(triggerStroke, 0.14, {
				Color = accent.Color,
				Transparency = math.clamp(accent.Transparency + 0.25, 0, 1),
			})
		end
	end)
	trigger.MouseLeave:Connect(function()
		if not self._IsOpen then
			ApplyTriggerStroke(false)
		end
	end)
	if self.Window and self.Window._Dropdowns then
		self.Window._Dropdowns[self] = true
	end
	self:_RefreshDisplay()
	Base.Dim(self, not self.Enabled)
	Base.Register(self)
	return self
end

return Dropdown
