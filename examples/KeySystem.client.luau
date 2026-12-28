local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BUNDLE_URL =
	"https://raw.githubusercontent.com/watereater5558-bytecode/FlintUI/refs/heads/main/dist/FlintUI.min.luau?v=1.0.1"

local FlintUI
local packaged = ReplicatedStorage:FindFirstChild("FlintUI")
if packaged then
	FlintUI = require(packaged)
else
	FlintUI = loadstring(game:HttpGet(BUNDLE_URL))()
end

FlintUI:Init({
	Theme = "macOS Dark",
	Accent = "Blue",
	Icons = { Enabled = true, Type = "lucide" },
})

local keySystem = FlintUI:KeySystem({
	Title = "FlintUI Access",
	Author = "Protected script hub",
	Body = "Enter your license key to continue. The demo key is FLINT-DEMO-2026. A valid key can be remembered on this device and will unlock automatically next launch.",
	Icon = "lucide:shield-check",
	Placeholder = "Enter your key",
	ButtonTitle = "Unlock Hub",
	Keys = { "FLINT-DEMO-2026" },
	GetKey = "https://example.com/flintui-key",
	RememberKey = true,
	AutoRemember = true,
	KeyPath = "FlintUI/key.txt",
	MaxAttempts = 5,
	Cooldown = 15,
	CanClose = false,
	OnSuccess = function(key)
		print("FlintUI unlocked with key:", key)
	end,
	OnFail = function(_, message)
		print("Key rejected:", message or "Invalid key")
	end,
})

if not keySystem:Wait() then
	return
end

local window = FlintUI:Window({
	Title = "FlintUI",
	Subtitle = "Unlocked Hub",
	Icon = "lucide:sparkles",
	ToggleKey = Enum.KeyCode.RightShift,
	Config = {
		AutoSave = true,
		AutoLoad = true,
		Path = "FlintUI/unlocked-example.json",
	},
})

window:Tag({ Title = "Licensed", Icon = "lucide:badge-check" })
local main = window:CreateTab({ Title = "Main", Icon = "lucide:house" })
main:Paragraph({
	Title = "Access granted",
	Content = "The key system unlocked this window. Replace the demo key with your own validation callback or server backed check.",
	Icon = "lucide:unlock",
})
main:CreateToggle({
	Title = "Auto Farm",
	Description = "Example licensed feature",
	Icon = "lucide:sprout",
	Flag = "AutoFarm",
})
main:CreateSlider({
	Title = "Speed",
	Min = 16,
	Max = 200,
	Value = 32,
	Suffix = " studs",
	Icon = "lucide:gauge",
	Flag = "Speed",
})
main:CreateButton({
	Title = "Lock Window Again",
	Icon = "lucide:lock",
	Style = "Danger",
	OnClick = function()
		window:Destroy()
		FlintUI:KeySystem({
			Title = "FlintUI Access",
			Author = "Protected script hub",
			Body = "Enter your key again to reopen the hub.",
			Icon = "lucide:shield-check",
			Keys = { "FLINT-DEMO-2026" },
			RememberKey = true,
			KeyPath = "FlintUI/key.txt",
		})
	end,
})
