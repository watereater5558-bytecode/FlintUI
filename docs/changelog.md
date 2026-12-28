# Changelog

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
