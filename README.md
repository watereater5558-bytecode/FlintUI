# FlintUI

A liquid glass interface library for Roblox script hubs. FlintUI ships a complete set of controls, layout containers, notifications, dialogs, config persistence, Footagesus Icons integration, and a dedicated key system modal. It is built for executor environments and bundles to a single Luau file with darklua.

FlintUI is free and open source under the MIT license.

## Highlights

- macOS and iOS inspired glass chrome with translucent layers, sheen, double rims, ambient color blobs, and real backdrop blur when the executor exposes `UIBlur`
- Safe gradient glass surfaces that render correctly in dark and light themes, including the profile sidecar contents in dark mode
- Anti-UI duplication guard: re-executing FlintUI automatically unloads the previous live instance and sweeps orphaned `ScreenGui` instances so duplicate windows and ghost keybinds never stack
- Separate glass profile sidecar on the left with avatar, display name, `@username`, User ID, HWID, custom `User:AddRow(...)` rows, and a License Key row that only appears when a key exists
- Optional key system through a `KeySystem` table on `FlintUI:Init` or `FlintUI:Window`, keyless by default
- Compact default geometry with responsive scaling and a compact icon-only sidebar on narrow screens
- Ten built-in themes and thirteen Apple-style accents
- Footagesus Icons v2 integration with multi-part icon support and glyph fallbacks when the network or icon pack is unavailable
- Full element set: tabs, sub-tabs, sections, groupboxes, scrolling frames, paragraphs, labels, dividers and vertical separators, spacers, badges, callouts, key-values, buttons, button groups, toggles, checkboxes, sliders, range sliders, steppers, segmented bars, chips, inputs and textboxes (with password masking), dropdowns and multi-select dropdowns, color pickers, keybinds, progress bars, stats, sparklines, code blocks, consoles, images, viewports, accordions, groups, stacks, search bars, theme managers, config managers, tooltips, and custom controls
- Flag registry, auto derived flags, named config profiles, debounced auto save, and auto load
- Floating dock pill when the window is closed, titlebar tags, command search, dialogs, confirm and alert helpers
- Standalone and window attached key system with attempt limits, cooldown, remember key, async validation support, shake feedback, and success animation
- Single file production bundle built with darklua, readable and minified variants
- VitePress documentation site in `docs/`

## Documentation

Full guides and element reference: https://watereater5558-bytecode.github.io/FlintUI/

Run the docs locally:

```bash
npm run docs:dev
npm run docs:build
```

## Install and Build

Requirements: darklua 0.18 or newer for building, Lune 0.10 or newer for tests, and optional Selene and StyLua for linting and formatting.

```bash
npm run build
```

This produces:

- `dist/FlintUI.luau`: readable single file bundle
- `dist/FlintUI.min.luau`: minified single file bundle for script hubs

Direct darklua commands:

```bash
darklua process --config .darklua.json src/init.luau dist/FlintUI.luau
darklua process --config .darklua.min.json --format dense src/init.luau dist/FlintUI.min.luau
```

The production bundle is hosted from this repository:

```text
https://raw.githubusercontent.com/watereater5558-bytecode/FlintUI/refs/heads/main/dist/FlintUI.min.luau
```

Load it in a script hub:

```lua
local FlintUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/watereater5558-bytecode/FlintUI/refs/heads/main/dist/FlintUI.min.luau"))()
```

If a loader or CDN edge serves a cached older bundle, pin the current release through jsDelivr:

```text
https://cdn.jsdelivr.net/gh/watereater5558-bytecode/FlintUI@v1.3.0/dist/FlintUI.min.luau
```

If you sync the repository with Rojo, `default.project.json` exposes the bundle at `ReplicatedStorage.FlintUI`:

```lua
local FlintUI = require(game:GetService("ReplicatedStorage").FlintUI)
```

## Quick Start

```lua
local FlintUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/watereater5558-bytecode/FlintUI/refs/heads/main/dist/FlintUI.min.luau"))()

FlintUI:Init({
    Theme = "macOS Dark",
    Accent = "Blue",
    Haptics = true,
    Icons = {
        Enabled = true,
        Type = "lucide",
    },
})

local window = FlintUI:Window({
    Title = "My Hub",
    Subtitle = "Liquid Glass",
    Icon = "lucide:sparkles",
    ToggleKey = Enum.KeyCode.RightShift,
    Config = {
        AutoSave = true,
        AutoLoad = true,
        Path = "MyHub/settings.json",
    },
})

window:Tag({ Title = "v1.3.0", Icon = "lucide:tag" })
window:CreateSection({ Title = "General" })

local home = window:CreateTab({
    Title = "Home",
    Icon = "lucide:house",
    Description = "Main controls",
})

home:CreateToggle({
    Title = "Auto Sprint",
    Description = "Run faster while moving forward",
    Icon = "lucide:zap",
    Value = true,
    Flag = "AutoSprint",
    OnSwitch = function(enabled)
        print("Auto Sprint:", enabled)
    end,
})

home:CreateSlider({
    Title = "Field of View",
    Min = 60,
    Max = 120,
    Step = 1,
    Value = 90,
    Suffix = "°",
    Flag = "FieldOfView",
    OnChange = function(value, dragging)
        print("FOV:", value, dragging)
    end,
})
```

