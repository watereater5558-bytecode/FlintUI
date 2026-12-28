---
layout: home
hero:
  name: FlintUI
  text: Liquid glass for Roblox script hubs
  tagline: A complete Luau interface library with a profile sidecar, Footagesus Icons, config persistence, and an optional key system.
  image:
    src: /logo.svg
    alt: FlintUI
  actions:
    - theme: brand
      text: Get Started
      link: /guide/getting-started
    - theme: alt
      text: Examples
      link: /examples
    - theme: alt
      text: GitHub
      link: https://github.com/watereater5558-bytecode/FlintUI
features:
  - title: Liquid Glass Chrome
    details: Translucent panels, soft accent glows, specular sheen, double rims, optional UIBlur, and native UIShadow when the executor supports them.
  - title: Profile Sidecar
    details: A separate glass panel on the left shows the Roblox avatar, display name, username, user ID, HWID, and the license key used.
  - title: Optional Key System
    details: Pass a KeySystem table to Init or Window to gate the hub. Omit it and the UI is keyless. The key row appears only when a key exists.
  - title: Footagesus Icons
    details: Lucide, Solar, Geist, Craft, SF Symbols, and Gravity packs load through the official Footagesus Icons v2 loader with glyph fallbacks.
  - title: Anti-UI Duplication
    details: Re-executing a script automatically unloads the previous FlintUI instance and sweeps orphaned ScreenGuis, preventing duplicate windows and ghost keybinds.
  - title: Complete Element Set
    details: Toggles, checkboxes, sliders, range sliders, steppers, segmented bars, chips, inputs, dropdowns, color pickers, keybinds, callouts, key-values, sparklines, progress, stats, code, console, images, viewports, accordions, groups, and stacks.
  - title: Built With darklua
    details: A readable bundle and a minified single file production bundle are generated from 34 modular Luau source files.
---

## Install

```lua
local FlintUI = loadstring(
	game:HttpGet("https://cdn.jsdelivr.net/gh/watereater5558-bytecode/FlintUI@v1.2.0/dist/FlintUI.min.luau")
)()
```

## Minimal keyless window

```lua
FlintUI:Init({
	Theme = "macOS Dark",
	Accent = "Blue",
	Icons = { Enabled = true, Type = "lucide" },
})

local window = FlintUI:Window({
	Title = "My Hub",
	Subtitle = "FlintUI 1.2.0",
	Icon = "lucide:sparkles",
	ToggleKey = Enum.KeyCode.RightShift,
})

local home = window:CreateTab({ Title = "Home", Icon = "lucide:house" })
home:CreateToggle({
	Title = "Auto Sprint",
	Icon = "lucide:zap",
	Value = true,
	Flag = "AutoSprint",
	OnSwitch = function(enabled)
		print("Auto Sprint", enabled)
	end,
})
```

No key system is created when `KeySystem` is omitted. The profile sidecar still shows account details, and the key row stays hidden.

## Keyed window

```lua
local window = FlintUI:Window({
	Title = "My Hub",
	Subtitle = "Licensed",
	Icon = "lucide:sparkles",
	KeySystem = {
		Title = "FlintUI Access",
		Keys = { "FLINT-DEMO-2026" },
		RememberKey = true,
		KeyPath = "FlintUI/key.txt",
		MaxAttempts = 5,
		Cooldown = 15,
	},
})
```

The window stays hidden until the key is accepted. On success the key is stored and shown in the profile sidecar under License Key.
