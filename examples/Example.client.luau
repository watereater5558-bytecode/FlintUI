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
	Haptics = true,
	Icons = {
		Enabled = true,
		Type = "lucide",
	},
})

local window = FlintUI:Window({
	Title = "FlintUI",
	Subtitle = "Liquid Glass Hub",
	Icon = "lucide:sparkles",
	ToggleKey = Enum.KeyCode.RightShift,
	Config = {
		AutoSave = true,
		AutoLoad = true,
		Path = "FlintUI/example.json",
	},
})

window:Tag({ Title = "v1.0.0", Icon = "lucide:tag" })
window:CreateSection({ Title = "General" })

local home =
	window:CreateTab({ Title = "Home", Icon = "lucide:house", Description = "Overview, stats, and quick actions" })
home:Paragraph({
	Title = "Liquid glass, built for script hubs",
	Content = "FlintUI blends real backdrop blur when the executor supports it with layered glass highlights, ambient color, and responsive controls that feel native on desktop and mobile.",
	Icon = "lucide:sparkles",
})
home:Badge({ Title = "Footagesus Icons", Icon = "lucide:shapes" })
home:Badge({ Title = "Key System Included", Icon = "lucide:key-round" })
home:Divider({ Text = "Session" })

local stats = home:HStack()
stats:Stat({ Title = "Kills", Value = 128, Icon = "lucide:crosshair", Flag = false })
stats:Stat({ Title = "Credits", Value = 12450, Prefix = "$", Icon = "lucide:coins", Flag = false })
stats:Stat({ Title = "Uptime", Value = 42, Suffix = "m", Icon = "lucide:timer", Flag = false })

local download = home:CreateProgress({
	Title = "Module Sync",
	Description = "Shows a formatted readout driven by the slider below.",
	Range = { 0, 100 },
	Value = 35,
	Icon = "lucide:cloud-download",
	Format = function(value, _, max)
		return tostring(value) .. " of " .. tostring(max) .. " MB"
	end,
})
home:CreateSlider({
	Title = "Sync Progress",
	Range = { 0, 100 },
	Value = 35,
	Suffix = "%",
	Flag = "SyncProgress",
	OnChange = function(value, dragging)
		download:Set(value)
		download:SetText(dragging and "Syncing" or nil)
	end,
})
home:CreateProgress({
	Title = "Connecting",
	Text = "Negotiating with the hub",
	Indeterminate = true,
	Icon = "lucide:loader",
})
home:Divider({ Text = "Quick actions" })
home:ButtonGroup({
	Actions = {
		{
			Title = "Run Demo",
			Icon = "lucide:play",
			Style = "Primary",
			OnClick = function()
				FlintUI:Notify({
					Title = "Demo started",
					Content = "Everything is wired up and responding.",
					Icon = "lucide:play",
					Variant = "Success",
				})
			end,
		},
		{
			Title = "Copy Key",
			Icon = "lucide:copy",
			OnClick = function()
				FlintUI:Notify({
					Title = "Clipboard",
					Content = "Use the Key System tab to try the built-in key modal.",
					Icon = "lucide:key-round",
					Variant = "Info",
				})
			end,
		},
	},
})

local controls = window:CreateTab({
	Title = "Controls",
	Icon = "lucide:sliders-horizontal",
	Description = "Every control is flag aware and saves automatically",
})

controls:CreateSection({ Title = "Gameplay", Icon = "lucide:gamepad-2" })
controls:CreateToggle({
	Title = "Auto Sprint",
	Description = "Run faster while moving forward",
	Icon = "lucide:zap",
	Value = true,
	Flag = "AutoSprint",
	OnSwitch = function(enabled)
		print("Auto Sprint:", enabled)
	end,
})
controls:CreateCheckbox({
	Title = "Streamer Mode",
	Description = "Hide your username in the sidebar",
	Value = false,
	Flag = "StreamerMode",
	OnToggle = function(enabled)
		window.User:SetAnonymous(enabled)
	end,
})
controls:CreateSlider({
	Title = "Field of View",
	Description = "Camera zoom in degrees",
	Min = 60,
	Max = 120,
	Step = 1,
	Value = 90,
	Suffix = "°",
	Icon = "lucide:eye",
	Flag = "FieldOfView",
})
controls:CreateDropdown({
	Title = "Quality",
	Description = "Single select dropdown",
	Options = { "Low", "Medium", "High", "Ultra" },
	Selected = "High",
	Icon = "lucide:gauge",
	Flag = "Quality",
})
controls:CreateDropdown({
	Title = "Modules",
	Description = "Multi select with search",
	Options = { "Aimbot", "ESP", "Fly", "Speed", "Teleport", "Auto Farm", "Anti AFK", "Hitbox Expander" },
	Selected = { "ESP", "Speed" },
	Multi = true,
	Icon = "lucide:blocks",
	Flag = "Modules",
})
controls:CreateKeybind({
	Title = "Toggle Menu",
	Description = "Click the pill and press a key",
	Value = Enum.KeyCode.RightShift,
	Icon = "lucide:keyboard",
	Flag = "MenuKey",
})
controls:CreateColorpicker({
	Title = "Highlight Color",
	Description = "Hex, saturation, hue, alpha, and presets",
	Color = Color3.fromHex("#0A84FF"),
	Icon = "lucide:palette",
	Flag = "HighlightColor",
})