## Library API

`FlintUI:Init(options)` is called automatically when the bundle loads. Calling it again applies theme, accent, haptics, icon settings, or a custom parent.

| Option | Type | Description |
| --- | --- | --- |
| `Parent` | `Instance?` | Container for the root ScreenGui, defaults to `gethui()` or `CoreGui` |
| `Theme` | `string?` | Theme name, defaults to `macOS Dark` |
| `Accent` | `string?` | Accent name or hex color |
| `Haptics` | `boolean?` | Enables device haptics when supported |
| `Icons` | `table?` or `false` | Icon loader options, set `false` to disable Footagesus Icons |
| `KeySystem` | `table?` or `false` | Default key system for every window. Omit for keyless |
| `Notifications` | `table?` | Notification stack options: `Width`, `Gap`, `TopOffset`, `MaxLive`, `DisplayOrder` |
| `PreventDuplicate` | `boolean?` | Auto-unloads any previous FlintUI instance and sweeps orphaned GUIs on load (default `true`) |
| `SingleWindow` | `boolean?` | Ensures only one live window exists at a time (default `false`) |

| Method | Description |
| --- | --- |
| `FlintUI:Window(props)` / `CreateWindow` | Creates a window, gated when `KeySystem` is set |
| `FlintUI:KeySystem(props)` | Creates a standalone key system modal |
| `FlintUI:SetKeySystem(config)` | Sets or clears the default window key system |
| `FlintUI:Notify(props)` / `Notification` | Pushes a notification |
| `FlintUI:Toast(props)` | Pushes a compact short notification |
| `FlintUI:SetTheme(name)` | Switches theme globally |
| `FlintUI:SetAccent(nameOrColor)` | Overrides the accent globally |
| `FlintUI:ToggleTheme()` | Toggles between light and dark variants |
| `FlintUI:GetThemes()` / `GetAccents()` | Returns available names |
| `FlintUI:RegisterIcons(pack, icons)` | Adds icons to a Footagesus pack |
| `FlintUI:SetIconsType(type)` | Changes the default icon pack |
| `FlintUI:LoadIcons(options)` | Loads or reloads icons with `Module`, `Source`, `URL`, `Type`, or `Reload` |
| `FlintUI:Unload()` / `Destroy()` | Destroys all windows, key systems, notifications, and root UI |
| `FlintUI:CleanupOrphans(container?)` | Sweeps any orphaned managed or legacy FlintUI `ScreenGui` instances |
| `FlintUI:IsLoaded()` | Returns `true` when the library is initialized and mounted |

Exposed modules: `FlintUI.Theme`, `FlintUI.Icons`, `FlintUI.Haptic`, `FlintUI.Util`, `FlintUI.Signal`, `FlintUI.Services`, `FlintUI.Fonts`, `FlintUI.Primitives`, `FlintUI.Capabilities`.

## Footagesus Icons

FlintUI loads the Footagesus Icons v2 loader from:

`https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua`

Supported packs include `lucide`, `craft`, `geist`, `solar`, `sfsymbols`, and `gravity`. Use unprefixed names for the default pack or `pack:name` for a specific pack:

```lua
window:CreateTab({ Title = "Home", Icon = "lucide:house" })
tab:CreateToggle({ Title = "Music", Icon = "sfsymbols:music.note", Value = true })
tab:CreateButton({ Title = "Palette", Icon = "solar:palette-bold" })
```

Icons load asynchronously. Until the pack arrives, or if loading fails, FlintUI renders a clean text glyph fallback and automatically swaps in the real icon when the loader becomes ready. Multi-part icons such as Geist layered icons are rendered with per-part theme colors.

Custom icon packs can be registered at runtime:

```lua
FlintUI:RegisterIcons("myhub", {
    ["logo"] = "rbxassetid://1234567890",
    ["banner"] = {
        Image = "rbxassetid://1234567890",
        ImageRectSize = Vector2.new(128, 128),
        ImageRectPosition = Vector2.new(0, 0),
    },
})
```

