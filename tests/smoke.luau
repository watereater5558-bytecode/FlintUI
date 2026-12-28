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

local harness = Harness.New({
	VerboseWarn = process.args[1] == "warn",
	EnableBlur = process.args[1] == "glass",
	EnableShadow = process.args[1] == "glass",
})
local bundlePath = process.args[2] == "min" and "dist/FlintUI.min.luau" or "dist/FlintUI.luau"
local okLoad, FlintUI = xpcall(function()
	return Harness.Load(harness, bundlePath)
end, debug.traceback)
if not okLoad then
	print("BUNDLE LOAD FAILED:\n" .. tostring(FlintUI))
	process.exit(1)
end
print("Bundle loaded:", bundlePath, "Version:", FlintUI.Version)

taskLib.wait(0.05)
check(FlintUI.Initialized == true, "library initialized")
check(FlintUI.ScreenGui ~= nil, "root ScreenGui exists")
check(FlintUI.Notifications ~= nil, "notification controller exists")
check(FlintUI.Theme.Current == "macOS Dark", "default theme is macOS Dark")
check(FlintUI:SetAccent("Purple") == FlintUI, "accent set returns library")
check(FlintUI.Theme.AccentName == "Purple", "accent name tracked")
FlintUI.Theme:SetTheme("macOS Light")
check(FlintUI.Theme.Current == "macOS Light", "theme switched to light")
FlintUI.Theme:SetTheme("macOS Dark")
FlintUI:SetAccent("Blue")

local iconCalls = 0
local mockIcons = {
	SetIconsType = function(_iconType)
		iconCalls += 1
	end,
	Icon = function(icon, _iconType, _defaultFormat)
		if icon == "missing-icon" then
			return nil
		end
		return {
			"rbxassetid://999",
			{
				ImageRectSize = roblox.Vector2.new(0, 0),
				ImageRectPosition = roblox.Vector2.new(0, 0),
			},
		}
	end,
	AddIcons = function() end,
}
FlintUI.Icons.Load({ Module = mockIcons, Type = "lucide" })
check(FlintUI.Icons.Loaded == true, "icons module adopted")
check(FlintUI.Icons.Resolve("house", "lucide") ~= nil, "icon resolves through module")
check(FlintUI.Icons.Resolve("rbxassetid://123", "lucide").Direct == "rbxassetid://123", "asset id passthrough")
check(FlintUI.Icons.FallbackGlyph("lucide:x") == "×", "fallback glyph for close")

local function MakeWindow(props)
	local window = FlintUI:Window(props)
	return window
end

