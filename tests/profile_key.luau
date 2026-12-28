local Harness = require("./harness")
local process = require("@lune/process")
local taskLib = require("@lune/task")

local passed = 0
local failed = 0
local function check(condition, message)
	if condition then
		passed += 1
	else
		failed += 1
		print("FAIL: " .. tostring(message))
	end
end

local harness = Harness.New()
local okLoad, FlintUI = xpcall(function()
	return Harness.Load(harness, "dist/FlintUI.luau")
end, debug.traceback)
if not okLoad then
	print("BUNDLE LOAD FAILED:\n" .. tostring(FlintUI))
	process.exit(1)
end
taskLib.wait(0.06)

local window = FlintUI:Window({
	Title = "Profile Test",
	Opened = false,
	Config = { AutoSave = false, AutoLoad = false },
})
taskLib.wait(0.04)
check(window.Size.X == 720 and window.Size.Y == 500, "default main window is smaller")
check(window.ProfilePanel ~= nil, "profile sidecar exists")
check(window.ProfilePanel.Parent == window.Stage, "profile sidecar lives in the window stage")
check(
	window.ProfilePanel.Position.X.Offset == -(window.ProfileWidth + window.ProfileGap),
	"profile sidecar sits to the left of the main window"
)
check(window.ProfilePanel.Size.X.Offset == window.ProfileWidth, "profile sidecar has fixed width")
check(window.UserCard == nil, "old sidebar user card is removed")
check(window.ProfileNameLabel.Text == "Test Player", "profile shows display name")
check(window.ProfileHandleLabel.Text == "@TestPlayer", "profile shows username")
check(window.ProfileUserIdCard.ValueLabel.Text == "12345", "profile shows user id")
check(window.ProfileHwidCard.ValueLabel.Text == "MOCK-HWID-1234-5678", "profile shows hwid")
check(window.ProfileKeyCard.Instance.Visible == false, "key row is hidden when keyless")
check(window.Offset.X > 0, "assembly starts centered with sidecar offset")

window.User:SetAnonymous(true)
check(window.ProfileNameLabel.Text == "Anonymous", "anonymous name shown")
check(window.ProfileUserIdCard.ValueLabel.Text == "Hidden", "anonymous hides user id")
check(window.ProfileHwidCard.ValueLabel.Text == "Hidden", "anonymous hides hwid")
window.User:SetAnonymous(false)
check(window.ProfileUserIdCard.ValueLabel.Text == "12345", "anonymous off restores user id")
check(window.ProfileKeyCard.Instance.Visible == false, "key row remains hidden for keyless window")
window:Open()
taskLib.wait(0.06)
check(window.Opened == true, "keyless window opens without key system")
check(window.ProfilePanel.GroupTransparency == 0, "profile sidecar stays fully opaque after open")
check(window.ProfileScale.Scale == 1, "profile sidecar scales to full size after open")
window:Close(true)
taskLib.wait(0.06)
check(window.ProfilePanel.GroupTransparency == 0, "closing does not leave sidecar transparent")
window:Open(true)
taskLib.wait(0.06)
check(window.ProfilePanel.GroupTransparency == 0, "reopening keeps sidecar fully opaque")
window:Destroy()

FlintUI:Init({
	KeySystem = {
		Title = "Gate Test",
		Keys = { "KEY-123" },
		AutoRemember = false,
		KeyPath = "FlintUI/gate-profile.txt",
	},
})
local gated = FlintUI:Window({
	Title = "Gated Window",
	Config = { AutoSave = false, AutoLoad = false },
})
taskLib.wait(0.08)
check(gated.Opened == false and gated._GatePending == true, "KeySystem setting gates the window")
check(gated._OwnedKeySystem ~= nil and gated._OwnedKeySystem.Unlocked == false, "gate key system is created")
gated._OwnedKeySystem:SetKey("KEY-123")
gated._OwnedKeySystem:Submit()
taskLib.wait(0.16)
check(gated.Opened == true, "window opens after key unlock")
check(gated.ProfilePanel.GroupTransparency == 0, "gated sidecar is fully opaque after unlock")
check(gated.ProfileScale.Scale == 1, "gated sidecar is full size after unlock")
check(gated.Key == "KEY-123", "window stores used key")
check(gated.ProfileKeyCard.Instance.Visible == true, "key row appears for keyed window")
check(gated.ProfileKeyCard.ValueLabel.Text == "KEY-123", "key row shows used key")
check(gated.ProfileHwidCard.ValueLabel.Text == "MOCK-HWID-1234-5678", "gated profile shows hwid")
gated:Destroy()

local explicitKeyless = FlintUI:Window({
	Title = "Explicit Keyless",
	KeySystem = false,
	ProfilePanel = false,
	Opened = false,
	Config = { AutoSave = false, AutoLoad = false },
})
taskLib.wait(0.05)
check(explicitKeyless.ProfilePanel == nil, "ProfilePanel false disables sidecar")
check(explicitKeyless.Key == "KEY-123", "library keeps unlocked key for later windows")
explicitKeyless:Destroy()

FlintUI:Unload()
print(string.format("PROFILE RESULT: %d passed, %d failed", passed, failed))
if failed > 0 then
	process.exit(1)
end