Offline or injected module:

```lua
FlintUI:Init({
    Icons = {
        Module = myFootagesusIconsModule,
        Type = "lucide",
    },
})
```

Icon credits: Lucide Icons, Craft Icons, Geist Icons, Solar Icons, SF Symbols, Gravity UI Icons, and the Footagesus Icons loader.

## Themes and Accents

Themes: `macOS Dark`, `macOS Light`, `iOS Dark`, `iOS Light`, `Midnight`, `Aurora`, `Sunset`, `Mint`, `Violet`, `Graphite`.

Accents: `Blue`, `Indigo`, `Purple`, `Pink`, `Red`, `Orange`, `Yellow`, `Green`, `Mint`, `Teal`, `Cyan`, `Graphite`, `White`. Any hex color also works with `FlintUI:SetAccent("#FF7A00")`.

The theme is global to the library. `Window:SetTheme`, `Window:SetAccent`, and `FlintUI:ToggleTheme` update every live window, dialog, notification, and key system.

## Window

```lua
local window = FlintUI:Window({
    Title = "FlintUI",
    Subtitle = "Liquid Glass Hub",
    Icon = "lucide:sparkles",
    Size = Vector2.new(720, 500),
    MinSize = Vector2.new(560, 400),
    MaxSize = Vector2.new(1500, 1000),
    Radius = 24,
    SidebarWidth = 196,
    ProfilePanel = true,
    ProfileWidth = 224,
    ProfileGap = 12,
    Compact = false,
    Accent = "Blue",
    Theme = "macOS Dark",
    ToggleKey = Enum.KeyCode.RightShift,
    Dock = true,
    Resizable = true,
    Draggable = true,
    GlassBlur = true,
    Haptics = false,
    ReducedMotion = false,
    Responsive = true,
    User = {
        Enabled = true,
        Anonymous = false,
        OnClick = function()
            print("Profile clicked")
        end,
    },
    Config = {
        AutoSave = true,
        AutoLoad = true,
        Path = "FlintUI/settings.json",
    },
})
```

Window options:

| Option | Description |
| --- | --- |
| `Title`, `Subtitle`, `Icon`, `Author` | Header content |
| `Size`, `MinSize`, `MaxSize`, `Radius` | Window geometry in unscaled pixels |
| `SidebarWidth`, `Compact` / `SidebarOnlyIcon` | Sidebar layout, `Compact` uses an icon rail |
| `Responsive` | Automatically uses the compact layout below 760 px viewport width |
| `Scale` | Overrides automatic responsive scaling |
| `ProfilePanel` | Shows the left profile sidecar, default true |
| `ProfileWidth`, `ProfileGap` | Sidecar width and gap to the main window |
| `KeySystem` | Key gate table, `true` for the Init default, or `false` for keyless |
| `Key` | Manual key shown in the sidecar when no gate is used |
| `ToggleKey` | Key that opens and closes the window, `false` disables it |
| `Dock` | Shows a floating glass pill when closed |
| `Draggable`, `Resizable` | Enables titlebar drag and bottom-right resize |
| `GlassBlur` / `Blur` | Uses real `UIBlur` when supported |
| `ReducedMotion` | Disables ambient blob animation and shortens transitions |
| `Haptics` | Enables device haptics |
| `User` / `Profile` | Sidecar identity card, set `false` to hide |
| `Config` / `configuration` | `AutoSave`, `AutoLoad`, `Path` |
| `Opened` / `AutoOpen` | Set `false` to create the window hidden |
| `ShowSearch`, `ShowThemeToggle` | Titlebar action buttons |
| `Theme`, `Accent` | Applies theme and accent when the window is created |
| `Parent` | Custom ScreenGui parent |

Window methods:

