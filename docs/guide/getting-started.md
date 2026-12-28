# Getting Started

FlintUI is a liquid glass interface library for Roblox script hubs. It bundles to one Luau file, loads through `loadstring`, and works in executor environments. It is designed for desktop and mobile with responsive scaling and a compact icon rail on narrow viewports.

## Load the library

Pinned release, cache proof:

```lua
local FlintUI = loadstring(
	game:HttpGet("https://cdn.jsdelivr.net/gh/watereater5558-bytecode/FlintUI@v1.2.0/dist/FlintUI.min.luau")
)()
```

Canonical branch URL:

```lua
local FlintUI = loadstring(
	game:HttpGet("https://raw.githubusercontent.com/watereater5558-bytecode/FlintUI/refs/heads/main/dist/FlintUI.min.luau")
)()
```

The library initializes itself on load. Call `FlintUI:Init` again only to change settings.

## Initialize

```lua
FlintUI:Init({
	Theme = "macOS Dark",
	Accent = "Blue",
	Haptics = true,
	Icons = {
		Enabled = true,
		Type = "lucide",
	},
})
```

| Option | Type | Description |
| --- | --- | --- |
| `Parent` | `Instance?` | Custom container for the root ScreenGui |
| `Theme` | `string?` | Theme name, defaults to `macOS Dark` |
| `Accent` | `string?` | Accent name or hex color |
| `Haptics` | `boolean?` | Enables device haptics when supported |
| `Icons` | `table?` or `false` | Icon loader settings |
| `KeySystem` | `table?` | Default key system for windows that do not override it |
| `Notifications` | `table?` | Notification stack settings |
| `PreventDuplicate` | `boolean?` | Auto-unloads any previous FlintUI instance and sweeps orphaned GUIs on load (default `true`) |
| `SingleWindow` | `boolean?` | Ensures only one live window exists at a time (default `false`) |

## Anti-UI Duplication

By default (`PreventDuplicate = true`), executing your script multiple times cleanly unloads the previous FlintUI instance (destroying its windows, notifications, key systems, and disconnecting global input listeners) and sweeps any orphaned `FlintUI` `ScreenGui` instances before mounting the new UI.

```lua
-- Default behavior: auto-replaces any prior FlintUI instance
FlintUI:Init({
	PreventDuplicate = true,
	SingleWindow = true,
})

-- Manually sweep orphaned GUIs if needed
FlintUI:CleanupOrphans()

-- Check whether the library is currently active
print(FlintUI:IsLoaded())
```

## Keyless window

Omit `KeySystem` and the hub is keyless. The profile sidecar still appears and shows account details, but the License Key row stays hidden.

```lua
local window = FlintUI:Window({
	Title = "My Hub",
	Subtitle = "FlintUI 1.2.0",
	Icon = "lucide:sparkles",
	ToggleKey = Enum.KeyCode.RightShift,
	Config = {
		AutoSave = true,
		AutoLoad = true,
		Path = "MyHub/settings.json",
	},
})

local home = window:CreateTab({ Title = "Home", Icon = "lucide:house" })

home:CreateToggle({
	Title = "Auto Sprint",
	Description = "Run faster while moving",
	Icon = "lucide:zap",
	Value = true,
	Flag = "AutoSprint",
	OnSwitch = function(enabled)
		print("Auto Sprint", enabled)
	end,
})

home:CreateSlider({
	Title = "Field of View",
	Min = 60,
	Max = 120,
	Value = 90,
	Suffix = "°",
	Flag = "FieldOfView",
})
```

## Optional key system

Pass `KeySystem` to `FlintUI:Init` to apply it to every window by default, or pass it to a single window. Pass `KeySystem = false` on a window to force keyless mode.

```lua
local window = FlintUI:Window({
	Title = "My Hub",
	Subtitle = "Licensed",
	Icon = "lucide:sparkles",
	KeySystem = {
		Title = "FlintUI Access",
		Author = "Protected script hub",
		Body = "Enter the demo key to continue. Key: FLINT-DEMO-2026",
		Icon = "lucide:shield-check",
		Keys = { "FLINT-DEMO-2026" },
		RememberKey = true,
		KeyPath = "FlintUI/key.txt",
		MaxAttempts = 5,
		Cooldown = 15,
	},
})
```

The window is created hidden while the key gate is pending. It opens automatically after a valid key is accepted, and the accepted key is displayed in the profile sidecar.

## Build from source

```bash
npm run build
npm run test
```

`npm run build` uses darklua to emit:

- `dist/FlintUI.luau` for readable output
- `dist/FlintUI.min.luau` for production

See [Window](/guide/window), [Profile Panel](/guide/profile-panel), and [Key System](/guide/key-system) for the new layout and gating details.
