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
local okLoad, FlintUI = xpcall(function()
	return Harness.Load(harness, "dist/FlintUI.luau")
end, debug.traceback)
if not okLoad then
	print("BUNDLE LOAD FAILED:\n" .. tostring(FlintUI))
	process.exit(1)
end
taskLib.wait(0.05)

local window = FlintUI:Window({
	Title = "Interactions",
	Config = { AutoSave = false, AutoLoad = false },
})
taskLib.wait(0.06)
local tab = window:CreateTab({ Title = "Main", Icon = "lucide:home" })

local sliderDragging = nil
local sliderValue = nil
local slider = tab:CreateSlider({
	Title = "Drag Slider",
	Min = 0,
	Max = 100,
	Step = 1,
	Value = 0,
	Flag = "DragSlider",
	OnChange = function(value, dragging)
		sliderValue = value
		sliderDragging = dragging
	end,
})
slider.Body.AbsolutePosition = roblox.Vector2.new(100, 100)
slider.Body.AbsoluteSize = roblox.Vector2.new(200, 30)
harness.Mouse = roblox.Vector2.new(200, 110)
Harness.Fire(
	slider.Hitbox,
	"InputBegan",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseButton1),
	false
)
check(slider.Value == 50 and sliderDragging == true, "slider drag start sets value and dragging flag")
harness.Mouse = roblox.Vector2.new(300, 110)
Harness.Fire(
	harness.UserInput,
	"InputChanged",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseMovement),
	false
)
check(slider.Value == 100 and sliderValue == 100, "slider drag move updates value")
harness.Mouse = roblox.Vector2.new(150, 110)
Harness.Fire(
	harness.UserInput,
	"InputChanged",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseMovement),
	false
)
check(slider.Value == 25, "slider drag back updates value")
Harness.Fire(
	harness.UserInput,
	"InputEnded",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseButton1),
	false
)
check(sliderDragging == false and slider.Value == 25, "slider drag end commits")

local picker = tab:CreateColorpicker({ Title = "Picker", Color = roblox.Color3.fromHex("#0A84FF"), Flag = "Picker" })
check(picker.Card.Body.Visible == true, "colorpicker body is visible for picker")
picker:SetOpen(true)
check(picker.Picker.Visible == true, "colorpicker picker visible when open")
picker.SaturationArea.AbsoluteSize = roblox.Vector2.new(200, 100)
picker.HueWrap.AbsoluteSize = roblox.Vector2.new(200, 24)
picker.AlphaWrap.AbsoluteSize = roblox.Vector2.new(200, 24)
picker:_SetSV(roblox.Vector2.new(100, 25))
check(math.abs(picker.S - 0.5) < 0.01 and math.abs(picker.V - 0.75) < 0.01, "colorpicker SV coordinates update")
local expectedSV = roblox.Color3.fromHSV(picker.H, picker.S, picker.V)
check(picker.Value == expectedSV, "colorpicker SV updates color")
picker:_SetHue(roblox.Vector2.new(150, 5))
check(math.abs(picker.H - 0.75) < 0.01, "colorpicker hue updates")
picker:_SetAlpha(roblox.Vector2.new(40, 5))
check(math.abs(picker.Transparency - 0.8) < 0.01, "colorpicker alpha updates transparency")
picker:SetOpen(false)
check(picker.Picker.Visible == false, "colorpicker picker hides when closed")

local recordedKey = nil
local keybind = tab:CreateKeybind({
	Title = "Record Me",
	Value = roblox.Enum.KeyCode.G,
	Flag = "RecordMe",
	OnChanged = function(key)
		recordedKey = key
	end,
})
tab:CreateKeybind({ Title = "Blocker", Value = roblox.Enum.KeyCode.J, Flag = "Blocker" })
keybind:_StartRecording()
check(keybind.Recording == true and window._RecordingKeybind == keybind, "keybind enters recording mode")
Harness.Fire(harness.UserInput, "InputBegan", Harness.MakeInput(roblox.Enum.KeyCode.J), false)
check(keybind.Value == roblox.Enum.KeyCode.G and keybind.Recording == false, "keybind rejects conflicting key")
keybind:_StartRecording()
Harness.Fire(harness.UserInput, "InputBegan", Harness.MakeInput(roblox.Enum.KeyCode.K), false)
check(keybind.Value == roblox.Enum.KeyCode.K and recordedKey == roblox.Enum.KeyCode.K, "keybind records new key")
keybind:_StartRecording()
Harness.Fire(harness.UserInput, "InputBegan", Harness.MakeInput(roblox.Enum.KeyCode.Escape), false)
check(keybind.Recording == false and keybind.Value == roblox.Enum.KeyCode.K, "keybind escape cancels recording")
taskLib.wait(0.03)