| Method | Description |
| --- | --- |
| `Open(instant?)`, `Close(instant?)`, `Toggle()`, `Minimize()` | Visibility and dock control |
| `Destroy()`, `Unload()` | Full teardown, saves config when auto save is on |
| `SetTitle(text)`, `SetSubtitle(text)`, `SetIcon(icon)` | Header updates |
| `SetTheme(name)`, `SetAccent(accent)` | Theme updates |
| `SetSize(Vector2)`, `Center()` | Geometry |
| `ToggleMaximize()`, `Maximize()`, `Restore()` | Fits the window to the viewport |
| `CreateTab(props)` / `Tab(props)` | Creates a sidebar tab, auto selects the first unlocked tab |
| `SelectTab(tabOrName, noAnimation?)` / `Navigate` | Switches tabs |
| `CreateSection(props)` | Heading in the sidebar rail |
| `Tag(props)` | Pill in the titlebar, returns `SetTitle`, `SetText`, `SetColor`, `SetIcon`, `Remove` |
| `Dialog(props)` / `Popup(props)` | Modal dialog, opens by default unless `Open = false` |
| `Confirm(props)`, `Alert(props)` | Convenience dialogs |
| `OpenSearch()`, `CloseSearch()`, `Search()` | Command palette search across tabs and controls |
| `Get(flag)`, `Set(flag, value)` | Flag access |
| `Save(name?)`, `Load(name?)`, `Reset()` | Config profiles |
| `ListConfigs()`, `DeleteConfig(name)` | Config management |
| `Notify(props)` | Window bound notification shortcut |
| `Flags` | Live proxy table: read gives current value, write calls `Set` |
| `Config` | Live config handle with `AutoSave`, `AutoLoad`, `Path`, `Folder`, `Save`, `Load`, `Reset`, `List`, `Delete`, `SetPath` |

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

Every element is available as `tab:CreateX(props)` and `tab:X(props)`.

Tab methods: `Select`, `Deselect`, `SetTitle`, `SetDescription`, `SetIcon`, `SetBadge`, `Lock(reason)`, `Unlock`, `SetEnabled`, `IsLocked`, `SetVisible`, `Remove`, `ScrollToElement(element)`, and `OnSelect` signal.

## Elements

All value elements support `Set(value, silent?)`, `Reset()`, `SetEnabled(enabled, reason?)`, `Lock(reason?)`, `Unlock()`, `IsLocked()`, `SetVisible(visible)`, `SetTitle(text)`, `SetDescription(text)`, `SetIcon(icon)`, `SetTooltip(text)`, `Destroy()`, and an `OnChanged` signal. Every value element also exposes both `Value` and `value`. Pass `Tooltip = "text"` to any element to attach a hover tooltip.

Flags are derived automatically from the title when `Flag` is omitted. Set `Flag = false`, `Save = false`, or `ForgetState = true` to disable persistence.

### Tab and Sub-Tab

```lua
local home = window:CreateTab({ Title = "Home", Icon = "lucide:house" })

local general = home:CreateSubTab({ Title = "General", Icon = "lucide:home" })
local advanced = home:CreateSubTab({ Title = "Advanced", Icon = "lucide:settings" })

general:CreateToggle({ Title = "Auto Sprint", Flag = "AutoSprint" })
advanced:CreateSlider({ Title = "FOV", Min = 60, Max = 120, Value = 90, Flag = "FOV" })
advanced:Select()
```

Sub-tabs are secondary navigation rows inside a tab. Each one has its own element stack and animated accent indicator. Methods: `Select(noAnimation?)`, `Destroy()`, `OnSelect`, plus every `CreateX` element method.

### Section

```lua
local section = tab:CreateSection({
    Title = "Gameplay",
    Icon = "lucide:gamepad-2",
    Collapsible = true,
    Collapsed = false,
    Flag = "GameplayCollapsed",
})
```

Collapsing a section hides every following element until the next section. Methods: `Open`, `Close`, `Toggle`, `SetCollapsed(value, silent?)`, `Set(value)`, `IsCollapsed`.

### Groupbox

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

### Scrolling Frame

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

### SearchBar, ThemeManager, ConfigManager

```lua
local search = tab:CreateSearchBar({ Placeholder = "Filter controls..." })
search:Set("fov")
search:Clear()

local themes = tab:CreateThemeManager({ Title = "Theme Manager" })
themes.ThemeDropdown:Set("macOS Light", true)

local configs = tab:CreateConfigManager({ Title = "Config Manager" })
configs:Refresh()
```

`SearchBar` filters visible sibling elements in real time. `ThemeManager` bundles theme, accent, hex accent, and light/dark controls. `ConfigManager` bundles profile name input, saved profiles dropdown, Save, Load, Refresh, Delete, Reset, and Auto Save.

### Text and display

```lua
tab:CreateParagraph({ Title = "About", Content = "Body text", Icon = "lucide:info" })
tab:CreateLabel({ Text = "Section caption", Uppercase = true, TextColor = "TextMuted", TextSize = 11 })
tab:CreateDivider({ Text = "or", Spacing = 8 })
tab:CreateDivider({ Line = false, Spacing = 16 })
tab:CreateSeparator({ Orientation = "Vertical", Height = 24 })
tab:CreateSpace({ Height = 8 })
tab:CreateBadge({ Title = "New", Icon = "lucide:sparkles" })
```

`CreateSeparator` is an alias for `CreateDivider`. Vertical separators work inside `HStack` and horizontal groups.

### Tooltip

