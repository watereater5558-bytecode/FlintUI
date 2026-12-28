# Examples

## Keyless window with profile sidecar

```lua
local FlintUI = loadstring(
	game:HttpGet("https://cdn.jsdelivr.net/gh/watereater5558-bytecode/FlintUI@v1.2.0/dist/FlintUI.min.luau")
)()

FlintUI:Init({
	Theme = "macOS Dark",
	Accent = "Blue",
	Haptics = true,
	Icons = { Enabled = true, Type = "lucide" },
})

local window = FlintUI:Window({
	Title = "My Hub",
	Subtitle = "Keyless",
	Icon = "lucide:sparkles",
	ToggleKey = Enum.KeyCode.RightShift,
	Config = { AutoSave = true, AutoLoad = true, Path = "MyHub/settings.json" },
})

local home = window:CreateTab({ Title = "Home", Icon = "lucide:house", Description = "Main controls" })

home:CreateCallout({
	Title = "Anti-Duplication Active",
	Content = "Re-executing this script automatically replaces the previous window.",
	Variant = "Info",
})

home:CreateSegmented({
	Title = "Profile",
	Options = { "Legit", "Semi", "Rage" },
	Selected = "Legit",
	Flag = "ProfileMode",
})

home:CreateChips({
	Title = "Targets",
	Options = { "Head", "Torso", "Legs" },
	Selected = { "Head" },
	Flag = "Targets",
})

home:CreateStepper({
	Title = "Burst Count",
	Min = 1,
	Max = 10,
	Value = 3,
	Flag = "BurstCount",
})

home:CreateRangeSlider({
	Title = "Delay Range",
	Min = 0,
	Max = 500,
	Step = 10,
	Value = { 50, 150 },
	Suffix = " ms",
	Flag = "DelayRange",
})

home:CreateKeyValue({
	Title = "Version",
	Value = "1.2.0",
	Icon = "lucide:tag",
	Copyable = true,
})

home:CreateSparkline({
	Title = "FPS",
	Values = { 58, 60, 59, 62, 60, 61 },
	Suffix = " fps",
	Icon = "lucide:activity",
})

home:Paragraph({
	Title = "Welcome",
	Content = "The profile sidecar shows your avatar, username, user ID, and HWID. No key row appears without a key.",
	Icon = "lucide:sparkles",
})

home:CreateToggle({
	Title = "Auto Sprint",
	Description = "Run faster while moving",
	Icon = "lucide:zap",
	Value = true,
	Flag = "AutoSprint",
})

home:CreateSlider({
	Title = "Field of View",
	Min = 60,
	Max = 120,
	Value = 90,
	Suffix = "°",
	Icon = "lucide:eye",
	Flag = "FieldOfView",
})

home:CreateButton({
	Title = "Send Notification",
	Icon = "lucide:bell-ring",
	Variant = "Primary",
	OnClick = function()
		FlintUI:Notify({
			Title = "Saved",
			Content = "Settings were written to disk.",
			Icon = "lucide:check-circle",
			Variant = "Success",
		})
	end,
})
```

## Optional key gate on a window

```lua
local window = FlintUI:Window({
	Title = "My Hub",
	Subtitle = "Licensed",
	Icon = "lucide:sparkles",
	ToggleKey = Enum.KeyCode.RightShift,
	KeySystem = {
		Title = "FlintUI Access",
		Author = "Protected script hub",
		Body = "Enter the demo key to continue. Key: FLINT-DEMO-2026",
		Icon = "lucide:shield-check",
		Keys = { "FLINT-DEMO-2026" },
		GetKey = "https://github.com/watereater5558-bytecode/FlintUI",
		RememberKey = true,
		KeyPath = "FlintUI/key.txt",
		MaxAttempts = 5,
		Cooldown = 15,
	},
})

local main = window:CreateTab({ Title = "Main", Icon = "lucide:house" })
main:CreateToggle({ Title = "Auto Farm", Icon = "lucide:sprout", Flag = "AutoFarm" })
```

The window opens after the key is accepted and the profile sidecar shows the key under License Key.

## Default key gate through Init

```lua
FlintUI:Init({
	Theme = "macOS Dark",
	Accent = "Blue",
	KeySystem = {
		Title = "FlintUI Access",
		Keys = { "FLINT-DEMO-2026" },
		RememberKey = true,
		KeyPath = "FlintUI/key.txt",
	},
})

local main = FlintUI:Window({ Title = "My Hub", Subtitle = "Licensed" })
local keyless = FlintUI:Window({ Title = "Tools", KeySystem = false })
```

## Repository examples

| File | Purpose |
| --- | --- |
| `examples/CDNExample.client.luau` | Full showcase loaded from the pinned CDN with an optional window key gate |
| `examples/Example.client.luau` | Every element category with config, themes, dialogs, search, and notifications |
| `examples/KeySystem.client.luau` | Standalone key system used before creating a window |