local holdEvents = {}
tab:CreateKeybind({
	Title = "Hold Key",
	Value = roblox.Enum.KeyCode.LeftAlt,
	Hold = true,
	HoldThreshold = 0.05,
	Flag = "HoldKey",
	OnKeyCode = function(state)
		holdEvents[#holdEvents + 1] = state
	end,
})
Harness.Fire(harness.UserInput, "InputBegan", Harness.MakeInput(roblox.Enum.KeyCode.LeftAlt), false)
taskLib.wait(0.1)
check(#holdEvents == 1 and holdEvents[1] == true, "keybind hold fires true after threshold")
Harness.Fire(harness.UserInput, "InputEnded", Harness.MakeInput(roblox.Enum.KeyCode.LeftAlt), false)
check(#holdEvents == 2 and holdEvents[2] == false, "keybind hold fires false on release")

local dialogAction = false
local dialog = window:Dialog({
	Title = "Pick one",
	Content = "Choose an action",
	Actions = {
		{
			Title = "Do It",
			Style = "Primary",
			OnClick = function()
				dialogAction = true
			end,
		},
	},
})
local function FindButtonWithLabel(root, labelText)
	for _, descendant in root:GetDescendants() do
		if descendant._className == "TextButton" then
			local label = descendant:FindFirstChild("Label", true)
			if label and label._props.Text == labelText then
				return descendant
			end
		end
	end
	return nil
end
local dialogButton = FindButtonWithLabel(dialog.Card, "Do It")
check(dialogButton ~= nil, "dialog action button exists")
if dialogButton then
	Harness.Click(dialogButton)
end
check(dialogAction == true and dialog.Opened == false, "dialog action runs and closes dialog")
taskLib.wait(0.25)

local notificationAction = false
local notification = FlintUI:Notify({
	Title = "Action",
	Content = "Press the action",
	Duration = 0,
	Actions = {
		{
			Title = "Act Now",
			Style = "Secondary",
			OnClick = function()
				notificationAction = true
			end,
		},
	},
})
taskLib.wait(0.05)
local notificationButton = FindButtonWithLabel(notification.Instance, "Act Now")
check(notificationButton ~= nil, "notification action button exists")
if notificationButton then
	Harness.Click(notificationButton)
end
check(notificationAction == true and notification.Closed == true, "notification action runs and closes notification")
taskLib.wait(0.25)

local dragWindow = window
local beforeX = dragWindow.Offset.X
dragWindow.DragArea.AbsolutePosition = roblox.Vector2.new(300, 60)
harness.Mouse = roblox.Vector2.new(350, 60)
Harness.Fire(
	dragWindow.DragArea,
	"InputBegan",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseButton1),
	false
)
harness.Mouse = roblox.Vector2.new(430, 90)
Harness.Fire(
	harness.UserInput,
	"InputChanged",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseMovement),
	false
)
check(math.abs(dragWindow.Offset.X - (beforeX + 80)) < 0.01, "window drag updates horizontal offset")
Harness.Fire(
	harness.UserInput,
	"InputEnded",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseButton1),
	false
)
check(dragWindow._DragMoved == true, "window drag marks movement")

local oldSize = dragWindow.Holder.Size.X.Offset
dragWindow.ResizeHandle.AbsolutePosition = roblox.Vector2.new(700, 500)
harness.Mouse = roblox.Vector2.new(700, 500)
Harness.Fire(
	dragWindow.ResizeHandle,
	"InputBegan",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseButton1),
	false
)
harness.Mouse = roblox.Vector2.new(760, 540)
Harness.Fire(
	harness.UserInput,
	"InputChanged",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseMovement),
	false
)
check(dragWindow.Holder.Size.X.Offset > oldSize, "window resize increases width")
Harness.Fire(
	harness.UserInput,
	"InputEnded",
	Harness.MakeInput(roblox.Enum.KeyCode.Unknown, roblox.Enum.UserInputType.MouseButton1),
	false
)
dragWindow:Center()

local cooldownSystem = FlintUI:KeySystem({
	Title = "Cooldown",
	Keys = { "right" },
	MaxAttempts = 2,
	Cooldown = 0.6,
	AutoRemember = false,
	KeyPath = "FlintUI/cooldown.txt",
})
taskLib.wait(0.05)
cooldownSystem:SetKey("wrong1")
cooldownSystem:Submit()
taskLib.wait(0.08)
cooldownSystem:SetKey("wrong2")
cooldownSystem:Submit()
taskLib.wait(0.08)
check(
	cooldownSystem.Unlocked == false and cooldownSystem.LockUntil > os.clock(),
	"key system starts cooldown after max attempts"
)
check(cooldownSystem.SubmitButton.Enabled == false, "key system disables submit during cooldown")
cooldownSystem:SetKey("right")
cooldownSystem:Submit()
taskLib.wait(0.05)
check(cooldownSystem.Unlocked == false, "key system blocks submit during cooldown")
taskLib.wait(0.7)
check(cooldownSystem.SubmitButton.Enabled == true, "key system re-enables submit after cooldown")
cooldownSystem:Submit()
taskLib.wait(0.1)
check(cooldownSystem.Unlocked == true, "key system unlocks after cooldown")
cooldownSystem:Destroy()

local autosaveWindow = FlintUI:Window({
	Title = "Autoload Test",
	Opened = false,
	Config = { AutoSave = true, AutoLoad = true, Path = "FlintUI/autoload-test.json" },
})
local autosaveTab = autosaveWindow:CreateTab({ Title = "Main" })
local autosaveToggle = autosaveTab:CreateToggle({ Title = "Persisted", Flag = "Persisted", Value = false })
autosaveToggle:Set(true)
taskLib.wait(0.5)
autosaveWindow:Destroy()
local reloadedWindow = FlintUI:Window({
	Title = "Autoload Test 2",
	Opened = false,
	Config = { AutoSave = false, AutoLoad = true, Path = "FlintUI/autoload-test.json" },
})
local reloadedTab = reloadedWindow:CreateTab({ Title = "Main" })
local reloadedToggle = reloadedTab:CreateToggle({ Title = "Persisted", Flag = "Persisted", Value = false })
taskLib.wait(0.15)
check(reloadedToggle.Value == true, "autoload restores value on new window")
reloadedWindow:Destroy()

window:Destroy()
FlintUI:Unload()
print(string.format("INTERACTIONS RESULT: %d passed, %d failed", passed, failed))
if failed > 0 then
	process.exit(1)
end