```lua
local toggle = tab:CreateToggle({
    Title = "Auto Sprint",
    Tooltip = "Runs faster while moving forward",
    Flag = "AutoSprint",
})

toggle:SetTooltip("Updated explanation")
window:AttachTooltip(someInstance, "Custom hover text")
```

Tooltips wait briefly before appearing, follow the cursor, clamp to the viewport, and scale in smoothly.

### Button and ButtonGroup

```lua
local button = tab:CreateButton({
    Title = "Run Action",
    Description = "Optional description",
    Icon = "lucide:play",
    Variant = "Primary",
    OnClick = function(handle)
        print("clicked", handle.Title)
    end,
})

tab:CreateButtonGroup({
    Actions = {
        { Title = "Copy", Icon = "lucide:copy", OnClick = function() end },
        { Title = "Reset", Icon = "lucide:rotate-ccw", Style = "Danger", OnClick = function() end },
    },
})
```

Button variants: `Glass` (default), `Primary`, `Secondary`, `Ghost`, `Danger`, `Success`. Button methods: `SetTitle`, `SetDescription`, `SetIcon`, `SetEnabled`, `Lock`, `Unlock`, `IsLocked`, `SetVisible`, `Destroy`.

### Toggle and Checkbox

```lua
local toggle = tab:CreateToggle({
    Title = "Auto Sprint",
    Description = "Run faster automatically",
    Icon = "lucide:zap",
    Value = false,
    Flag = "AutoSprint",
    OnSwitch = function(enabled) end,
})

local checkbox = tab:CreateCheckbox({
    Title = "Streamer Mode",
    Value = false,
    Flag = "StreamerMode",
    OnToggle = function(enabled) end,
})
```

`CreateSwitch` is an alias for `CreateToggle`. Methods: `Set`, `Toggle`, `Get`, `Reset`.

### Slider

```lua
local slider = tab:CreateSlider({
    Title = "Field of View",
    Description = "Camera zoom",
    Min = 60,
    Max = 120,
    Step = 1,
    Value = 90,
    Suffix = "°",
    Decimals = 0,
    Format = nil,
    Flag = "FieldOfView",
    OnChange = function(value, dragging) end,
})
```

Also accepts `Range = { min, max }`. Methods: `Set(value, silent?, dragging?)`, `SetMin(value)`, `SetMax(value)`, `Get`, `Reset`. Pointer dragging works with mouse and touch, with a spring knob and live readout.

### Input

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
    Pattern = nil,
    Validate = function(text)
        return true
    end,
    MultiLine = false,
    ClearOnFocus = false,
    InputIcon = "lucide:hash",
    Flag = "MaxPlayers",
    OnChange = function(value, enterPressed) end,
})
```

`input:Set(value, silent?)` returns `ok, reason`. Invalid values keep the previous value and show an inline error. `CreateTextbox` is an alias for `CreateInput`.

### Dropdown

```lua
local dropdown = tab:CreateDropdown({
    Title = "Quality",
    Options = { "Low", "Medium", "High", "Ultra" },
    Selected = "High",
    Flag = "Quality",
    OnChange = function(value) end,
})

local multi = tab:CreateDropdown({
    Title = "Modules",
    Options = {
        "ESP",
        "Speed",
        { Title = "Auto Farm", Value = "AutoFarm", Icon = "lucide:sprout" },
    },
    Selected = { "ESP" },
    Multi = true,
    Searchable = true,
    Placeholder = "None selected",
    AllowNone = true,
    MaxVisible = 5,
    Flag = "Modules",
    OnChange = function(value) end,
})
```

Single select values are strings. Multi select values are arrays of strings. Methods: `Open()`, `Close()`, `Set(value, silent?)`, `Select`, `Refresh(options)`, `Get`. `CreateMultiDropdown` creates a `Dropdown` with `Multi = true`.

### Colorpicker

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

The picker expands inline with a saturation and value square, hue bar, alpha bar, hex input, and preset swatches. Methods: `Set(color, transparency?, silent?)`, `SetOpen(open)`, `Get()`, `GetTransparency()`, `Reset()`. `Set` also accepts `{ Color = "#0A84FF", Transparency = 0.2 }`.

### Keybind

```lua
local keybind = tab:CreateKeybind({
    Title = "Toggle Menu",
    Value = Enum.KeyCode.RightShift,
    Hold = false,
    HoldThreshold = 0.2,
    IgnoreKeyCodes = {},
    AllowConflicts = false,
    Flag = "MenuKey",
    OnKeyCode = function(key) end,
    OnChanged = function(key) end,
})
```

Click the key pill, then press a key or mouse button 2 or 3. Escape cancels, Backspace or Delete clears. Conflicting bindings are rejected with a notification. `Hold = true` calls `OnKeyCode(true)` after the threshold and `OnKeyCode(false)` on release. Methods: `Set(key, silent?)`, `Get()`, `IsRecording()`.

### Progress

```lua
local progress = tab:CreateProgress({
    Title = "Download",
    Description = "Optional description",
    Range = { 0, 100 },
    Value = 35,
    Steps = nil,
    Indeterminate = false,
    Text = nil,
    ShowValue = true,
    Icon = "lucide:cloud-download",
    Format = function(value, min, max)
        return tostring(value) .. " of " .. tostring(max)
    end,
})
```

Methods: `Set(value, silent?)`, `SetRange(min, max)`, `SetText(text)`, `SetIndeterminate(state)`, `Get()`, `GetPercentage()`. `Steps = 5` draws a segmented bar and defaults the range to 0 through 5.

### Code and Console

```lua
local code = tab:CreateCode({
    Title = "Example",
    Code = "print('hello')",
    CodeSize = 13,
    CanCopy = true,
    MaxHeight = 240,
})
code:SetCode("print('updated')")
code:SetTitle("Updated")

