# Elements Overview

Every element is available as `tab:CreateX(props)` and `tab:X(props)`. Containers such as groups, stacks, and accordions expose the same methods for nested elements.

## Common methods

Value elements support:

| Method | Description |
| --- | --- |
| `Set(value, silent?)` | Updates the value, optionally skipping callbacks |
| `Reset()` | Restores the default value silently |
| `SetEnabled(enabled, reason?)` | Enables or locks the control |
| `Lock(reason?)`, `Unlock()`, `IsLocked()` | Lock helpers |
| `SetVisible(visible)` | Shows or hides the element |
| `SetTitle(text)`, `SetDescription(text)`, `SetIcon(icon)` | Updates labels and icon |
| `Destroy()` | Removes the element |
| `OnChanged` | Signal fired with the new value |
| `Value`, `value` | Current value |

## Element list

| Category | Elements |
| --- | --- |
| Controls | Toggle, Switch, Checkbox, Slider, RangeSlider, Stepper, Segmented, Chips, Input, Dropdown, Colorpicker, Keybind, Button, ButtonGroup, Custom |
| Display | Paragraph, Label, Divider, Space, Badge, Callout, KeyValue, Stat, Sparkline, Progress, Code, Console, Image, Viewport |
| Layout | Section, Group, HStack, VStack, Accordion |

See [Controls](/elements/controls), [Display](/elements/display), and [Layout](/elements/layout) for properties and examples.