controls:CreateSection({ Title = "Identity", Icon = "lucide:user", Collapsible = true })
controls:CreateInput({
	Title = "Display Name",
	Placeholder = "Enter a name",
	Value = "Player",
	MaxLength = 20,
	Icon = "lucide:user-round",
	InputIcon = "lucide:pencil",
	Flag = "DisplayName",
})
controls:CreateInput({
	Title = "Max Players",
	Description = "Numeric input with validation",
	Numeric = true,
	Min = 1,
	Max = 32,
	Value = "16",
	Icon = "lucide:users",
	InputIcon = "lucide:hash",
	Flag = "MaxPlayers",
})

local layout = window:CreateTab({
	Title = "Layout",
	Icon = "lucide:layout-grid",
	Description = "Groups, stacks, accordions, media, and custom controls",
})

layout:CreateSection({ Title = "Loadout" })
local grid = layout:CreateGroup({ Background = false })
local left = grid:CreateGroup({ Direction = "Vertical", Background = true })
left:CreateLabel({ Text = "Offense", Uppercase = true })
left:CreateToggle({ Title = "Aimbot", Icon = "lucide:crosshair", Flag = "LoadoutAimbot" })
left:CreateToggle({ Title = "Triggerbot", Icon = "lucide:mouse-pointer-click", Flag = "LoadoutTriggerbot" })
local right = grid:CreateGroup({ Direction = "Vertical", Background = true })
right:CreateLabel({ Text = "Utility", Uppercase = true })
right:CreateToggle({ Title = "ESP", Icon = "lucide:scan-eye", Value = true, Flag = "LoadoutESP" })
right:CreateToggle({ Title = "Tracers", Icon = "lucide:route", Flag = "LoadoutTracers" })

local advanced = layout:CreateAccordion({
	Title = "Advanced Tuning",
	Description = "Accordion with nested controls",
	Icon = "lucide:settings-2",
})
advanced:CreateSlider({ Title = "Smoothing", Range = { 0, 100 }, Value = 40, Suffix = "%", Flag = "Smoothing" })
advanced:CreateDropdown({
	Title = "Priority",
	Options = { "Head", "Torso", "Nearest" },
	Selected = "Head",
	Flag = "Priority",
})
advanced:CreateToggle({ Title = "Humanize", Description = "Adds small natural delays", Flag = "Humanize" })

layout:CreateSection({ Title = "Media" })
layout:CreateImage({
	Image = "rbxthumb://type=AvatarHeadShot&id=1&w=420&h=420",
	AspectRatio = 1.8,
	Caption = "Rounded glass image card with aspect ratio support",
	Icon = "lucide:image",
})
local previewPart = Instance.new("Part")
previewPart.Size = Vector3.new(2, 2, 2)
previewPart.Color = Color3.fromHex("#0A84FF")
previewPart.Material = Enum.Material.SmoothPlastic
layout:CreateViewport({
	Object = previewPart,
	Height = 170,
	Interactive = true,
	Icon = "lucide:box",
})
local customButton = nil
local customCounter = layout:CreateCustom({
	Title = "Custom Counter",
	Description = "Render any Roblox instances inside a glass card",
	Value = 0,
	Height = 42,
	Flag = "CustomCounter",
	Render = function(frame, control)
		local button = Instance.new("TextButton")
		button.Size = UDim2.fromScale(1, 1)
		button.BackgroundColor3 = Color3.fromHex("#0A84FF")
		button.BackgroundTransparency = 0.82
		button.Text = "Count: 0"
		button.TextColor3 = Color3.new(1, 1, 1)
		button.TextSize = 14
		button.FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold)
		button.AutoButtonColor = false
		button.Parent = frame
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = button
		customButton = button
		control:Connect(button.Activated, function()
			control:Set(control.Value + 1)
		end)
		control._button = button
	end,
	Update = function(_, value, theme)
		if customButton then
			customButton.Text = "Count: " .. tostring(value)
			customButton.TextColor3 = theme:Color("TextOnAccent")
		end
	end,
})
layout:CreateButton({
	Title = "Reset Counter",
	Icon = "lucide:rotate-ccw",
	OnClick = function()
		customCounter:Set(0)
	end,
})

local feedback = window:CreateTab({
	Title = "Feedback",
	Icon = "lucide:bell",
	Description = "Notifications, dialogs, search, and key system",
})

