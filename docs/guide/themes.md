# Themes and Accents

FlintUI ships ten glass themes and thirteen accents. Theme changes are global and update every window, sidecar, dialog, notification, and key system.

## Themes

| Theme | Style |
| --- | --- |
| `macOS Dark` | Default dark glass with Apple blue accent |
| `macOS Light` | Frosted light glass with dark text |
| `iOS Dark` | Deep indigo glass with violet accents |
| `iOS Light` | Bright lavender glass |
| `Midnight` | Deep navy glass with cyan accents |
| `Aurora` | Dark teal glass with green accents |
| `Sunset` | Warm dark glass with orange accents |
| `Mint` | Dark cyan glass |
| `Violet` | Deep purple glass |
| `Graphite` | Neutral monochrome glass |

```lua
FlintUI:SetTheme("macOS Dark")
FlintUI:SetTheme("macOS Light")
FlintUI:ToggleTheme()
```

## Accents

`Blue`, `Indigo`, `Purple`, `Pink`, `Red`, `Orange`, `Yellow`, `Green`, `Mint`, `Teal`, `Cyan`, `Graphite`, `White`.

Any hex color also works:

```lua
FlintUI:SetAccent("Purple")
FlintUI:SetAccent("#FF7A00")
```

Accent overrides update `Accent`, `Accent2`, `AccentSoft`, `AccentBorder`, `AccentGlow`, and `TextOnAccent`.

## Theme controls in the UI

```lua
local settings = window:CreateTab({ Title = "Appearance", Icon = "lucide:palette" })

settings:CreateDropdown({
	Title = "Theme",
	Options = FlintUI:GetThemes(),
	Selected = FlintUI.Theme.Current,
	ForgetState = true,
	OnChange = function(value)
		FlintUI:SetTheme(value)
	end,
})

settings:CreateDropdown({
	Title = "Accent",
	Options = FlintUI:GetAccents(),
	Selected = FlintUI.Theme.AccentName or "Blue",
	ForgetState = true,
	OnChange = function(value)
		FlintUI:SetAccent(value)
	end,
})

settings:CreateButton({
	Title = "Toggle Light / Dark",
	Icon = "lucide:sun-moon",
	OnClick = function()
		FlintUI:ToggleTheme()
	end,
})
```

## Visual system

- Translucent base with a top to bottom tint gradient
- Soft accent glows in opposite corners instead of flat circles
- Specular sheen over the top 46 percent of glass surfaces
- Outer highlight rim plus inner dark edge
- Optional real `UIBlur` backdrop
- Native `UIShadow` when supported, otherwise a translucent fallback

The default main window is `720 x 500` at a scale capped at `1.08`. With the profile sidecar the full assembly is `956 x 500` before scaling.
