local CDN_URL = "https://cdn.jsdelivr.net/gh/watereater5558-bytecode/FlintUI@v1.3.0/dist/FlintUI.min.luau"
local FlintUI = loadstring(game:HttpGet(CDN_URL))()

FlintUI:Init({
	Theme = "macOS Dark",
	Accent = "Blue",
	Haptics = true,
	Icons = { Enabled = true, Type = "lucide" },
})

local window = FlintUI:Window({
	Title = "My Hub",
	Subtitle = "FlintUI 1.3.0",
	Icon = "lucide:sparkles",
	ToggleKey = Enum.KeyCode.RightShift,
	Config = { AutoSave = true, AutoLoad = true, Path = "MyHub/settings.json" },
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

window:Tag({ Title = "v1.3.0", Icon = "lucide:tag" })
window:CreateSection({ Title = "General" })

local home = window:CreateTab({ Title = "Home", Icon = "lucide:house", Description = "Main controls" })
home:Paragraph({
	Title = "Welcome",
	Content = "Loaded from the pinned CDN bundle. The profile panel on the left shows your Roblox identity.",
	Icon = "lucide:sparkles",
})
home:CreateToggle({
	Title = "Auto Sprint",
	Description = "Run faster while moving",
	Icon = "lucide:zap",
	Value = true,
	Flag = "AutoSprint",
	OnSwitch = function(enabled)
		print("Auto Sprint", enabled)
	end,
})
home:CreateSlider({
	Title = "Field of View",
	Min = 60,
	Max = 120,
	Value = 90,
	Suffix = "°",
	Icon = "lucide:eye",
	Flag = "FOV",
})
home:CreateDropdown({
	Title = "Quality",
	Options = { "Low", "Medium", "High", "Ultra" },
	Selected = "High",
	Icon = "lucide:gauge",
	Flag = "Quality",
})

local controls =
	window:CreateTab({ Title = "Controls", Icon = "lucide:sliders-horizontal", Description = "Inputs and keybinds" })
controls:CreateInput({
	Title = "Player Name",
	Placeholder = "Enter a name",
	Value = "Player",
	Icon = "lucide:user",
	Flag = "PlayerName",
})
controls:CreateKeybind({
	Title = "Toggle Menu",
	Value = Enum.KeyCode.RightShift,
	Icon = "lucide:keyboard",
	Flag = "MenuKey",
})
controls:CreateColorpicker({
	Title = "Highlight",
	Color = Color3.fromHex("#0A84FF"),
	Icon = "lucide:palette",
	Flag = "Highlight",
})
controls:CreateCheckbox({
	Title = "Streamer Mode",
	Value = false,
	Icon = "lucide:eye-off",
	Flag = "StreamerMode",
	OnToggle = function(enabled)
		if window.User and window.User.SetAnonymous then
			window.User:SetAnonymous(enabled)
		end
	end,
})

local actions =
	window:CreateTab({ Title = "Actions", Icon = "lucide:bell", Description = "Dialogs, notifications, and themes" })
actions:CreateButton({
	Title = "Send Notification",
	Description = "Glass toast with an action",
	Icon = "lucide:bell-ring",
	Variant = "Primary",
	OnClick = function()
		FlintUI:Notify({
			Title = "Saved",
			Content = "Your settings were saved.",
			Icon = "lucide:check-circle",
			Variant = "Success",
			Actions = { { Title = "Dismiss" } },
		})
	end,
})
actions:CreateButton({
	Title = "Open Confirm Dialog",
	Icon = "lucide:message-square",
	OnClick = function()
		window:Confirm({
			Title = "Reset settings?",
			Content = "This restores every control to its default.",
			Danger = true,
			ConfirmTitle = "Reset",
			OnConfirm = function()
				window:Reset()
				FlintUI:Notify({ Title = "Settings reset", Icon = "lucide:rotate-ccw", Variant = "Info" })
			end,
		})
	end,
})
actions:CreateButtonGroup({
	Actions = {
		{
			Title = "Toggle Theme",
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
actions:CreateDropdown({
	Title = "Theme",
	Options = FlintUI:GetThemes(),
	Selected = FlintUI.Theme.Current,
	ForgetState = true,
	OnChange = function(value)
		FlintUI:SetTheme(value)
	end,
})
actions:CreateDropdown({
	Title = "Accent",
	Options = FlintUI:GetAccents(),
	Selected = FlintUI.Theme.AccentName or "Blue",
	ForgetState = true,
	OnChange = function(value)
		FlintUI:SetAccent(value)
	end,
})

local layoutTab = window:CreateTab({
	Title = "Layout",
	Icon = "lucide:layout-grid",
	Description = "Sub-tabs, groupboxes, and managers",
})

layoutTab:CreateSearchBar({ Placeholder = "Filter layout controls..." })

local generalSub = layoutTab:CreateSubTab({ Title = "General", Icon = "lucide:home" })
local advancedSub = layoutTab:CreateSubTab({ Title = "Advanced", Icon = "lucide:settings" })

local profileBox = generalSub:CreateGroupbox({
	Title = "Player Settings",
	Icon = "lucide:user-cog",
	Badge = "New",
	Collapsible = true,
})

profileBox:CreateToggle({
	Title = "Auto Sprint",
	Tooltip = "Runs faster while moving forward",
	Flag = "LayoutAutoSprint",
})
profileBox:CreateSlider({
	Title = "FOV",
	Min = 60,
	Max = 120,
	Value = 90,
	Flag = "LayoutFov",
})

local listBox = advancedSub:CreateGroupbox({ Title = "Activity Log", Icon = "lucide:list" })
local scroller = listBox:CreateScrollingFrame({ Height = 160, Gap = 6 })
for index = 1, 10 do
	scroller:CreateLabel({ Text = "Entry " .. index .. " loaded from the scrolling frame" })
end

advancedSub:CreateThemeManager({ Title = "Theme Manager", Collapsible = true })
advancedSub:CreateConfigManager({ Title = "Config Manager", Collapsible = true })

FlintUI:Notify({
	Title = "FlintUI ready",
	Content = "Press RightShift to toggle the hub. Sub-tabs, tooltips, and managers are live.",
	Icon = "lucide:sparkles",
	Variant = "Info",
})
