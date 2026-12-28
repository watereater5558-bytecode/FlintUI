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
local FlintUI = Harness.Load(harness, "dist/FlintUI.luau")
taskLib.wait(0.05)

local window = FlintUI:Window({
	Title = "V130 Hub",
	Subtitle = "Dark Mode Glass Fixed",
	Icon = "lucide:sparkles",
	Config = { AutoSave = false, AutoLoad = false },
})
taskLib.wait(0.06)

-- 1. CRITICAL DARK MODE BUGFIX VERIFICATION:
-- ProfilePanel (CanvasGroup) must NOT have a direct UIGradient child (which multiplies child text/icons dark!).
check(window.ProfilePanel ~= nil, "ProfilePanel exists")
check(window.ProfilePanel:FindFirstChildOfClass("UIGradient") == nil, "ProfilePanel has no direct UIGradient")
local profileBg = window.ProfilePanel:FindFirstChild("GradientBg")
check(profileBg ~= nil, "ProfilePanel uses child GradientBg frame")
check(profileBg and profileBg:FindFirstChildOfClass("UIGradient") ~= nil, "GradientBg owns the UIGradient")
check(
	profileBg and profileBg.BackgroundColor3 == roblox.Color3.new(1, 1, 1),
	"GradientBg BackgroundColor3 is white (no double-multiply)"
)
check(
	window.Panel.BackgroundColor3 == roblox.Color3.new(1, 1, 1),
	"Main Panel BackgroundColor3 is white (no double-multiply)"
)
check(
	window.Base.BackgroundColor3 == roblox.Color3.new(1, 1, 1),
	"Window Base BackgroundColor3 is white (no double-multiply)"
)
check(window.ProfilePanel.GroupTransparency == 0, "ProfilePanel stays fully opaque")
check(window.ProfileNameLabel.Text == "Test Player", "Profile display name populated")
FlintUI:SetTheme("macOS Light")
taskLib.wait(0.03)
check(
	window.ProfilePanel:FindFirstChildOfClass("UIGradient") == nil,
	"Light theme keeps sidecar free of direct gradient"
)
check(
	window.ProfileNameLabel.TextColor3 == FlintUI.Theme:Get("Text").Color,
	"Light theme binds sidecar text to theme color"
)
FlintUI:SetTheme("macOS Dark")
taskLib.wait(0.03)
check(
	window.ProfilePanel:FindFirstChildOfClass("UIGradient") == nil,
	"Dark theme keeps sidecar free of direct gradient"
)
check(
	window.ProfileNameLabel.TextColor3 == FlintUI.Theme:Get("Text").Color,
	"Dark theme binds sidecar text to theme color"
)
check(
	profileBg.BackgroundTransparency == FlintUI.Theme:Get("Panel").Transparency,
	"GradientBg carries the panel transparency"
)

-- Dialog & KeySystem also avoid double-multiply
local dlg = window:Dialog({ Title = "Check", Content = "No black card" })
check(dlg.Card.BackgroundColor3 == roblox.Color3.new(1, 1, 1), "Dialog card uses white base for UIGradient")
dlg:Close(true)

local ks = FlintUI:KeySystem({ Title = "Check", Keys = { "abc" }, AutoRemember = false })
check(ks.Card.BackgroundColor3 == roblox.Color3.new(1, 1, 1), "KeySystem card uses white base for UIGradient")
ks:Destroy()

-- 2. Tooltip verification
local tab = window:CreateTab({ Title = "V130", Icon = "lucide:layers" })
check(window.Tooltip ~= nil and window.Tooltip.Frame ~= nil, "window initializes Tooltip manager")
local tipToggle = tab:CreateToggle({
	Title = "With Tooltip",
	Tooltip = "Helpful explanation",
	Flag = "TipToggle",
})
check(tipToggle.TooltipText == "Helpful explanation", "element stores Tooltip text")
tipToggle:SetTooltip("Updated tooltip")
check(tipToggle.TooltipText == "Updated tooltip", "SetTooltip updates text")

