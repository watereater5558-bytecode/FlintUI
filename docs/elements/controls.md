# Controls

## Toggle and Switch

```lua
local toggle = tab:CreateToggle({
	Title = "Auto Sprint",
	Description = "Run faster while moving",
	Icon = "lucide:zap",
	Value = true,
	Flag = "AutoSprint",
	OnSwitch = function(enabled)
		print("Auto Sprint", enabled)
	end,
})
```

`CreateSwitch` is an alias. Methods: `Set`, `Toggle`, `Get`, `Reset`.

## Checkbox

```lua
local checkbox = tab:CreateCheckbox({
	Title = "Streamer Mode",
	Value = false,
	Flag = "StreamerMode",
	OnToggle = function(enabled)
		window.User:SetAnonymous(enabled)
	end,
})
```

## Slider

```lua
local slider = tab:CreateSlider({
	Title = "Field of View",
	Description = "Camera zoom",
	Min = 60,
	Max = 120,
	Step = 1,
	Value = 90,
	Suffix = "°",
	Flag = "FieldOfView",
	OnChange = function(value, dragging)
		print(value, dragging)
	end,
})
```

Also accepts `Range = { min, max }`, `Decimals`, and `Format`. Methods: `Set`, `SetMin`, `SetMax`, `Get`.

## Input

```lua
local input = tab:CreateInput({
	Title = "Max Players",
	Description = "Numeric only",
	Placeholder = "Enter a value",
	Value = "16",
	Numeric = true,
	Min = 1,
	Max = 32,
	MaxLength = 8,
	InputIcon = "lucide:hash",
	Flag = "MaxPlayers",
	OnChange = function(value, enterPressed)
		print(value, enterPressed)
	end,
})
```

Also supports `Pattern`, `Validate(text) -> accepted, reason`, `MultiLine`, `Password` (masked text with eye reveal button), and `ClearOnFocus`. `Set(value, silent?)` returns `ok, reason`. `CreateTextbox` is an alias for `CreateInput`.

## Dropdown

```lua
local quality = tab:CreateDropdown({
	Title = "Quality",
	Options = { "Low", "Medium", "High", "Ultra" },
	Selected = "High",
	Flag = "Quality",
	OnChange = function(value) end,
})

local modules = tab:CreateDropdown({
	Title = "Modules",
	Options = {
		"ESP",
		"Speed",
		{ Title = "Auto Farm", Value = "AutoFarm", Icon = "lucide:sprout" },
	},
	Selected = { "ESP" },
	Multi = true,
	Searchable = true,
	AllowNone = true,
	MaxVisible = 5,
	Flag = "Modules",
})
```

Single select values are strings. Multi select values are arrays. Options also accept optional `Description` text. Methods: `Open`, `Close`, `Set`, `Select`, `Refresh(options)`, `Clear`, `Get`.

`CreateMultiDropdown` is a shortcut that creates a `Dropdown` with `Multi = true`.

```lua
local flags = tab:CreateMultiDropdown({
	Title = "Modules",
	Options = { "ESP", "Speed", "Auto Farm" },
	Selected = { "ESP" },
	Flag = "Modules",
})
```

## Colorpicker

```lua
local picker = tab:CreateColorpicker({
	Title = "Highlight",
	Color = Color3.fromHex("#0A84FF"),
	Transparency = 0,
	IsTransparent = true,
	Flag = "Highlight",
	OnChange = function(color, transparency) end,
})
```

Expands inline with a saturation and value square, hue bar, alpha bar, hex input, and presets. Methods: `Set(color, transparency?, silent?)`, `SetOpen(open)`, `Get`, `GetTransparency`, `Reset`.

## Keybind

```lua
local keybind = tab:CreateKeybind({
	Title = "Toggle Menu",
	Value = Enum.KeyCode.RightShift,
	Flag = "MenuKey",
	OnKeyCode = function(key) end,
	OnChanged = function(key) end,
})
```

Supports `Hold`, `HoldThreshold`, `IgnoreKeyCodes`, and `AllowConflicts`. Methods: `Set`, `Get`, `IsRecording`.

## Button and ButtonGroup

```lua
local button = tab:CreateButton({
	Title = "Run Action",
	Description = "Optional description",
	Icon = "lucide:play",
	Variant = "Primary",
	OnClick = function(handle) end,
})

tab:CreateButtonGroup({
	Actions = {
		{ Title = "Copy", Icon = "lucide:copy", OnClick = function() end },
		{ Title = "Reset", Style = "Danger", OnClick = function() end },
	},
})
```

Variants: `Glass`, `Primary`, `Secondary`, `Ghost`, `Danger`, `Success`.

## RangeSlider

Dual-thumb min/max interval slider with live pill readout and JSON persistence:

```lua
local delay = tab:CreateRangeSlider({
	Title = "Reaction Delay",
	Min = 0,
	Max = 500,
	Step = 10,
	Value = { 80, 220 },
	Suffix = " ms",
	Flag = "ReactionDelay",
	OnChange = function(range, dragging)
		print(range.Min, range.Max, dragging)
	end,
})
```

Methods: `Set({ Min, Max }, silent?)`, `Get()`, `Reset()`.

## Stepper

Numeric `− [value] +` stepper with editable readout:

```lua
local count = tab:CreateStepper({
	Title = "Burst Count",
	Min = 1,
	Max = 10,
	Step = 1,
	Value = 3,
	Suffix = "x",
	Flag = "BurstCount",
	OnChange = function(value) end,
})
```

Methods: `Set`, `Increment`, `Decrement`, `Get`, `Reset`.

## Segmented

Animated sliding glass pill segmented control:

```lua
local mode = tab:CreateSegmented({
	Title = "Mode",
	Options = { "Legit", "Semi", "Rage" },
	Selected = "Legit",
	Flag = "AimMode",
	OnChange = function(value) end,
})
```

Also accepts option tables `{ Title, Value, Icon }`. Methods: `Set`, `Get`, `Refresh(options)`, `Reset`.

## Chips

Selectable wrapping pill chips (multi-select by default):

```lua
local targets = tab:CreateChips({
	Title = "Hitboxes",
	Options = { "Head", "Torso", "Arms", "Legs" },
	Selected = { "Head", "Torso" },
	Multi = true,
	Flag = "Hitboxes",
	OnChange = function(selected) end,
})
```

Set `Multi = false` for single-select. Methods: `Set`, `Get`, `Refresh(options)`, `Reset`.

## Custom

```lua
local custom = tab:CreateCustom({
	Title = "Counter",
	Value = 0,
	Height = 42,
	Flag = "Counter",
	Render = function(frame, control, theme)
		local button = Instance.new("TextButton")
		button.Size = UDim2.fromScale(1, 1)
		button.Text = "Count: 0"
		button.Parent = frame
		control:Connect(button.Activated, function()
			control:Set(control.Value + 1)
		end)
	end,
	Update = function(frame, value, theme) end,
	OnChanged = function(value) end,
})
```