local console = tab:CreateConsole({
    Title = "Event Log",
    Text = "Ready",
    Height = 140,
    Follow = true,
    MaxLines = 200,
})
console:Append("line one\nline two")
console:Set("replacement")
console:Clear()
local text = console:Get()
local copied = console:Copy()
```

### Image and Viewport

```lua
local image = tab:CreateImage({
    Image = "rbxassetid://1234567890",
    Height = 180,
    AspectRatio = 1.6,
    Caption = "Preview",
    ScaleType = Enum.ScaleType.Crop,
    OnClick = function() end,
})

local viewport = tab:CreateViewport({
    Object = workspace.SomeModel,
    Height = 170,
    Interactive = true,
})
```

Image methods: `Set(image)`, `SetHeight(height)`, `SetAspectRatio(ratio)`. Viewport methods: `SetObject(object)`, `SetHeight(height)`, `Focus()`. Interactive viewports rotate with mouse or touch drag.

### Stat

```lua
local stat = tab:CreateStat({
    Title = "Kills",
    Description = "This session",
    Value = 128,
    Prefix = "",
    Suffix = "",
    Decimals = 0,
    Icon = "lucide:crosshair",
    Trend = "+12%",
    TrendColor = "Success",
    Format = nil,
})
stat:Set(130)
```

Methods: `Set(value, animate?)`, `Get()`, `SetTitle`, `SetDescription`.

### Group, HStack, VStack, Accordion

```lua
local grid = tab:CreateGroup({ Background = false })
local left = grid:CreateGroup({ Direction = "Vertical", Background = true })
left:CreateToggle({ Title = "Aimbot", Flag = "LoadoutAimbot" })
left:CreateToggle({ Title = "Triggerbot", Flag = "LoadoutTriggerbot" })
local right = grid:CreateGroup({ Direction = "Vertical", Background = true })
right:CreateToggle({ Title = "ESP", Flag = "LoadoutESP" })

local row = tab:CreateHStack()
row:CreateButton({ Title = "Copy", OnClick = function() end })
row:CreateButton({ Title = "Clear", OnClick = function() end })

local stack = tab:CreateVStack()
stack:CreateLabel({ Text = "Stacked label" })

