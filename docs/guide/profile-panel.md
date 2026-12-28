# Profile Panel

The profile sidecar is a separate glass panel attached to the left side of the main window. It replaces the old user card that sat at the bottom of the sidebar.

## What it shows

- Roblox avatar headshot with an accent glass ring
- Display name and `@username`
- Online status pill
- User ID
- HWID
- License key, only when a key exists

Each info row has its own copy button. Copying a value uses the executor clipboard and flashes a check icon.

## Keyless and keyed behavior

The sidecar always shows account details when a Roblox player is available. The License Key row is hidden by default.

| State | License Key row |
| --- | --- |
| No key system and no stored key | Hidden |
| Key system unlocked | Visible with the accepted key |
| Key passed manually with `Key = "..."` | Visible |
| Anonymous mode | Hidden |
| `KeySystem = false` on a fresh session | Hidden |

If a standalone `FlintUI:KeySystem` unlocks while a keyless window is open, the sidecar receives the key through `Library.KeyChanged` and reveals the row automatically.

## HWID resolution

`Util.GetHWID()` resolves the hardware ID in this order:

1. `gethwid()`
2. `get_hwid()`
3. `hwid()`
4. `syn.get_hwid()`
5. `game:GetService("RbxAnalyticsService"):GetClientId()`
6. Fallback string `Unavailable`

The result is cached for the session. Copying `Unavailable` is disabled.

## Options

```lua
local window = FlintUI:Window({
	Title = "My Hub",
	ProfilePanel = true,
	ProfileWidth = 224,
	ProfileGap = 12,
	User = {
		Enabled = true,
		Anonymous = false,
		OnClick = function()
			print("Profile clicked")
		end,
	},
})
```

| Option | Default | Description |
| --- | --- | --- |
| `ProfilePanel` | `true` | Shows the sidecar on desktop |
| `ProfileWidth` | `224` | Sidecar width |
| `ProfileGap` | `12` | Gap between sidecar and main window |
| `User.Enabled` | `true` | Enables the sidecar |
| `User.Anonymous` | `false` | Hides personal fields |
| `User.OnClick` | `nil` | Callback when the avatar is clicked |
| `Key` | `nil` | Manual key to display without a gate |

The sidecar is disabled automatically in compact mode and when no LocalPlayer is available.

## Runtime methods

```lua
window.User:SetEnabled(false)
window.User:SetEnabled(true)

window.User:SetAnonymous(true)
window.User:SetAnonymous(false)
```

`SetAnonymous(true)` changes the name to `Anonymous`, the handle to `@anonymous`, and replaces User ID, HWID, and the key with `Hidden` or hides the key row. The avatar falls back to the user icon.

## Accessing fields

| Field | Description |
| --- | --- |
| `window.ProfilePanel` | Sidecar frame or `nil` when disabled |
| `window.ProfileNameLabel` | Display name label |
| `window.ProfileHandleLabel` | Username label |
| `window.ProfileUserIdCard` | User ID card handle with `SetValue` |
| `window.ProfileHwidCard` | HWID card handle with `SetValue` |
| `window.ProfileKeyCard` | Key card handle with `SetValue` |
| `window.ProfileAvatarImage` | Avatar ImageLabel |
| `window.Key` | Key currently shown in the sidecar |

## Layout details

The sidecar is parented to the window stage at `x = -(ProfileWidth + ProfileGap)`, with the same height as the main window. It stays fully opaque and animates its scale with the main shell when the window opens or closes. Drag clamping reserves the sidecar width so the full assembly stays on screen. Maximizing hides the sidecar and restoring brings it back.

The sidecar uses a scrolling content column, so long HWIDs or keys wrap and remain reachable on short windows.
