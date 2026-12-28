# Window

The main window is a compact liquid glass panel with a titlebar, sidebar tabs, and a content sheet. On desktop a separate profile sidecar sits to its left.

## Defaults

| Property | Default | Notes |
| --- | --- | --- |
| `Size` | `Vector2.new(720, 500)` | Smaller default than earlier releases |
| `MinSize` | `Vector2.new(560, 400)` | Compact mode uses `480 x 380` |
| `MaxSize` | `Vector2.new(1500, 1000)` | Viewport bounds are applied on top |
| `Radius` | `24` | Shared by the main window and profile sidecar |
| `SidebarWidth` | `196` | Compact mode uses `72` |
| `ProfileWidth` | `224` | Sidecar width when enabled |
| `ProfileGap` | `12` | Space between sidecar and main window |
| `ProfilePanel` | `true` | Set `false` to disable the sidecar |
| `KeySystem` | `nil` | Omit for keyless. Pass a table to gate the window |
| `Compact` | auto | Enabled below 760 px viewport width |
| `Scale` | auto | Fits the full assembly inside the viewport, capped at 1.08 |

## Window options

```lua
local window = FlintUI:Window({
	Title = "My Hub",
	Subtitle = "FlintUI 1.2.0",
	Icon = "lucide:sparkles",
	Author = "Your Name",
	Size = Vector2.new(720, 500),
	MinSize = Vector2.new(560, 400),
	MaxSize = Vector2.new(1500, 1000),
	Radius = 24,
	SidebarWidth = 196,
	ProfilePanel = true,
	ProfileWidth = 224,
	ProfileGap = 12,
	Compact = false,
	Responsive = true,
	ToggleKey = Enum.KeyCode.RightShift,
	Dock = true,
	Draggable = true,
	Resizable = true,
	GlassBlur = true,
	Haptics = false,
	ReducedMotion = false,
	User = {
		Enabled = true,
		Anonymous = false,
		OnClick = function() end,
	},
	Config = {
		AutoSave = true,
		AutoLoad = true,
		Path = "MyHub/settings.json",
	},
})
```

| Option | Description |
| --- | --- |
| `Title`, `Subtitle`, `Icon`, `Author` | Header content |
| `Size`, `MinSize`, `MaxSize`, `Radius` | Geometry in unscaled pixels |
| `SidebarWidth`, `Compact` / `SidebarOnlyIcon` | Sidebar layout |
| `Responsive` | Enables compact mode below 760 px |
| `Scale` | Overrides automatic responsive scaling |
| `ProfilePanel` | Shows or hides the left profile sidecar |
| `ProfileWidth`, `ProfileGap` | Sidecar width and spacing |
| `User` / `Profile` | Sidecar identity settings. `false` disables it |
| `KeySystem` | Key gate table, `true` for the Init default, or `false` for keyless |
| `Key` | Manual key value to display when no gate is used |
| `ToggleKey` | Open and close hotkey, `false` disables it |
| `Dock` | Floating pill shown when the window is closed |
| `Draggable`, `Resizable` | Titlebar drag and bottom-right resize |
| `GlassBlur` / `Blur` | Uses real `UIBlur` when available |
| `ReducedMotion` | Shortens transitions |
| `Haptics` | Enables device haptics |
| `Config` / `configuration` | `AutoSave`, `AutoLoad`, `Path` |
| `Opened` / `AutoOpen` | Set `false` to create hidden |
| `ShowSearch`, `ShowThemeToggle`, `ShowFooter` | Titlebar actions and bottom status bar (`ShowFooter` defaults to `true`) |
| `ReplaceExisting`, `Id` | Replaces an existing live window with the same `Title` or `Id` |
| `Theme`, `Accent` | Applied on creation |
| `Parent` | Custom ScreenGui parent |

## Layout behavior

The window assembly is centered as a single unit. The profile sidecar is a sibling of the main shell inside the window stage, positioned at `x = -(ProfileWidth + ProfileGap)`. Drag, resize, maximize, restore, and viewport clamping all account for the sidecar width.

- Maximizing hides the sidecar and fills the viewport minus a 12 px margin.
- Restoring brings the sidecar back with its previous offset.
- Compact mode hides the sidecar so the main window fits narrow screens.
- `ProfilePanel = false` or `User = false` disables the sidecar entirely.
- `User:SetEnabled(false)` hides the sidecar at runtime.
- `User:SetAnonymous(true)` replaces the name, user ID, HWID, and key with hidden values.

## Methods

| Method | Description |
| --- | --- |
| `Open(instant?)`, `Close(instant?)`, `Toggle()`, `Minimize()` | Visibility and dock control |
| `Destroy()`, `Unload()` | Full teardown and config save |
| `SetTitle(text)`, `SetSubtitle(text)`, `SetIcon(icon)` | Header updates |
| `SetTheme(name)`, `SetAccent(accent)` | Theme updates |
| `SetSize(Vector2)`, `Center()` | Geometry |
| `ToggleMaximize()`, `Maximize()`, `Restore()` | Full viewport mode |
| `CreateTab(props)` / `Tab(props)` | Creates a sidebar tab |
| `SelectTab(tabOrName, noAnimation?)` / `Navigate` | Switches tabs |
| `CreateSection(props)` | Sidebar rail heading |
| `Tag(props)` | Titlebar pill |
| `Dialog(props)` / `Popup(props)` | Modal dialog |
| `Confirm(props)`, `Alert(props)` | Convenience dialogs |
| `OpenSearch()`, `CloseSearch()`, `Search()` | Command palette |
| `Get(flag)`, `Set(flag, value)` | Flag access |
| `Save(name?)`, `Load(name?)`, `Reset()` | Config profiles |
| `ListConfigs()`, `DeleteConfig(name)` | Config management |
| `Notify(props)`, `Toast(props)` | Window notification shortcuts |
| `User:AddRow(options)` | Adds a custom copyable info row to the profile sidecar |

## Tabs

```lua
local tab = window:CreateTab({
	Title = "Controls",
	Icon = "lucide:sliders-horizontal",
	Description = "Optional page subtitle",
	Badge = "New",
	Locked = false,
})
```

Every element is available as `tab:CreateX(props)` and `tab:X(props)`. Tab methods: `Select`, `Deselect`, `SetTitle`, `SetDescription`, `SetIcon`, `SetBadge`, `Lock(reason)`, `Unlock`, `SetEnabled`, `IsLocked`, `SetVisible`, `Remove`, `ScrollToElement(element)`, `GetElements()`, `Clear()`, and the `OnSelect` signal.