feedback:CreateSection({ Title = "Overlays" })
feedback:CreateButton({
	Title = "Send Notification",
	Description = "Glass toast with actions and auto dismiss",
	Icon = "lucide:bell-ring",
	OnClick = function()
		FlintUI:Notify({
			Title = "Configuration saved",
			Content = "Your settings were written to FlintUI/example.json.",
			Icon = "lucide:check-circle",
			Variant = "Success",
			Duration = 5,
			Actions = {
				{ Title = "Dismiss", Style = "Secondary" },
			},
		})
	end,
})
feedback:CreateButton({
	Title = "Open Dialog",
	Description = "Modal with icon, copy, and actions",
	Icon = "lucide:message-square",
	OnClick = function()
		window:Dialog({
			Title = "Welcome to FlintUI",
			Content = "Dialogs float above the window with a blurred backdrop, keyboard escape support, and action buttons.",
			Icon = "lucide:sparkles",
			Actions = {
				{ Title = "Later", Style = "Secondary" },
				{ Title = "Explore", Style = "Primary" },
			},
		})
	end,
})
feedback:CreateButton({
	Title = "Confirm Reset",
	Description = "Danger confirmation dialog",
	Icon = "lucide:triangle-alert",
	OnClick = function()
		window:Confirm({
			Title = "Reset all settings?",
			Content = "Every saved value returns to its default. This cannot be undone.",
			Danger = true,
			ConfirmTitle = "Reset",
			OnConfirm = function()
				window:Reset()
				FlintUI:Notify({ Title = "Settings reset", Icon = "lucide:rotate-ccw", Variant = "Info" })
			end,
		})
	end,
})
feedback:CreateButton({
	Title = "Open Key System",
	Description = "Standalone key modal with attempt limits",
	Icon = "lucide:key-round",
	OnClick = function()
		FlintUI:KeySystem({
			Title = "FlintUI Access",
			Author = "Demo key: FLINT-DEMO",
			Body = "Enter the demo key to unlock this preview. Five wrong attempts trigger a short cooldown.",
			Icon = "lucide:shield-check",
			Keys = { "FLINT-DEMO" },
			GetKey = "https://example.com/flintui-key",
			MaxAttempts = 5,
			Cooldown = 10,
			RememberKey = false,
			AutoRemember = false,
			KeyPath = "FlintUI/demo-key.txt",
		})
	end,
})

feedback:CreateSection({ Title = "Appearance" })
local themes = FlintUI:GetThemes()
local accents = FlintUI:GetAccents()
feedback:CreateDropdown({
	Title = "Theme",
	Description = "Ten glass themes including macOS and iOS light and dark",
	Options = themes,
	Selected = FlintUI.Theme.Current,
	Flag = "Theme",
	ForgetState = true,
	OnChange = function(value)
		FlintUI:SetTheme(value)
	end,
})
feedback:CreateDropdown({
	Title = "Accent",
	Description = "Apple system accent colors",
	Options = accents,
	Selected = FlintUI.Theme.AccentName or "Blue",
	Flag = "Accent",
	ForgetState = true,
	OnChange = function(value)
		FlintUI:SetAccent(value)
	end,
})
feedback:CreateButtonGroup({
	Actions = {
		{
			Title = "Toggle Light / Dark",
			Icon = "lucide:sun-moon",
			OnClick = function()
				FlintUI:ToggleTheme()
			end,
		},
		{
			Title = "Open Search",
			Icon = "lucide:search",
			OnClick = function()
				window:OpenSearch()
			end,
		},
	},
})

local reference =
	window:CreateTab({ Title = "Reference", Icon = "lucide:book-open", Description = "Code block and console output" })
reference:CreateSection({ Title = "Snippets" })
reference:CreateCode({
	Title = "Minimal window",
	Code = 'local FlintUI = loadstring(game:HttpGet(BUNDLE_URL))()\n\nlocal window = FlintUI:Window({ Title = "My Hub", Subtitle = "Powered by FlintUI" })\nlocal tab = window:CreateTab({ Title = "Home", Icon = "lucide:house" })\n\ntab:CreateToggle({\n    Title = "Auto Sprint",\n    Value = true,\n    Flag = "AutoSprint",\n    OnSwitch = function(enabled)\n        print("Auto Sprint", enabled)\n    end,\n})',
	MaxHeight = 220,
})
local console = reference:CreateConsole({
	Title = "Event Log",
	Height = 140,
	MaxLines = 100,
	Follow = true,
})
reference:CreateButtonGroup({
	Actions = {
		{
			Title = "Log Line",
			Icon = "lucide:terminal",
			OnClick = function()
				console:Append("[" .. os.date("%H:%M:%S") .. "] event received")
			end,
		},
		{
			Title = "Clear",
			Icon = "lucide:trash",
			Style = "Danger",
			OnClick = function()
				console:Clear()
			end,
		},
	},
})
console:Append("[FlintUI] ready")
console:Append("Press RightShift to toggle the window")
console:Append("Search, theme switching, config saving, and the key system are live")