local window = MakeWindow({
	Title = "FlintUI Demo",
	Subtitle = "Liquid Glass",
	Icon = "lucide:sparkles",
	Config = { AutoSave = false, AutoLoad = false },
})
taskLib.wait(0.08)
check(window.Opened == true, "window auto opens")
check(window.Holder.Visible == true, "holder visible when open")
check(#window.Tabs == 0, "no tabs initially")

local home = window:CreateTab({ Title = "Home", Icon = "lucide:house", Description = "Main controls" })
local extras = window:CreateTab({ Title = "Extras", Icon = "lucide:layers" })
local locked = window:CreateTab({ Title = "Locked", Icon = "lucide:lock", Locked = "Members only" })
check(#window.Tabs == 3, "three tabs created")
check(window.SelectedTab == home, "first tab auto selected")
check(home.Page.Visible == true, "selected page visible")
check(home.IconHandle.Instance.Parent == home.Item, "tab icon frame is parented")
check(window.TitleIcon.Instance.Parent ~= nil, "titlebar icon frame is parented")
check(window.Base:FindFirstChild("GlowAccent") ~= nil, "window uses soft accent glow")
check(window.Base:FindFirstChild("Ambient1") == nil, "window has no flat ambient circles")
check(
	math.abs(home.SelectedPill.BackgroundTransparency - FlintUI.Theme:Get("AccentSoft").Transparency) < 0.001,
	"selected tab pill keeps glass transparency"
)
check(FlintUI.Theme:Get("AccentSoft").Transparency > 0.7, "soft accent token is translucent")
check(locked.Locked == true, "locked tab locked")
window:SelectTab(locked)
check(window.SelectedTab == home, "cannot select locked tab")

local railSection = window:CreateSection({ Title = "Main" })
check(railSection ~= nil and railSection.Instance ~= nil, "rail section created")
local tag = window:Tag({ Title = "v1.0", Icon = "lucide:tag" })
check(tag ~= nil and tag.Instance.Parent == window.TagsFrame, "titlebar tag created")
tag:SetTitle("v1.1")
tag:Remove()

local generalSection = home:CreateSection({ Title = "General", Icon = "lucide:sliders", Collapsible = true })
check(generalSection.Kind == "Section" and generalSection.Collapsed == false, "section created expanded")

local callbacks = {
	toggle = 0,
	checkbox = 0,
	button = 0,
	slider = 0,
	input = 0,
	dropdown = 0,
	keybind = 0,
	color = 0,
	key = 0,
	custom = 0,
}

local toggle = home:CreateToggle({
	Title = "Auto Sprint",
	Description = "Run faster automatically",
	Icon = "lucide:zap",
	Flag = "AutoSprint",
	Value = false,
	OnSwitch = function(value)
		callbacks.toggle += 1
		callbacks.lastToggle = value
	end,
})
check(toggle.Value == false and toggle.value == false, "toggle default false")
check(toggle.Card.Icon.Instance.Parent == toggle.Card.IconBadge, "element icon frame is parented")
Harness.Click(toggle.Instance)
check(toggle.Value == true, "toggle flips on click")
check(callbacks.toggle == 1 and callbacks.lastToggle == true, "toggle callback fired")
check(window.Flags.AutoSprint == true, "flags proxy reads toggle")
window.Flags.AutoSprint = false
check(toggle.Value == false, "flags proxy writes toggle")
local beforeSilent = callbacks.toggle
toggle:Set(true, true)
check(toggle.Value == true and callbacks.toggle == beforeSilent, "silent set skips callback")
toggle:SetEnabled(false, "Locked for test")
check(toggle:IsLocked() == true, "toggle locks")
Harness.Click(toggle.Instance)
check(toggle.Value == true, "locked toggle ignores click")
toggle:Unlock()
check(toggle.Enabled == true, "toggle unlocks")

local checkbox = home:CreateCheckbox({
	Title = "Streamer Mode",
	Value = false,
	Flag = "StreamerMode",
	OnToggle = function(_value)
		callbacks.checkbox += 1
	end,
})
Harness.Click(checkbox.Instance)
check(checkbox.Value == true and callbacks.checkbox == 1, "checkbox toggles and calls back")

local slider = home:CreateSlider({
	Title = "Field of View",
	Min = 60,
	Max = 120,
	Step = 1,
	Value = 90,
	Suffix = "°",
	Flag = "FOV",
	OnChange = function(value, _dragging)
		callbacks.slider += 1
		callbacks.sliderValue = value
	end,
})
check(slider.Value == 90, "slider initial value")
slider:Set(105)
check(slider.Value == 105 and callbacks.sliderValue == 105, "slider set fires callback")
slider:Set(1000)
check(slider.Value == 120, "slider clamps max")
slider:SetMin(70)
check(slider.Value == 120 and slider.Min == 70, "slider set min")
slider:SetMax(110)
check(slider.Value == 110 and slider.Max == 110, "slider set max clamps value")

local input = home:CreateInput({
	Title = "Player Name",
	Placeholder = "Enter name",
	Value = "Guest",
	MaxLength = 12,
	Flag = "PlayerName",
	OnChange = function(_value)
		callbacks.input += 1
	end,
})
local okInput = input:Set("Alice")
check(okInput == true and input.Value == "Alice" and callbacks.input == 1, "input set valid")
local okBad, badReason = input:Set("This name is far too long")
check(okBad == false and input.Value == "Alice", "input rejects too long value")
check(type(badReason) == "string" and input.HasError == true, "input shows error")
input.TextBox.Text = "Bob"
Harness.Fire(input.TextBox, "FocusLost", true)
check(input.Value == "Bob", "input commits on focus lost")
local numericInput =
	home:CreateInput({ Title = "Volume", Numeric = true, Min = 0, Max = 100, Value = "50", Flag = "Volume" })
check(numericInput:Set("75") == true and numericInput.Value == "75", "numeric input accepts number")
check(numericInput:Set("200") == false, "numeric input rejects out of range")
check(numericInput:Set("abc") == false, "numeric input rejects non number")

local dropdown = home:CreateDropdown({
	Title = "Quality",
	Options = { "Low", "Medium", "High", "Ultra" },
	Selected = "High",
	Flag = "Quality",
	OnChange = function(value)
		callbacks.dropdown += 1
		callbacks.dropdownValue = value
	end,
})
check(dropdown.Value == "High" and dropdown.SelectedLabel.Text == "High", "dropdown initial value")
dropdown:OpenMenu()
taskLib.wait(0.02)
check(dropdown._IsOpen == true and #dropdown._Rows == 4, "dropdown opens with rows")
dropdown:_Choose("Ultra")
check(
	dropdown.Value == "Ultra" and dropdown._IsOpen == false and callbacks.dropdownValue == "Ultra",
	"dropdown single select"
)
local multi = home:CreateDropdown({
	Title = "Modules",
	Options = { "Aimbot", "ESP", "Fly", "Speed" },
	Multi = true,
	Selected = { "ESP" },
	Flag = "Modules",
})
check(#multi.Value == 1 and multi.Value[1] == "ESP", "multi dropdown initial")
multi:OpenMenu()
multi:_Choose("Fly")
check(#multi.Value == 2 and multi._IsOpen == true, "multi dropdown adds option and stays open")
multi:_Choose("ESP")
check(#multi.Value == 1 and multi.Value[1] == "Fly", "multi dropdown toggles off")
multi:CloseMenu()
multi:Refresh({ "Speed", "Fly" })
check(#multi.Value == 1 and multi.Value[1] == "Fly", "dropdown refresh prunes options")
check(multi:Set("Speed") == multi and #multi.Value == 1 and multi.Value[1] == "Speed", "multi dropdown accepts string")

local keybind = home:CreateKeybind({
	Title = "Toggle UI",
	Value = roblox.Enum.KeyCode.G,
	Flag = "ToggleUI",
	OnKeyCode = function(key)
		callbacks.keybind += 1
		callbacks.lastKey = key
	end,
})
check(keybind.Value == roblox.Enum.KeyCode.G, "keybind initial value")
Harness.Fire(harness.UserInput, "InputBegan", Harness.MakeInput(roblox.Enum.KeyCode.G), false)
check(callbacks.keybind == 1 and callbacks.lastKey == roblox.Enum.KeyCode.G, "keybind fires on bound key")
local keybind2 = home:CreateKeybind({ Title = "Secondary", Value = roblox.Enum.KeyCode.H, Flag = "SecondaryKey" })
keybind2:Set(roblox.Enum.KeyCode.J)
check(keybind2.Value == roblox.Enum.KeyCode.J and keybind2.Label.Text == "J", "keybind set updates label")

local picker = home:CreateColorpicker({
	Title = "Accent Color",
	Color = roblox.Color3.fromHex("#0A84FF"),
	Flag = "AccentColor",
	OnChange = function(color, transparency)
		callbacks.color += 1
		callbacks.lastColor = color
		callbacks.lastTransparency = transparency
	end,
})
check(picker.Value ~= nil, "colorpicker initial color")
picker:Set(roblox.Color3.fromHex("#FF0000"), 0.25)
check(
	callbacks.lastColor == roblox.Color3.fromHex("#FF0000") and callbacks.lastTransparency == 0.25,
	"colorpicker set fires callback"
)
picker:SetOpen(true)
check(picker.Open == true, "colorpicker opens")
picker.HexBox.Text = "#00FF00"
Harness.Fire(picker.HexBox, "FocusLost", true)
check(roblox.Color3.fromHex("#00FF00") == picker.Value, "colorpicker hex commit")
picker:Reset()
check(
	picker.Value == roblox.Color3.fromHex("#0A84FF") and picker.Transparency == 0,
	"colorpicker reset restores defaults"
)
picker:Set(roblox.Color3.fromHex("#00FF00"), nil, true)
picker:SetOpen(false)

local actionCount = 0
local actionButton = home:CreateButton({
	Title = "Run Action",
	Description = "Triggers the callback",
	Icon = "lucide:play",
	Variant = "Primary",
	OnClick = function()
		callbacks.button += 1
		actionCount += 1
	end,
})
Harness.Click(actionButton.Instance)
check(actionCount == 1 and callbacks.button == 1, "button click callback")

local groupButtons = home:CreateButtonGroup({
	Actions = {
		{
			Title = "Copy",
			Icon = "lucide:copy",
			OnClick = function()
				actionCount += 1
			end,
		},
		{
			Title = "Reset",
			Style = "Danger",
			OnClick = function()
				actionCount += 10
			end,
		},
	},
})
check(#groupButtons.Buttons == 2, "button group builds buttons")
Harness.Click(groupButtons.Buttons[2].Instance)
check(actionCount == 11, "button group action callback")

local progress = home:CreateProgress({
	Title = "Download",
	Range = { 0, 100 },
	Value = 35,
	Format = function(value, _, max)
		return tostring(value) .. "/" .. tostring(max)
	end,
})
check(progress.Value == 35 and progress.Readout.Text == "35/100", "progress initial readout")
progress:Set(80)
check(progress.Value == 80 and progress.Readout.Text == "80/100", "progress set")
progress:SetIndeterminate(true)
check(progress.Indeterminate == true, "progress indeterminate")
progress:SetIndeterminate(false)
progress:SetText("Almost done")
check(progress.Readout.Text == "Almost done", "progress custom text")
progress:SetText(nil)
check(progress.Readout.Text == "80/100", "progress text clears to formatter")

local stat = home:CreateStat({ Title = "Kills", Value = 1234, Prefix = "", Suffix = "", Icon = "lucide:target" })
stat:Set(1300)
check(stat.Value == 1300 and stat.Instance ~= nil, "stat set")

local code = home:CreateCode({ Title = "Example", Code = "local x = 1\nprint(x)", MaxHeight = 200 })
code:SetCode("print('hi')")
check(code.Code == "print('hi')", "code updates")
local console = home:CreateConsole({ Title = "Logs", Height = 100, MaxLines = 3 })
console:Append("one\ntwo")
console:Append("three")
console:Append("four")
check(console:Get() == "two\nthree\nfour", "console caps max lines")
console:Clear()
check(console:Get() == "", "console clears")

local paragraph =
	home:CreateParagraph({ Title = "About", Content = "FlintUI is a liquid glass UI library.", Icon = "lucide:info" })
check(paragraph.Title == "About", "paragraph created")
check(paragraph.Icon.Instance.Parent == paragraph.TitleLabel.Parent, "paragraph icon sits in the heading row")
paragraph:Set("Updated body")
check(paragraph.Content == "Updated body", "paragraph updates")
local label = home:CreateLabel({ Text = "Section caption", Uppercase = true })
check(label.Instance.Text == "SECTION CAPTION", "label uppercase")
local divider = home:CreateDivider({ Text = "or" })
divider:Set("and")
check(divider.Text == "and", "divider updates")
local space = home:CreateSpace({ Height = 12 })
check(space.Instance.Size.Y.Offset == 12, "space height")
local badge = home:CreateBadge({ Title = "New", Icon = "lucide:sparkles" })
check(badge.Instance ~= nil, "badge created")
local image = home:CreateImage({ Image = "rbxassetid://1", Height = 80, Caption = "Preview" })
check(image.Image.Size.Y.Offset == 80, "image height")
local viewport = home:CreateViewport({ Height = 120 })
check(viewport.ViewportFrame.CurrentCamera ~= nil, "viewport camera exists")

local customUpdates = 0
local custom = home:CreateCustom({
	Title = "Counter",
	Value = 0,
	Flag = "DemoCounter",
	Height = 40,
	Render = function(frame, control, _theme)
		local button = harness.InstanceNew("TextButton")
		button.Parent = frame
		control:Connect(button.Activated, function()
			control:Set(control.Value + 1)
		end)
		control._testButton = button
	end,
	Update = function(_frame, value, _theme)
		customUpdates += 1
		callbacks.custom = value
	end,
})
check(custom.Value == 0 and customUpdates == 1, "custom render and initial update")
Harness.Click(custom._testButton)
check(custom.Value == 1 and callbacks.custom == 1, "custom control updates")

local group = home:CreateGroup({ Background = true })
local groupedToggle = group:CreateToggle({ Title = "Grouped Toggle", Flag = "GroupedToggle" })
check(groupedToggle ~= nil and groupedToggle.Instance.Parent == group.Instance, "group creates nested element")
local stack = home:CreateHStack()
local stackButton = stack:CreateButton({ Title = "A", OnClick = function() end })
local stackButton2 = stack:CreateButton({ Title = "B", OnClick = function() end })
check(
	stackButton.Instance.Parent == stack.Instance and stackButton2.Instance.Parent == stack.Instance,
	"hstack nests elements"
)
check(stackButton.Instance.Size.X.Scale == 0.5, "hstack shares width equally")
local vstack = home:CreateVStack()
local vstackLabel = vstack:CreateLabel({ Text = "Stacked" })
check(vstackLabel.Instance.Parent == vstack.Instance, "vstack nests elements")

local accordion =
	home:CreateAccordion({ Title = "Advanced", Description = "More options", Icon = "lucide:settings", Opened = false })
check(accordion.Opened == false, "accordion starts closed")
local nestedSwitch = accordion:Switch({ Title = "Nested Switch", Flag = "NestedSwitch" })
check(nestedSwitch.Instance.Parent == accordion.Body, "accordion nests elements")
accordion:Open()
taskLib.wait(0.03)
check(accordion.Opened == true and accordion.Clip.Size.Y.Offset > 0, "accordion opens and measures content")
accordion:Close()
check(accordion.Opened == false, "accordion closes")
Harness.Click(accordion.Header)
check(accordion.Opened == true, "accordion header click opens")
accordion:Close()
Harness.Click(extras.Hitbox)
check(window.SelectedTab == extras and extras.Page.Visible == true, "tab hitbox selects tab")
Harness.Click(home.Hitbox)
check(window.SelectedTab == home and home.Page.Visible == true, "tab hitbox returns home")

local sectionChild = home:CreateLabel({ Text = "Inside collapsible section" })
local afterSection = home:CreateButton({ Title = "After section", OnClick = function() end })
generalSection:Close()
check(
	sectionChild.Instance.Visible == false and afterSection.Instance.Visible == false,
	"section collapse hides following elements"
)
generalSection:Open()
check(
	sectionChild.Instance.Visible == true and afterSection.Instance.Visible == true,
	"section expand shows following elements"
)

check(window._Registry.AutoSprint == toggle, "registry tracks explicit flag")
check(window._Registry.GroupedToggle == groupedToggle, "registry tracks nested flags")
check(window:Get("FOV") == slider.Value, "window get returns value")
check(window:Set("FOV", 88) == true and slider.Value == 88, "window set updates control")
check(window:Set("DoesNotExist", 1) == false, "window set rejects unknown flag")

window.Config.AutoSave = true
local okSave = window:Save("smoke-profile")
check(okSave == true, "save named config")
check(table.find(window:ListConfigs(), "smoke-profile") ~= nil, "config listed")
toggle:Set(false)
check(window:Load("smoke-profile") == true, "load named config")
check(toggle.Value == true, "config restores toggle value")
check(slider.Value == 88, "config restores slider value")
check(picker.Value == roblox.Color3.fromHex("#00FF00"), "config restores colorpicker")
check(window:DeleteConfig("smoke-profile") == true, "delete config")

local dialog = window:Dialog({
	Title = "Welcome",
	Content = "This is a dialog",
	Icon = "lucide:sparkles",
	Actions = {
		{
			Title = "Close",
			Style = "Primary",
			OnClick = function() end,
		},
	},
})
check(dialog.Opened == true, "dialog auto opens")
dialog:Close()
taskLib.wait(0.28)
check(dialog.Opened == false, "dialog closes")
local confirm = window:Confirm({ Title = "Confirm?", Content = "Proceed?", OnConfirm = function() end })
check(confirm.Opened == true, "confirm dialog opens")
confirm:Close()
local alert = window:Alert({ Title = "Heads up", Content = "Alert body" })
check(alert.Opened == true, "alert opens")
alert:Close()
taskLib.wait(0.25)

window:OpenSearch()
check(window._SearchOpen == true and window.SearchOverlay.Visible == true, "search opens")
window.SearchBox.Text = "Slider"
taskLib.wait(0.02)
check(#window.SearchResults:GetChildren() >= 2, "search results populated")
window:CloseSearch()
check(window._SearchOpen == false and window.SearchOverlay.Visible == false, "search closes")

window:SetTitle("Renamed Hub")
check(window.Title == "Renamed Hub" and window.TitleLabel.Text == "Renamed Hub", "set title")
window:SetSubtitle("Updated")
window:SetIcon("lucide:rocket")
check(window.TitleIcon.Icon == "lucide:rocket", "set window icon")
local oldW = window.Holder.Size.X.Offset
window:ToggleMaximize()
check(window.Maximized == true and window.Holder.Size.X.Offset >= oldW, "maximize expands window")
window:ToggleMaximize()
check(window.Maximized == false and window.Holder.Size.X.Offset == oldW, "restore window size")
window:SetSize(roblox.Vector2.new(700, 500))
check(math.abs(window.Holder.Size.X.Offset / window.Scale - 700) < 1, "set size")
window:Close()
taskLib.wait(0.3)
check(window.Opened == false and window.Holder.Visible == false, "window closes")
check(window.Dock.Visible == true, "dock appears when closed")
window:Open()
taskLib.wait(0.05)
check(window.Opened == true and window.Dock.Visible == false, "dock reopens window")

local notif = FlintUI:Notify({
	Title = "Saved",
	Content = "Your settings were saved.",
	Icon = "lucide:check-circle",
	Variant = "Success",
	Duration = 0.12,
	Actions = { { Title = "Nice" } },
})
taskLib.wait(0.05)
check(notif ~= nil and #FlintUI.Notifications.Live >= 1, "notification pushed")
notif:Hide()
taskLib.wait(0.3)
check(#FlintUI.Notifications.Live == 0, "notification dismissed")
local toast = FlintUI:Toast({ Title = "Toast", Content = "Quick note", Duration = 0.1 })
taskLib.wait(0.05)
check(toast ~= nil, "toast pushed")
toast:Hide()
taskLib.wait(0.25)

local keySuccess = nil
local keySystem = FlintUI:KeySystem({
	Title = "FlintUI Access",
	Author = "Key System",
	Body = "Enter your key to continue.",
	Icon = "lucide:shield-check",
	Keys = { "secret-key" },
	MaxAttempts = 2,
	Cooldown = 1,
	RememberKey = false,
	AutoRemember = false,
	KeyPath = "FlintUI/test-key.txt",
	OnSuccess = function(key)
		keySuccess = key
	end,
})
taskLib.wait(0.06)
check(keySystem.Unlocked == false, "key system starts locked")
keySystem:Submit()
taskLib.wait(0.03)
check(
	keySystem.Status.Visible == true and string.find(keySystem.Status.Text, "Enter a key") ~= nil,
	"empty key rejected"
)
keySystem:SetKey("wrong")
keySystem:Submit()
taskLib.wait(0.08)
check(keySystem.Unlocked == false and keySystem.Attempts == 1, "wrong key fails once")
keySystem:SetKey("secret-key")
keySystem:Submit()
taskLib.wait(0.1)
check(keySystem.Unlocked == true and keySuccess == "secret-key", "correct key unlocks")
taskLib.wait(0.9)
check(keySystem.ScreenGui.Enabled == false, "key system hides after success")
keySystem:Destroy()

local remembered = FlintUI:KeySystem({
	Title = "Remember Test",
	Keys = { "remember-me" },
	RememberKey = true,
	AutoRemember = false,
	KeyPath = "FlintUI/remember-test.txt",
})
taskLib.wait(0.05)
remembered:SetKey("remember-me")
remembered:Submit()
taskLib.wait(0.1)
check(remembered.Unlocked == true, "remember key unlocks")
remembered:Destroy()
local auto = FlintUI:KeySystem({
	Title = "Auto Remember",
	Keys = { "remember-me" },
	AutoRemember = true,
	KeyPath = "FlintUI/remember-test.txt",
})
taskLib.wait(0.1)
check(auto.Unlocked == true and auto.ScreenGui.Enabled == false, "stored key auto unlocks")
auto:Destroy()

window:Destroy()
check(window.Destroyed == true, "window destroys")
check(#FlintUI.Windows == 0, "window removed from library")
FlintUI:Unload()
check(FlintUI.Initialized == false, "library unloads")

print(string.format("SMOKE RESULT: %d passed, %d failed", passed, failed))
if failed > 0 then
	process.exit(1)
end
