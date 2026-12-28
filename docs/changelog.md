# Changelog

## 1.3.0

### Dark Mode Profile Fix
- Fixed profile sidecar contents rendering nearly black in dark themes. The panel gradient was attached directly to the sidecar `CanvasGroup`, so its `UIGradient` multiplied every child. The gradient now lives on a dedicated `GradientBg` child frame and the `CanvasGroup` renders only content.
- Added `Primitives.GradientFill` and `Primitives.AddGradientBackground` so gradient surfaces keep a white base color and never double multiply theme colors.
- Applied the safe gradient fill to the window backdrop, main panel, profile sidecar, dialogs, search palette, key system card, progress bars, sliders, range sliders, segmented indicators, sparklines, and notification bars.
- Refined macOS Dark glass tint and opacity for stronger contrast in dark mode.
- Added top specular highlights to the main panel, profile sidecar, dialogs, and search palette.

### New Elements
- Added `SubTab` (`CreateSubTab` / `SubTab`): secondary navigation inside a tab with an animated accent indicator and its own element stack.
- Added `Groupbox` (`CreateGroupbox`): bordered glass container with header icon, badge, and optional collapsible body.
- Added `ScrollingFrame` (`CreateScrollingFrame`): fixed-height scroll area with a custom fading thumb, `SetHeight`, `ScrollToTop`, and `ScrollToBottom`.
- Added `Tooltip`: pass `Tooltip = "text"` to any element, update it with `SetTooltip(text)`, or call `window:AttachTooltip(target, text)`.
- Added `SearchBar` (`CreateSearchBar`): real-time filter for sibling elements with a clear button and `OnChange` callback.
- Added `ThemeManager` (`CreateThemeManager`): prebuilt theme dropdown, accent dropdown, custom hex input, and light/dark toggle.
- Added `ConfigManager` (`CreateConfigManager`): prebuilt profile name input, saved profiles dropdown, Save, Load, Refresh, Delete, Reset, and Auto Save toggle.
- Added aliases: `Separator` for `Divider` with vertical orientation support, `MultiDropdown` for `Dropdown` with `Multi = true`, and `Textbox` for `Input`.
- Added `tests/v130_features.luau` covering the dark mode fix and every new element.

### Fixes
- Fixed `SubTab` field names colliding with element methods such as `Button` and `Label`.
- Fixed `Groupbox` and `ScrollingFrame` containers leaking an internal layout frame and ignoring visibility toggles.
- Added teardown for sub-tab elements when a tab is destroyed.

## 1.2.0

### Anti-UI Duplication & Lifecycle
- Added an automatic anti-UI duplication guard. Re-executing FlintUI cleanly calls `Unload()` on any previous live instance in `getgenv()` / `_G` and sweeps orphaned managed or legacy `ScreenGui` instances so duplicate UIs and ghost keybinds never stack.
- Tagged every created `ScreenGui` (root, notifications, windows, and key systems) with `FlintUI_Managed` and `FlintUI_InstanceId` attributes via `Library:TagScreenGui`.
- Added `PreventDuplicate` (default `true`), `SingleWindow`, `Library:CleanupOrphans()`, `Library:IsLoaded()`, and `Library:Destroy()`.
- Added `ReplaceExisting` window option to replace an existing window with the same `Title` or `Id`.

### New UI Elements
- Added `Segmented` (`CreateSegmented`): animated sliding glass pill segmented control.
- Added `Chips` (`CreateChips`): single or multi-select pill chips row with wrapping.
- Added `Stepper` (`CreateStepper`): numeric `− [value] +` stepper with direct editing and min/max bounds.
- Added `Callout` (`CreateCallout`): tinted liquid-glass status banner with glowing left bar, optional dismiss, and action button.
- Added `KeyValue` (`CreateKeyValue`): two-column metadata row with optional copy button.
- Added `RangeSlider` (`CreateRangeSlider`): dual-thumb min/max interval slider with JSON persistence.
- Added `Sparkline` (`CreateSparkline`): compact live bar graph card with automatic readout.

### UI Layout & Visual Upgrades
- Added top specular edge highlights (`Primitives.TopHighlight`) across windows, profile sidecar, dialogs, notifications, and key systems.
- Added a glowing left active indicator bar on selected sidebar tabs and improved tab icon/badge layout coordination.
- Added a compact window status footer (`ShowFooter = true`) with status dot, version label, and toggle hotkey pill.
- Added a left accent indicator strip on notifications and clamped notification width on narrow viewports.
- Added `User:AddRow(...)` for custom profile sidecar rows and `Window:Toast(props)` shortcut.
- Added `Tab:Clear()` and `Tab:GetElements()`, `Input` `Password` masking with reveal toggle, `Dropdown` option descriptions and `Clear()`, and `Stat:SetTrend()`.
- Added Enter-to-activate top result in command search, `KeySystem` remaining attempts indicator, and smooth sliding indeterminate progress bar.

