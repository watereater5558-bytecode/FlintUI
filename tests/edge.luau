local Harness = require("./harness")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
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
harness.Services.Workspace.CurrentCamera._props.ViewportSize = roblox.Vector2.new(390, 844)
local okLoad, FlintUI = xpcall(function()
	return Harness.Load(harness, "dist/FlintUI.luau")
end, debug.traceback)
if not okLoad then
	print("BUNDLE LOAD FAILED:\n" .. tostring(FlintUI))
	process.exit(1)
end
taskLib.wait(0.06)

local window = FlintUI:Window({
	Title = "Compact",
	Opened = false,
	Config = { AutoSave = false, AutoLoad = false },
})
taskLib.wait(0.03)
check(window.Compact == true, "narrow viewport enables compact layout")
check(window.SidebarWidth == 76, "compact sidebar uses icon rail width")
check(window.Scale < 0.8, "compact window scales down for phone viewport")
check(window.Holder.Size.X.Offset <= 390, "compact window fits viewport width")

local home = window:CreateTab({ Title = "Home", Icon = "lucide:house" })
local noIcon = window:CreateTab({ Title = "Settings" })
check(home.TitleLabel.Visible == false, "compact tab hides text label")
check(home.IconHandle ~= nil and home.IconHandle.Instance ~= nil, "compact tab keeps icon")
check(noIcon.InitialLabel ~= nil and noIcon.InitialLabel.Text == "S", "compact tab without icon shows initial")
local item = home:CreateToggle({ Title = "Compact Toggle", Flag = "CompactToggle" })
check(item ~= nil and item.Instance.Parent == home.Scroll, "elements work in compact layout")
window:Open()
taskLib.wait(0.05)
check(window.Opened == true, "compact window opens")
check(window.TitleLabel.Text == "Compact", "compact title renders")

local iconFrame = home.IconHandle.Instance
check(iconFrame.Parent == home.Item, "compact tab icon frame is parented")
check(iconFrame:FindFirstChild("Fallback") ~= nil, "fallback glyph appears before icon pack is ready")
local mockModule = {
	SetIconsType = function() end,
	Icon = function()
		return {
			"rbxassetid://777",
			{
				ImageRectSize = roblox.Vector2.new(0, 0),
				ImageRectPosition = roblox.Vector2.new(0, 0),
			},
		}
	end,
}
FlintUI.Icons.Load({ Module = mockModule })
check(iconFrame:FindFirstChild("Fallback") == nil, "late icon module replaces fallback")
check(iconFrame:FindFirstChild("Glyph") ~= nil, "late icon module renders glyph")
check(iconFrame:FindFirstChild("Glyph").Image == "rbxassetid://777", "late icon uses resolved asset")

local wideCamera = harness.Services.Workspace.CurrentCamera
wideCamera._props.ViewportSize = roblox.Vector2.new(1920, 1080)
wideCamera._changed.ViewportSize:Fire(roblox.Vector2.new(1920, 1080))
taskLib.wait(0.03)
check(window.Holder.Size.X.Offset <= 1920, "window remains on screen after viewport change")

window:Destroy()
FlintUI:Unload()
print(string.format("EDGE RESULT: %d passed, %d failed", passed, failed))
if failed > 0 then
	process.exit(1)
end