local accordion = tab:CreateAccordion({
    Title = "Advanced",
    Description = "Nested controls",
    Icon = "lucide:settings-2",
    Opened = false,
    Flag = "AdvancedOpen",
})
accordion:CreateSlider({ Title = "Smoothing", Range = { 0, 100 }, Value = 40, Flag = "Smoothing" })
accordion:Open()
```

Containers expose the same element methods as tabs: `Section`, `Paragraph`, `Text`, `Label`, `Divider`, `Space`, `Badge`, `Stat`, `Progress`, `Code`, `Console`, `Image`, `Viewport`, `Button`, `ButtonGroup`, `Custom`, `Switch`, `Toggle`, `Checkbox`, `Slider`, `Input`, `Colorpicker`, `Keybind`, `Dropdown`, `Accordion`, `Group`, `HStack`, `VStack`, plus `CreateX` aliases.

`HStack` distributes child cards evenly across one row. `Group` uses a vertical stack by default; `Direction = "Horizontal"` lays children side by side.

### Custom

```lua
local custom = tab:CreateCustom({
    Title = "Counter",
    Description = "Any Roblox instances",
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

Custom controls have `Value`, `value`, `Set(value, silent?)`, `Connect(signal, callback)`, `Reset()`, and the standard lock and visibility methods.

## Config and Flags

- Flags derive from the element title automatically. `"Field of View"` becomes `FieldOfView`.
- Duplicate derived flags get numeric suffixes automatically.
- `window.Flags` reads and writes live controls.
- `window:Save(name?)` writes the default config path or a named profile under `FlintUI/configs/<window>/<name>.json`.
- `window:Load(name?)` restores values and fires callbacks so scripts can reapply settings.
- `AutoSave` debounces writes by 350 ms. `AutoLoad` applies saved values after controls are created.
- Named profiles can be listed and deleted with `ListConfigs` and `DeleteConfig`.

File access uses native `writefile`, `readfile`, `isfile`, `isfolder`, `makefolder`, `delfile`, and `listfiles` when present. Without a native filesystem, FlintUI keeps configs in memory for the session.

## Notifications, Dialogs, and Search

```lua
local notification = FlintUI:Notify({
    Title = "Saved",
    Content = "Settings written to disk.",
    Icon = "lucide:check-circle",
    Variant = "Success",
    Duration = 5,
    Actions = {
        { Title = "Dismiss", Style = "Secondary" },
    },
})
notification:Hide()

window:Dialog({
    Title = "Welcome",
    Content = "Modal copy",
    Icon = "lucide:sparkles",
    Actions = {
        { Title = "Later", Style = "Secondary" },
        { Title = "Continue", Style = "Primary", OnClick = function(dialog) end },
    },
})

window:Confirm({
    Title = "Reset everything?",
    Content = "This cannot be undone.",
    Danger = true,
    ConfirmTitle = "Reset",
    OnConfirm = function() end,
    OnCancel = function() end,
})

window:Alert({ Title = "Heads up", Content = "Body" })
window:OpenSearch()
```

Notification variants: `Accent`, `Info`, `Success`, `Warning`, `Error`, `Danger`. Notifications pause their timer and progress bar while hovered, support `Duration = 0` for persistent cards, and keep at most five live cards by default.

Dialogs close on backdrop click when `Dismissable` is true (default) and on Escape. Pressing Escape closes the topmost dialog first, then search.

## Key System

The key system is optional. Omit `KeySystem` and the hub runs keyless. Pass a `KeySystem` table to `FlintUI:Window` to gate that window, or to `FlintUI:Init` to gate every window by default.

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
        GetKey = "https://github.com/watereater5558-bytecode/FlintUI",
        RememberKey = true,
        KeyPath = "FlintUI/key.txt",
        MaxAttempts = 5,
        Cooldown = 15,
    },
})
```

The window stays hidden until a valid key is accepted, then opens automatically. The accepted key is stored in `window.Key` and shown in the profile sidecar under License Key. `KeySystem = true` on a window uses the Init default. `KeySystem = false` forces keyless mode for that window.

Standalone modal for scripts that want to gate before creating UI:

```lua
local keySystem = FlintUI:KeySystem({
    Title = "FlintUI Access",
    Author = "Protected script hub",
    Body = "Enter your license key to continue.",
    Icon = "lucide:shield-check",
    Placeholder = "Enter your key",
    ButtonTitle = "Unlock",
    Footer = "FlintUI Key System",
    Keys = { "FLINT-DEMO-2026" },
    OnKey = nil,
    Validate = nil,
    GetKey = "https://example.com/get-key",
    RememberKey = true,
    AutoRemember = true,
    KeyPath = "FlintUI/key.txt",
    MaxAttempts = 5,
    Cooldown = 15,
    CanClose = true,
    Blur = true,
    ReducedMotion = false,
    Width = 430,
    Theme = nil,
    Accent = nil,
    KeepOpenOnSuccess = false,
    OnSuccess = function(key) end,
    OnFail = function(key, message) end,
    OnClose = function() end,
})

if not keySystem:Wait() then
    return
