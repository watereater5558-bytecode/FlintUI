# Icons

FlintUI uses the official Footagesus Icons v2 loader:

```text
https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua
```

The loader is fetched asynchronously when FlintUI initializes. Until it arrives, icons render as clean text glyphs. When the pack becomes ready, every live icon swaps to the real asset automatically.

## Usage

```lua
window:CreateTab({ Title = "Home", Icon = "lucide:house" })
tab:CreateToggle({ Title = "Music", Icon = "sfsymbols:music.note", Value = true })
tab:CreateButton({ Title = "Palette", Icon = "solar:palette-bold" })
tab:CreateButton({ Title = "Layers", Icon = "geist:accessibility-unread" })
```

Use an unprefixed name for the default pack, or `pack:name` for a specific pack.

## Supported packs

| Pack | Prefix |
| --- | --- |
| Lucide | `lucide:` |
| Solar | `solar:` |
| Geist | `geist:` |
| Craft | `craft:` |
| SF Symbols | `sfsymbols:` |
| Gravity | `gravity:` |

## Options

```lua
FlintUI:Init({
	Icons = {
		Enabled = true,
		Type = "lucide",
		URL = "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua",
		WarnOnError = true,
	},
})
```

Disable icons entirely:

```lua
FlintUI:Init({ Icons = false })
```

## Custom packs

```lua
FlintUI:RegisterIcons("myhub", {
	logo = "rbxassetid://1234567890",
	banner = {
		Image = "rbxassetid://1234567890",
		ImageRectSize = Vector2.new(128, 128),
		ImageRectPosition = Vector2.new(0, 0),
	},
})
```

## Injected module

For offline or bundled environments, pass the Footagesus module directly:

```lua
FlintUI:Init({
	Icons = {
		Module = myFootagesusIconsModule,
		Type = "lucide",
	},
})
```

Or load it later:

```lua
FlintUI.Icons.Load({ Module = myFootagesusIconsModule, Type = "lucide" })
```

## Direct assets

Numbers, `rbxassetid://`, `rbxthumb://`, and `http` URLs are passed through without touching the icon packs.

## Multi-part icons

Icons with `Parts`, such as layered Geist icons, render each part in its own ImageLabel. `Colors` maps by index, with the first color used for the primary layer.

## Credits

Lucide Icons, Craft Icons, Geist Icons, Solar Icons, SF Symbols, Gravity UI Icons, and the Footagesus Icons loader.
