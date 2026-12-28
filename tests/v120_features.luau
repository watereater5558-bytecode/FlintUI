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

-- Helper to count ScreenGuis by predicate
local function CountGuis(container, predicate)
	local n = 0
	for _, child in container:GetChildren() do
		if child:IsA("ScreenGui") and predicate(child) then
			n += 1
		end
	end
	return n
end

-- 1. Anti-UI duplication guard tests (using shared global env & container)
local harness = Harness.New()
local container = harness.Services.CoreGui
local firstUI = Harness.Load(harness, "dist/FlintUI.luau")
taskLib.wait(0.05)
check(firstUI.Version == "1.3.0", "version bumped to 1.3.0")
check(firstUI:IsLoaded() == true, "first instance reports loaded")
local w1 = firstUI:Window({
	Title = "Dup Hub",
	Config = { AutoSave = false, AutoLoad = false },
})
taskLib.wait(0.05)
check(CountGuis(container, function(g)
	return g:GetAttribute("FlintUI_Managed") == true
end) == 3, "first load creates 3 managed ScreenGuis (root, notifications, window)")

-- Create a fake orphaned legacy ScreenGui (untagged)
local orphan = harness.InstanceNew("ScreenGui")
orphan.Name = "FlintUI_deadbeef"
orphan.Parent = container
check(CountGuis(container, function(g)
	return g.Name == "FlintUI_deadbeef"
end) == 1, "fake legacy orphan ScreenGui added")

-- Re-execute FlintUI inside the SAME harness environment
local secondUI = Harness.Load(harness, "dist/FlintUI.luau")
taskLib.wait(0.05)
check(firstUI:IsLoaded() == false, "previous instance was automatically unloaded")
check(w1.Destroyed == true, "previous window was automatically destroyed")
check(secondUI:IsLoaded() == true, "new instance is loaded")
check(CountGuis(container, function(g)
	return g.Name == "FlintUI"
end) == 1, "only one FlintUI root ScreenGui exists after re-execution")
check(CountGuis(container, function(g)
	return g.Name == "FlintUI_Notifications"
end) == 1, "only one FlintUI_Notifications ScreenGui exists after re-execution")
check(CountGuis(container, function(g)
	return g.Name == "FlintUI_deadbeef"
end) == 0, "orphaned legacy ScreenGui was swept cleanly")

-- Duplicate window replacement
local winA = secondUI:Window({ Title = "SameTitle", ReplaceExisting = true, Config = { AutoSave = false } })
local winB = secondUI:Window({ Title = "SameTitle", ReplaceExisting = true, Config = { AutoSave = false } })
check(winA.Destroyed == true, "ReplaceExisting destroys prior window with same title")
check(winB.Destroyed == false, "new window remains live")
winB:Destroy()

-- 2. Main v1.2.0 feature & bugfix tests
local window = secondUI:Window({
	Title = "V120 Hub",
	Subtitle = "Upgraded",
	Icon = "lucide:sparkles",
	Config = { AutoSave = false, AutoLoad = false },
})
taskLib.wait(0.05)

-- Footer & profile AddRow
check(window.StatusFooter ~= nil, "window renders status footer")
check(window.FooterKeyPill ~= nil, "status footer shows toggle key pill")
local customRow = window.User:AddRow({ Label = "Plan", Value = "Pro", Icon = "lucide:crown" })
check(customRow ~= nil and customRow.ValueLabel.Text == "Pro", "profile User:AddRow works")

-- Maximize resets Holder.Position
window.Offset = roblox.Vector2.new(120, 60)
window.Holder.Position = roblox.UDim2.new(0.5, 120, 0.5, 60)
window:Maximize()
check(
	window.Holder.Position.X.Scale == 0.5
		and window.Holder.Position.X.Offset == 0
		and window.Holder.Position.Y.Offset == 0,
	"Maximize centers Holder.Position"
)
window:Restore()

-- Window:Toast shortcut
local toast = window:Toast({ Title = "Hi", Content = "Toast works", Duration = 0 })
check(toast ~= nil and toast.Title == "Hi", "Window:Toast shortcut works")
toast:Hide()

