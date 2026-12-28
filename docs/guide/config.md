# Config and Flags

Every value control can be persisted. Flags are derived from the title when omitted.

## Flags

```lua
local toggle = tab:CreateToggle({
	Title = "Auto Sprint",
	Value = true,
	Flag = "AutoSprint",
})

print(window.Flags.AutoSprint)
window.Flags.AutoSprint = false
print(toggle.Value)
```

| Rule | Behavior |
| --- | --- |
| `Flag` omitted | Derived from the title, for example `Auto Sprint` becomes `AutoSprint` |
| Duplicate flag | Suffixed with `_2`, `_3`, and so on |
| `Flag = false` | Not registered |
| `Save = false` | Not registered |
| `ForgetState = true` | Not registered |

`window:Get(flag)` and `window:Set(flag, value)` are the method equivalents.

## Window config

```lua
local window = FlintUI:Window({
	Title = "My Hub",
	Config = {
		AutoSave = true,
		AutoLoad = true,
		Path = "MyHub/settings.json",
	},
})
```

| Field | Description |
| --- | --- |
| `AutoSave` | Debounced save 350 ms after a change |
| `AutoLoad` | Applies saved values after controls are created |
| `Path` | Default config path |
| `Folder` | Folder for named profiles |

## Methods

```lua
window:Save()
window:Save("pvp")
window:Load("pvp")
window:ListConfigs()
window:DeleteConfig("pvp")
window:Reset()
```

Named profiles are stored under `FlintUI/configs/<window-title>/<name>.json`.

## Runtime handle

```lua
window.Config.AutoSave = true
window.Config.AutoLoad = true
window.Config:SetPath("MyHub/other.json")
window.Config:Save()
window.Config:Load("pvp")
window.Config:Reset()
window.Config:List()
window.Config:Delete("pvp")
```

## File access

Native `writefile`, `readfile`, `isfile`, `isfolder`, `makefolder`, `delfile`, and `listfiles` are used when available. Without a native filesystem, values stay in memory for the session.

## Supported types

| Element | Stored value |
| --- | --- |
| Toggle, Checkbox | boolean |
| Slider | number |
| Input | string |
| Dropdown | string or array of strings |
| Keybind | key name string |
| Colorpicker | `{ Color = "#RRGGBB", Transparency = number }` |
| Section | collapsed boolean |
| Accordion | opened boolean |
