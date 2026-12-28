# Display Elements

## Paragraph

```lua
tab:CreateParagraph({
	Title = "Welcome",
	Content = "Body text",
	Icon = "lucide:sparkles",
})
```

The icon sits inline with the title. Methods: `Set`, `SetTitle`, `SetContent`.

## Label, Divider, Separator, Space

```lua
tab:CreateLabel({ Text = "Section caption", Uppercase = true, TextColor = "TextMuted", TextSize = 11 })
tab:CreateDivider({ Text = "or", Spacing = 8 })
tab:CreateDivider({ Line = false, Spacing = 16 })
tab:CreateSpace({ Height = 8 })
```

`CreateSeparator` is an alias for `CreateDivider`. Pass `Orientation = "Vertical"` for a vertical divider inside an `HStack` or horizontal group.

```lua
local row = tab:CreateHStack()
row:CreateLabel({ Text = "Left" })
row:CreateSeparator({ Orientation = "Vertical", Height = 24 })
row:CreateLabel({ Text = "Right" })
```

## Tooltip

Any element accepts `Tooltip = "text"` and exposes `SetTooltip(text)`.

```lua
local toggle = tab:CreateToggle({
	Title = "Auto Sprint",
	Tooltip = "Runs faster while moving forward",
	Flag = "AutoSprint",
})

toggle:SetTooltip("Updated explanation")
window:AttachTooltip(someInstance, "Custom hover text")
```

Tooltips wait briefly before appearing, follow the cursor, clamp to the viewport, and fade in with a small scale animation.

## Badge

```lua
tab:CreateBadge({ Title = "New", Icon = "lucide:sparkles" })
```

Methods: `SetText`, `SetColor`, `SetIcon`.

## Stat

```lua
local stat = tab:CreateStat({
	Title = "Kills",
	Description = "This session",
	Value = 128,
	Prefix = "",
	Suffix = "",
	Icon = "lucide:crosshair",
	Trend = "+12%",
	TrendColor = "Success",
})
stat:Set(130)
stat:SetTrend("+18%", "Success")
```

## Callout

Tinted liquid-glass status banner with glowing left accent strip, optional dismiss button, and optional action button:

```lua
local callout = tab:CreateCallout({
	Title = "Update Ready",
	Content = "Restart to apply the latest optimizations.",
	Variant = "Info", -- Info, Success, Warning, Danger, Accent
	Dismissable = true,
	Action = {
		Title = "Learn More",
		Style = "Secondary",
		OnClick = function() end,
	},
})
callout:Set("Updated content")
callout:SetVariant("Success")
```

## KeyValue

Two-column metadata row with optional copy button:

```lua
local ping = tab:CreateKeyValue({
	Title = "Server Ping",
	Value = "42 ms",
	Icon = "lucide:activity",
	ValueColor = "Success",
	Copyable = true,
})
ping:SetValue("19 ms")
```

## Sparkline

Compact live bar graph card with automatic latest readout:

```lua
local fps = tab:CreateSparkline({
	Title = "FPS",
	Values = { 60, 58, 62, 60, 59 },
	MaxPoints = 28,
	Suffix = " fps",
	Icon = "lucide:activity",
	Color = "Accent",
})
fps:Push(61)
```

Methods: `Push(value)`, `SetValues(values)`, `Clear()`.

## Progress

```lua
local progress = tab:CreateProgress({
	Title = "Download",
	Range = { 0, 100 },
	Value = 35,
	Icon = "lucide:cloud-download",
	Format = function(value, _, max)
		return tostring(value) .. " of " .. tostring(max)
	end,
})
```

Supports `Steps`, `Indeterminate`, `Text`, `ShowValue`. Methods: `Set`, `SetRange`, `SetText`, `SetIndeterminate`, `Get`, `GetPercentage`.

## Code and Console

```lua
local code = tab:CreateCode({
	Title = "Example",
	Code = "print('hello')",
	CanCopy = true,
	MaxHeight = 240,
})

local console = tab:CreateConsole({
	Title = "Event Log",
	Text = "Ready",
	Height = 140,
	Follow = true,
	MaxLines = 200,
})
console:Append("line one\nline two")
console:Clear()
local copied = console:Copy()
```

## Image

```lua
local image = tab:CreateImage({
	Image = "rbxthumb://type=AvatarHeadShot&id=1&w=420&h=420",
	AspectRatio = 1.6,
	Caption = "Preview",
	OnClick = function() end,
})
```

Methods: `Set`, `SetHeight`, `SetAspectRatio`.

## Viewport

```lua
local viewport = tab:CreateViewport({
	Object = workspace.SomeModel,
	Height = 170,
	Interactive = true,
})
```

Methods: `SetObject`, `SetHeight`, `Focus`.
