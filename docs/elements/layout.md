# Layout Elements

## Tab

`window:CreateTab(props)` creates a sidebar navigation button and its content page.

```lua
local home = window:CreateTab({
	Title = "Home",
	Icon = "lucide:house",
	Description = "Main controls",
	Badge = "New",
})
```

## Sub-Tab

Secondary navigation row inside a tab. Each sub-tab owns an independent element stack and switches pages with an animated accent indicator.

```lua
local general = home:CreateSubTab({ Title = "General", Icon = "lucide:home" })
local advanced = home:CreateSubTab({ Title = "Advanced", Icon = "lucide:settings" })

general:CreateToggle({ Title = "Auto Sprint", Flag = "AutoSprint" })
advanced:CreateSlider({ Title = "FOV", Min = 60, Max = 120, Value = 90, Flag = "FOV" })

advanced:Select()
```

Sub-tabs support the same `CreateX` element methods as tabs. Methods: `Select(noAnimation?)`, `Destroy()`, and the `OnSelect` signal.

## Section

```lua
local section = tab:CreateSection({
	Title = "Gameplay",
	Icon = "lucide:gamepad-2",
	Collapsible = true,
	Collapsed = false,
	Flag = "GameplayCollapsed",
})
```

Collapsing hides every following element until the next section. Methods: `Open`, `Close`, `Toggle`, `SetCollapsed`, `Set`, `IsCollapsed`, `Reset`.

## Groupbox

Bordered glass container that groups related controls under a header. Supports an icon, badge, and collapsible body.

```lua
local aim = tab:CreateGroupbox({
	Title = "Aimbot Settings",
	Icon = "lucide:crosshair",
	Badge = "Pro",
	Collapsible = true,
	Collapsed = false,
})

aim:CreateSlider({ Title = "FOV", Min = 0, Max = 180, Value = 90, Flag = "AimFov" })
aim:CreateToggle({ Title = "Visible Check", Flag = "VisibleCheck" })
aim:Close()
```

Options: `Title`, `Icon`, `IconColor`, `Badge`, `Collapsible`, `Collapsed`, `Gap` / `Padding`, `Radius`, `Fill`. Methods: `Open`, `Close`, `Toggle`, `SetCollapsed`, plus every `CreateX` element method.

## Scrolling Frame

Fixed-height scroll region with a custom fading scrollbar thumb. Useful for long lists inside a page or groupbox.

```lua
local list = tab:CreateScrollingFrame({
	Title = "Log",
	Height = 220,
	Gap = 8,
	Background = true,
})

for index = 1, 12 do
	list:CreateLabel({ Text = "Entry " .. index })
end

list:SetHeight(260)
list:ScrollToBottom()
```

Options: `Height`, `Gap` / `Padding`, `PaddingX`, `PaddingY`, `Background`, `Fill`, `Radius`. Methods: `SetHeight(height)`, `ScrollToTop()`, `ScrollToBottom()`, plus every `CreateX` element method.

## Group

```lua
local grid = tab:CreateGroup({ Background = false })
local left = grid:CreateGroup({ Direction = "Vertical", Background = true })
left:CreateToggle({ Title = "Aimbot", Flag = "LoadoutAimbot" })
left:CreateToggle({ Title = "Triggerbot", Flag = "LoadoutTriggerbot" })

local right = grid:CreateGroup({ Direction = "Vertical", Background = true })
right:CreateToggle({ Title = "ESP", Flag = "LoadoutESP" })
```

Options: `Direction` (`Vertical` or `Horizontal`), `Background`, `Fill`, `Gap` / `Padding`, `PaddingX`, `PaddingY`, `Radius`.

## HStack and VStack

```lua
local row = tab:CreateHStack()
row:CreateButton({ Title = "Copy", OnClick = function() end })
row:CreateButton({ Title = "Clear", OnClick = function() end })

local stack = tab:CreateVStack()
stack:CreateLabel({ Text = "Stacked label" })
```

`HStack` distributes child cards evenly across one row. `VStack` stacks children vertically.

## Accordion

```lua
local accordion = tab:CreateAccordion({
	Title = "Advanced",
	Description = "Nested controls",
	Icon = "lucide:settings-2",
	Opened = false,
	Flag = "AdvancedOpen",
})

accordion:CreateSlider({ Title = "Smoothing", Range = { 0, 100 }, Value = 40, Flag = "Smoothing" })
accordion:CreateToggle({ Title = "Humanize", Flag = "Humanize" })
accordion:Open()
```

Methods: `Open`, `Close`, `Toggle`, `SetOpened`, `Set`, `Reset`. Nested elements use the same `CreateX` methods as tabs.

## SearchBar

Specialized input that filters visible sibling elements in real time. Place it inside a tab, groupbox, or sub-tab.

```lua
local search = tab:CreateSearchBar({
	Placeholder = "Filter controls...",
	OnChange = function(query)
		print("Filtering", query)
	end,
})
```

Options: `Placeholder`, `Icon`, `Filter` (default `true`), `OnChange` / `OnSearch` / `Callback`. Methods: `Set(text)`, `Get()`, `Clear()`, `SetVisible(visible)`, `SetEnabled(enabled)`.

## ThemeManager

Prebuilt glass groupbox with theme dropdown, accent dropdown, custom hex accent input, and light/dark toggle. It stays in sync with `Theme.OnChange`.

```lua
local themes = tab:CreateThemeManager({
	Title = "Theme Manager",
	Icon = "lucide:palette",
})

print(themes.ThemeDropdown.Value, themes.AccentDropdown.Value)
```

Fields: `ThemeDropdown`, `AccentDropdown`, `HexInput`.

## ConfigManager

Prebuilt glass groupbox for named config profiles with a name input, saved profiles dropdown, and action buttons.

```lua
local configs = tab:CreateConfigManager({
	Title = "Config Manager",
	Icon = "lucide:save",
})

configs:Refresh()
```

Fields: `NameInput`, `ProfilesDropdown`, `Refresh`. Actions include Save, Load, Refresh, Delete, Reset, and an Auto Save toggle wired to `window.Config.AutoSave`.