-- 3. Sub-Tab verification
local sub1 = tab:CreateSubTab({ Title = "General", Icon = "lucide:home" })
local sub2 = tab:CreateSubTab({ Title = "Advanced", Icon = "lucide:settings" })
check(sub1.Selected == true and sub1.Page.Visible == true, "first sub-tab selected by default")
check(sub2.Selected == false and sub2.Page.Visible == false, "second sub-tab hidden initially")
local subToggle = sub2:CreateToggle({ Title = "Adv Toggle", Flag = "AdvToggle" })
check(subToggle ~= nil and subToggle.Instance.Parent == sub2.Page, "element added inside sub-tab page")
sub2:Select(true)
check(sub2.Selected == true and sub2.Page.Visible == true and sub1.Page.Visible == false, "sub-tab switching works")

-- 4. Groupbox verification
local gb = tab:CreateGroupbox({
	Title = "Aimbot Settings",
	Icon = "lucide:crosshair",
	Badge = "Pro",
	Collapsible = true,
})
check(gb.Kind == "Groupbox", "Groupbox created")
local gbSlider = gb:CreateSlider({ Title = "FOV", Min = 0, Max = 180, Value = 90, Flag = "GbFov" })
check(gbSlider ~= nil, "control created inside Groupbox")
gb:Close()
check(gb.Collapsed == true and gb.Body.Visible == false, "Groupbox collapses cleanly")
gb:Open()
check(gb.Collapsed == false and gb.Body.Visible == true, "Groupbox reopens cleanly")
gb:SetVisible(false)
check(gb.Instance.Visible == false, "Groupbox SetVisible hides its real root")
gb:SetVisible(true)
check(gb.Instance.Visible == true, "Groupbox SetVisible restores its real root")

-- 5. ScrollingFrame verification
local sf = tab:CreateScrollingFrame({ Height = 160 })
check(sf.Kind == "ScrollingFrame" and sf.Height == 160, "ScrollingFrame created with height")
sf:CreateLabel({ Text = "Inside scrolling frame" })
sf:SetHeight(200)
check(sf.Height == 200, "ScrollingFrame SetHeight updates height")

-- 6. Vertical Divider / Separator verification
local row = tab:CreateHStack()
local vdiv = row:CreateSeparator({ Orientation = "Vertical", Height = 24 })
check(vdiv.Orientation == "Vertical", "vertical Separator created")

-- 7. MultiDropdown & Textbox aliases
local mdd =
	tab:CreateMultiDropdown({ Title = "Multi", Options = { "A", "B", "C" }, Selected = { "A" }, Flag = "MultiAlias" })
check(mdd.Multi == true, "CreateMultiDropdown sets Multi = true")
local tb = tab:CreateTextbox({ Title = "Box", Value = "hello", Flag = "BoxAlias" })
check(tb.Kind == "Input" and tb.Value == "hello", "CreateTextbox creates Input")

-- 8. SearchBar verification (filters sibling elements)
local sbTab = window:CreateTab({ Title = "SearchTest", Icon = "lucide:search" })
local sb = sbTab:CreateSearchBar({ Placeholder = "Filter..." })
local elAlpha = sbTab:CreateToggle({ Title = "Alpha Feature", Flag = "AlphaFeat" })
local elBeta = sbTab:CreateToggle({ Title = "Beta Feature", Flag = "BetaFeat" })
sb:Set("alpha")
taskLib.wait(0.02)
check(elAlpha.Instance.Visible == true and elBeta.Instance.Visible == false, "SearchBar filters sibling elements")
sb:Clear()
taskLib.wait(0.02)
check(elAlpha.Instance.Visible == true and elBeta.Instance.Visible == true, "SearchBar Clear restores visibility")

-- 9. ThemeManager & ConfigManager verification
local mgrTab = window:CreateTab({ Title = "Settings", Icon = "lucide:settings" })
local tm = mgrTab:CreateThemeManager()
check(tm.Kind == "ThemeManager" and tm.ThemeDropdown ~= nil and tm.AccentDropdown ~= nil, "ThemeManager created")
FlintUI:SetTheme("macOS Light")
check(tm.ThemeDropdown.Value == "macOS Light", "ThemeManager syncs with Theme.OnChange")
FlintUI:SetTheme("macOS Dark")

local cm = mgrTab:CreateConfigManager()
check(cm.Kind == "ConfigManager" and cm.NameInput ~= nil and cm.ProfilesDropdown ~= nil, "ConfigManager created")

window:Destroy()
FlintUI:Unload()

print(string.format("V130 RESULT: %d passed, %d failed", passed, failed))
if failed > 0 then
	process.exit(1)
end