local tab = window:CreateTab({ Title = "V120", Icon = "lucide:layers", Badge = "New" })
check(tab.ActiveBar ~= nil, "selected tab has glowing left active indicator bar")

-- Keybind hold bugfix: unrelated key release must NOT cancel hold
local holdLog = {}
tab:CreateKeybind({
	Title = "Hold Fix",
	Value = roblox.Enum.KeyCode.F,
	Hold = true,
	HoldThreshold = 0.05,
	Flag = "HoldFix",
	OnKeyCode = function(state)
		holdLog[#holdLog + 1] = state
	end,
})
Harness.Fire(
	harness.UserInput,
	"InputBegan",
	Harness.MakeInput(roblox.Enum.KeyCode.F, roblox.Enum.UserInputType.Keyboard),
	false
)
taskLib.wait(0.08)
check(#holdLog == 1 and holdLog[1] == true, "hold starts on bound key")
Harness.Fire(
	harness.UserInput,
	"InputEnded",
	Harness.MakeInput(roblox.Enum.KeyCode.Z, roblox.Enum.UserInputType.Keyboard),
	false
)
taskLib.wait(0.02)
check(#holdLog == 1, "releasing unrelated key does NOT end hold")
Harness.Fire(
	harness.UserInput,
	"InputEnded",
	Harness.MakeInput(roblox.Enum.KeyCode.F, roblox.Enum.UserInputType.Keyboard),
	false
)
check(#holdLog == 2 and holdLog[2] == false, "releasing bound key ends hold")

-- Button variants (Secondary, Success) + lazy SetDescription/SetIcon
local btn = tab:CreateButton({ Title = "Action", Variant = "Success" })
btn:SetDescription("Added later")
btn:SetIcon("lucide:check")
check(btn.DescriptionLabel ~= nil and btn.DescriptionLabel.Text == "Added later", "button lazy SetDescription works")
check(btn.IconHandle ~= nil, "button lazy SetIcon works")

-- Password Input
local pw = tab:CreateInput({ Title = "Secret", Value = "abc123", Password = true, Flag = "SecretPw" })
check(pw.Value == "abc123", "password input stores raw value")
check(pw.TextBox.Text ~= "abc123", "password input masks displayed text")
check(pw.PasswordButton ~= nil, "password input creates eye reveal button")

-- Dropdown lazy search on Refresh + Clear()
local dd =
	tab:CreateDropdown({ Title = "Dynamic", Options = { "A", "B" }, Selected = "A", AllowNone = true, Flag = "DynDD" })
check(dd.SearchWrap == nil, "small dropdown starts without search box")
dd:Refresh({ "1", "2", "3", "4", "5", "6", "7", "8" })
check(dd.SearchWrap ~= nil and dd.Searchable == true, "refresh with >6 options enables search lazily")
dd:Clear()
check(dd.Value == "", "dropdown Clear resets selection")

-- Accordion OnChanged
local accChanged = nil
local acc = tab:CreateAccordion({
	Title = "Acc",
	OnChanged = function(opened)
		accChanged = opened
	end,
})
acc:Open()
check(accChanged == true and acc.Opened == true, "accordion fires OnChanged on open")
acc:Close()
check(accChanged == false and acc.Opened == false, "accordion fires OnChanged on close")

-- NEW ELEMENT 1: Segmented
local segVal = nil
local seg = tab:CreateSegmented({
	Title = "Mode",
	Options = { "Legit", "Semi", "Rage" },
	Selected = "Semi",
	Flag = "AimMode",
	OnChange = function(v)
		segVal = v
	end,
})
check(seg.Value == "Semi", "Segmented initializes selected value")
seg:Set("Rage")
check(seg.Value == "Rage" and segVal == "Rage", "Segmented Set updates value and fires callback")
check(window.Flags.AimMode == "Rage", "Segmented registers flag")

-- NEW ELEMENT 2: Chips
local chipsVal = nil
local chips = tab:CreateChips({
	Title = "Targets",
	Options = { "Head", "Torso", "Legs" },
	Selected = { "Head" },
	Multi = true,
	Flag = "TargetParts",
	OnChange = function(v)
		chipsVal = v
	end,
})
check(#chips.Value == 1 and chips.Value[1] == "Head", "Chips initializes multi selection")
chips:Set({ "Head", "Torso" })
check(#chips.Value == 2 and #chipsVal == 2, "Chips Set updates multi selection")

-- NEW ELEMENT 3: Stepper
local stepVal = nil
local stepper = tab:CreateStepper({
	Title = "Count",
	Min = 0,
	Max = 5,
	Step = 1,
	Value = 2,
	Flag = "CountStep",
	OnChange = function(v)
		stepVal = v
	end,
})
stepper:Increment()
check(stepper.Value == 3 and stepVal == 3, "Stepper Increment works")
stepper:Set(99)
check(stepper.Value == 5, "Stepper clamps to Max")
stepper:Decrement()
check(stepper.Value == 4, "Stepper Decrement works")

-- NEW ELEMENT 4: Callout
local callout = tab:CreateCallout({
	Title = "Notice",
	Content = "Everything is healthy.",
	Variant = "Success",
	Dismissable = true,
})
callout:Set("Updated message")
callout:SetVariant("Warning")
check(callout.Content == "Updated message" and callout.Variant == "Warning", "Callout Set and SetVariant work")

-- NEW ELEMENT 5: KeyValue
local kv = tab:CreateKeyValue({
	Title = "Ping",
	Value = "42 ms",
	Icon = "lucide:activity",
	Copyable = true,
})
kv:SetValue("19 ms")
check(kv.Value == "19 ms", "KeyValue SetValue works")

-- NEW ELEMENT 6: RangeSlider
local rangeVal = nil
local rslider = tab:CreateRangeSlider({
	Title = "Delay",
	Min = 0,
	Max = 100,
	Step = 5,
	Value = { 20, 60 },
	Suffix = "ms",
	Flag = "DelayRange",
	OnChange = function(v)
		rangeVal = v
	end,
})
check(rslider.Value.Min == 20 and rslider.Value.Max == 60, "RangeSlider initializes range")
rslider:Set({ Min = 10, Max = 80 })
check(rslider.Value.Min == 10 and rslider.Value.Max == 80 and rangeVal.Max == 80, "RangeSlider Set works")

-- NEW ELEMENT 7: Sparkline
local spark = tab:CreateSparkline({
	Title = "FPS",
	Values = { 60, 58, 62 },
	MaxPoints = 4,
	Suffix = " fps",
})
spark:Push(64)
spark:Push(59)
check(#spark.Values == 4 and spark.Values[4] == 59, "Sparkline Push trims to MaxPoints")

-- ButtonGroup honors section hide
local section = tab:CreateSection({ Title = "CollapseTest", Collapsible = true })
local bg = tab:CreateButtonGroup({ Actions = { { Title = "One" }, { Title = "Two" } } })
section:Close()
check(bg.Instance.Visible == false, "ButtonGroup hides when section collapses")
section:Open()
check(bg.Instance.Visible == true, "ButtonGroup reappears when section opens")

-- Tab:GetElements & Tab:Clear
check(#tab:GetElements() > 0, "Tab:GetElements returns elements")
tab:Clear()
check(#tab:GetElements() == 0, "Tab:Clear destroys all elements")

-- Core Util upgrades
check(secondUI.Util.FormatNumber(1234567) == "1,234,567", "Util.FormatNumber formats millions cleanly")
check(secondUI.Util.FormatNumber(-9876543.2, 1) == "-9,876,543.2", "Util.FormatNumber handles negatives")
local lc = secondUI.Util.ToColor3({ r = 255, g = 0, b = 128 })
check(lc ~= nil and math.abs(lc.R - 1) < 0.01 and math.abs(lc.G) < 0.01, "Util.ToColor3 accepts lowercase rgb")

window:Destroy()
secondUI:Unload()
check(secondUI:IsLoaded() == false, "Unload marks library unloaded")
check(CountGuis(container, function(g)
	return g:GetAttribute("FlintUI_Managed") == true
end) == 0, "Unload destroys every managed ScreenGui")

print(string.format("V120 RESULT: %d passed, %d failed", passed, failed))
if failed > 0 then
	process.exit(1)
end