### Bug Fixes & Optimizations
- Fixed `Keybind` hold mode releasing on any keyboard key instead of only the bound key.
- Fixed `Window:ToggleMaximize()` leaving the window off-center if dragged prior to maximizing.
- Fixed `Window` failing to rescale when the Roblox viewport size changes.
- Fixed `Accordion` clipping expanded nested dropdowns/colorpickers/accordions and added `OnChanged` callback support.
- Fixed missing `Secondary` and `Success` variants in `Actions.Button` and added lazy `SetIcon` / `SetDescription`.
- Fixed `Actions.ButtonGroup` ignoring collapsible section visibility.
- Fixed `Primitives.Button:SetStyle()` reverting on subsequent theme switches.
- Fixed `KeySystem:Close()` potentially leaving `Wait()` yielding indefinitely and overlapping long `GetKey` buttons.
- Fixed `Dropdown:Refresh()` not lazily creating search UI when options grow past 6, and preserved scroll position during multi-select toggles.
- Fixed `Avatar` shadow clipping in the profile sidecar and `Dialog` ZIndex stacking on nested/reopened dialogs.
- Fixed `Window:Destroy()` auto-saving even when no control values were changed.
- Switched `Theme._Bindings` to weak keys and added per-update token caching, fast-path `Signal:Fire`, icon resolution caching, single-pass `Util.FormatNumber`, and `TweenInfo` caching in `Anim`.
- Added explicit `Theme:Cleanup` across destroyed cards, dropdown rows, search rows, dividers, and containers.
- Added `Util.Debounce` and `Util.Throttle`, and expanded offline icon fallback glyphs.
- Added `tests/v120_features.luau` covering anti-duplication, bug fixes, and all 7 new elements.

## 1.1.1

- Fixed the profile sidecar rendering nearly transparent or blank after the window opened. The sidecar now stays fully opaque and only animates its scale on open and close.
- Profile sidecar creation now sets `Visible` and `GroupTransparency` explicitly.
- Opening a window no longer depends on the sidecar visibility flag to keep it opaque.
- Test harness now treats `Visible` as `true` by default for GUI instances, matching Roblox behavior.
- Added checks that the sidecar stays opaque through open, close, reopen, and key unlock.

## 1.1.0

- Added the left profile sidecar panel with Roblox avatar, display name, username, user ID, HWID, and license key row.
- Moved the user profile out of the main sidebar. The sidebar now uses the full height for tabs.
- Added `ProfilePanel`, `ProfileWidth`, and `ProfileGap` window options.
- Added `User:SetEnabled` and `User:SetAnonymous` support for the sidecar.
- Added `Util.GetHWID()` with `gethwid`, `get_hwid`, `hwid`, `syn.get_hwid`, and `RbxAnalyticsService:GetClientId()` resolution.
- Added optional key gating through `KeySystem` on `FlintUI:Init` or `FlintUI:Window`. Omitting it keeps the UI keyless.
- Added `KeySystem = false` per window override and `KeySystem = true` to use the Init default.
- Windows now stay hidden until their key gate unlocks, then open automatically.
- Accepted keys propagate through `Library.KeyChanged` so keyless windows reveal the key row if a standalone key system unlocks later.
- Reduced the default main window from `820 x 560` to `720 x 500`, radius `24`, sidebar `196`, scale cap `1.08`.
- Added full assembly clamping so drag and resize keep both the main window and sidecar on screen.
- Maximize hides the sidecar and restore brings it back.
- Added the VitePress documentation site under `docs/`.
- Added `tests/profile_key.luau` covering profile fields, anonymous mode, optional key gates, and keyless overrides.

## 1.0.2

- Fixed icons never appearing by parenting the icon frame to its target parent.
- Fixed selected tab pills being forced fully opaque.
- Replaced flat ambient circles with soft full-size accent glows.
- Tightened macOS dark, macOS light, and iOS dark glass opacity.
- Moved paragraph icons inline with their titles.

## 1.0.1

- Removed invalid `ImageTransparency` assignment on the icon grip frame.
- Corrected raw loader URLs to the repository root layout.
- Added a test harness guard that rejects `Image*` properties on non-image instances.

## 1.0.0

- Initial release with 33 Luau source files, darklua readable and minified bundles, 10 themes, 13 accents, Footagesus Icons integration, config persistence, notifications, dialogs, search, and key system.
