# Key System

The key system is optional. Omit `KeySystem` and FlintUI stays keyless. Add a `KeySystem` table to `FlintUI:Init` or `FlintUI:Window` to enable the gate.

## Window gate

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

The window is created hidden while the gate is pending. `Window:Open()` is blocked until the key is accepted. On success:

- The window opens automatically.
- `window.Key` stores the accepted key.
- The profile sidecar shows the key under License Key.
- The library stores `FlintUI.Key` and marks `FlintUI.KeySystemUnlocked = true`.

Later windows reuse the unlocked state and skip the modal.

## Init default

Set a default key system once for every window:

```lua
FlintUI:Init({
	KeySystem = {
		Title = "FlintUI Access",
		Keys = { "FLINT-DEMO-2026" },
		RememberKey = true,
		KeyPath = "FlintUI/key.txt",
	},
})
```

Override per window:

```lua
local keyless = FlintUI:Window({ Title = "Tools", KeySystem = false })
local defaultGate = FlintUI:Window({ Title = "Main", KeySystem = true })
```

`KeySystem = true` uses the Init default. `KeySystem = false` forces keyless mode for that window. If no Init default exists, `true` and `nil` both mean keyless.

## Standalone modal

The standalone modal still works for scripts that want to gate before creating UI:

```lua
local keySystem = FlintUI:KeySystem({
	Title = "FlintUI Access",
	Author = "Protected script hub",
	Body = "Enter the demo key to continue.",
	Icon = "lucide:shield-check",
	Keys = { "FLINT-DEMO-2026" },
	RememberKey = true,
	KeyPath = "FlintUI/key.txt",
	MaxAttempts = 5,
	Cooldown = 15,
	CanClose = false,
	OnSuccess = function(key)
		print("Unlocked with", key)
	end,
})

if not keySystem:Wait() then
	return
end

local window = FlintUI:Window({ Title = "My Hub" })
```

After a standalone unlock, new windows show the key in the profile sidecar without re-gating.

## Validation priority

1. `Validate(key)` returns `true` or `false, message`. It may yield for async checks.
2. `OnKey(key)` returns `true` or `false, message`.
3. `Keys` contains accepted plain strings.

## Options

| Option | Description |
| --- | --- |
| `Keys` / `Key` | Accepted plain strings |
| `OnKey`, `Validate` | Custom validation callbacks |
| `GetKey` | String or function copied to clipboard by the Get Key button |
| `RememberKey` / `Remember` | Default state of the remember toggle |
| `AutoRemember` | Validates a stored key at launch and unlocks silently |
| `KeyPath` | Storage path, defaults to `FlintUI/key.txt` |
| `MaxAttempts`, `Cooldown` | Failed attempts before a timed lockout |
| `CanClose` | Shows the close button. Window gates default this to `false` |
| `KeepOpenOnSuccess` | Keeps the success state visible |
| `OnSuccess` / `OnUnlock`, `OnFail`, `OnClose` | Lifecycle callbacks |
| `Thumbnail` | Image string or `{ Image, Height }` |
| `Blur`, `ReducedMotion`, `Width`, `Theme`, `Accent` | Presentation options |

## Fields and methods

| Member | Description |
| --- | --- |
| `Unlocked` | `true` after a valid key |
| `Key` | Accepted key string |
| `Checking` | `true` while an async validator runs |
| `Closed` | `true` after `Close()` |
| `Attempts`, `LockUntil` | Failed attempts and cooldown timestamp |
| `Submit()` | Validates the current field value |
| `Open()`, `Close()`, `Destroy()` | Visibility and teardown |
| `SetKey(key)`, `Reset()` | Field helpers |
| `Wait()` | Yields until unlock. Returns `false` if destroyed first |
| `UnlockedSignal` | Fires with the key, or `nil` when destroyed |

## Security

Any client side key check can be bypassed. darklua minification raises effort but is not security. For paid access or valuable features, validate keys on a server you control and keep the client gate as a convenience layer.
