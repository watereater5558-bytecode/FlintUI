# Layout Elements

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