end
```

Validation priority:

1. `Validate(key)` returns `true` or `false, message`. It may yield for async checks.
2. `OnKey(key)` returns `true` or `false, message`.
3. `Keys` contains the accepted plain strings.

Key system options:

| Option | Description |
| --- | --- |
| `Keys` / `Key` | Accepted plain strings |
| `OnKey`, `Validate` | Custom validation callbacks |
| `GetKey` | String or function. Clicking Get Key copies it to the clipboard |
| `RememberKey` / `Remember` | Default state of the remember toggle |
| `AutoRemember` | Tries a stored key at launch and unlocks silently when valid |
| `KeyPath` | Storage path, defaults to `FlintUI/key.txt` |
| `MaxAttempts`, `Cooldown` | Failed attempts before a timed lockout |
| `CanClose` | Shows the close button, default true |
| `KeepOpenOnSuccess` | Keeps the success state visible instead of auto hiding |
| `OnSuccess` / `OnUnlock`, `OnFail`, `OnClose` | Lifecycle callbacks |
| `Thumbnail` | Image string or `{ Image, Height }` |
| `Blur`, `ReducedMotion`, `Width`, `Theme`, `Accent` | Presentation options |

Fields and methods: `Unlocked`, `Checking`, `Closed`, `Attempts`, `LockUntil`, `KeyBox`, `SubmitButton`, `Status`, `Submit()`, `Open()`, `Close()`, `SetKey(key)`, `Reset()`, `Wait()`, `Destroy()`, and the `UnlockedSignal` signal.

`Wait()` yields until the modal unlocks. If the key system is destroyed before unlocking, `Wait()` returns `false`.

Security note: any client side key check can be bypassed by a determined user. darklua minification raises effort but is not security. For paid access or valuable features, validate keys on a server you control and keep the client check as a convenience gate.

## Styling Notes

- Glass surfaces use a translucent tint, a top sheen, an outer highlight rim, an inner dark edge, ambient color blobs, and a soft shadow.
- When `Instance.new("UIBlur")` succeeds, FlintUI adds a real blurred backdrop behind windows and key system cards and fades it with the window animation.
- When `Instance.new("UIShadow")` succeeds, cards and windows use native soft shadows. Otherwise windows use a translucent offset shadow layer.
- All animations are driven by `TweenService` or short event driven tasks. There are no per-frame render loops.
- Touch and mouse input share the same pointer pipeline for dragging, resizing, sliders, color pickers, and interactive viewports.

## Project Layout

```text
FlintUI/
  .darklua.json
  .darklua.min.json
  default.project.json
  flintui.yml
  selene.toml
  stylua.toml
  rokit.toml
  package.json
  scripts/build.mjs
  src/
    init.luau
    core/
      Anim.luau
      Capabilities.luau
      Config.luau
      Filesystem.luau
      Fonts.luau
      Haptic.luau
      Icon.luau
      Icons.luau
      Pointer.luau
      Services.luau
      Signal.luau
      Theme.luau
      Themes.luau
      Util.luau
    ui/
      KeySystem.luau
      Notification.luau
      Primitives.luau
      Tab.luau
      Tooltip.luau
      Window.luau
    elements/
      Actions.luau
      Base.luau
      Checkbox.luau
      Colorpicker.luau
      Containers.luau
      Display.luau
      Dropdown.luau
      Extras.luau
      Input.luau
      Keybind.luau
      Layout.luau
      Managers.luau
      Section.luau
      Slider.luau
      Toggle.luau
      init.luau
    examples/
    CDNExample.client.luau
    Example.client.luau
    KeySystem.client.luau
  docs/
    .vitepress/
    guide/
    elements/
    index.md
    examples.md
    changelog.md
  tests/
    harness.luau
    smoke.luau
    interactions.luau
    edge.luau
    profile_key.luau
    v120_features.luau
    v130_features.luau
  dist/
    FlintUI.luau
    FlintUI.min.luau
```

## Testing and Quality

```bash
npm run build
npm run lint
npm run test
```

- `tests/smoke.luau` exercises every element, theme switching, icons, config save and load, dialogs, search, notifications, maximize and restore, dock behavior, key system success and remember flow.
- `tests/interactions.luau` exercises pointer drag for sliders and windows, resizing, keybind recording and conflicts, hold mode, color picker math, dialog and notification actions, cooldown, and auto load on a fresh window.
- `tests/smoke.luau glass` runs the same suite with `UIBlur` and `UIShadow` enabled.
- `tests/smoke.luau glass min` runs the same suite against the minified production bundle.
- `tests/edge.luau` covers the compact phone layout, icon fallback replacement after a late icon module load, and viewport changes.
- `tests/profile_key.luau` covers compact defaults, the profile sidecar layout, identity fields, HWID resolution, hidden key row when keyless, optional `KeySystem` gating, unlock propagation, and key persistence.
- `tests/v120_features.luau` covers anti-UI duplication, lifecycle cleanup, the v1.2.0 elements, and regression fixes.
- `tests/v130_features.luau` covers the dark mode profile sidecar gradient fix, safe gradient fills, tooltips, sub-tabs, groupbox, scrolling frame, search bar, theme manager, config manager, and the new aliases.
- The test harness mocks Roblox instances, services, tweens, and input so the bundled library runs under Lune without Roblox Studio.

## License

MIT. See `LICENSE`.
