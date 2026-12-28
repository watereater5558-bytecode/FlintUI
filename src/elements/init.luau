local Actions = require("./Actions")
local Checkbox = require("./Checkbox")
local Colorpicker = require("./Colorpicker")
local Containers = require("./Containers")
local Display = require("./Display")
local Dropdown = require("./Dropdown")
local Extras = require("./Extras")
local Input = require("./Input")
local Keybind = require("./Keybind")
local Layout = require("./Layout")
local Managers = require("./Managers")
local Section = require("./Section")
local Slider = require("./Slider")
local Toggle = require("./Toggle")

local function MultiDropdown(ctx, props)
	local p = props and table.clone(props) or {}
	p.Multi = true
	return Dropdown.new(ctx, p)
end

return {
	Section = Section.new,
	Paragraph = Display.Paragraph,
	Label = Display.Label,
	Divider = Display.Divider,
	Separator = Display.Divider,
	Space = Display.Space,
	Badge = Display.Badge,
	Stat = Display.Stat,
	Progress = Display.Progress,
	Code = Display.Code,
	Console = Display.Console,
	Image = Display.Image,
	Viewport = Display.Viewport,
	Button = Actions.Button,
	ButtonGroup = Actions.ButtonGroup,
	Custom = Actions.Custom,
	Toggle = Toggle.new,
	Checkbox = Checkbox.new,
	Slider = Slider.new,
	Input = Input.new,
	Textbox = Input.new,
	Colorpicker = Colorpicker.new,
	Keybind = Keybind.new,
	Dropdown = Dropdown.new,
	MultiDropdown = MultiDropdown,
	Accordion = Layout.Accordion,
	Group = Layout.Group,
	Groupbox = Containers.Groupbox,
	ScrollingFrame = Containers.ScrollingFrame,
	HStack = Layout.HStack,
	VStack = Layout.VStack,
	Segmented = Extras.Segmented,
	Chips = Extras.Chips,
	Stepper = Extras.Stepper,
	Callout = Extras.Callout,
	KeyValue = Extras.KeyValue,
	RangeSlider = Extras.RangeSlider,
	Sparkline = Extras.Sparkline,
	SearchBar = Managers.SearchBar,
	ConfigManager = Managers.ConfigManager,
	ThemeManager = Managers.ThemeManager,
}
