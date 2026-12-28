local Anim = require("../core/Anim")
local Fonts = require("../core/Fonts")
local Primitives = require("./Primitives")
local Services = require("../core/Services")
local Theme = require("../core/Theme")

local Tooltip = {}
Tooltip.__index = Tooltip

function Tooltip.new(screenGui)
	local self = setmetatable({
		ScreenGui = screenGui,
		Frame = nil,
		Label = nil,
		Scale = nil,
		_Token = 0,
		_ActiveTarget = nil,
		_Visible = false,
	}, Tooltip)

	local frame = Primitives.Create("Frame", {
		Name = "FlintUI_Tooltip",
		Parent = screenGui,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 9500,
	})
	Primitives.Corner(frame, 10)
	Theme:Bind(frame, "BackgroundColor3", "Tooltip")
	Primitives.Stroke(frame, "CardBorder", 1, 0)
	Primitives.TopHighlight(frame, 20, 0.5, 9501)
	Primitives.Shadow(frame, "Shadow", 20, 8, -4, -4, 0.25)
	Primitives.Create("UIPadding", {
		Parent = frame,
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	})
	Primitives.Create("UISizeConstraint", {
		Parent = frame,
		MaxSize = Vector2.new(260, 140),
	})
	local scale = Primitives.Create("UIScale", {
		Parent = frame,
		Scale = 0.94,
	})
	local label = Primitives.Create("TextLabel", {
		Name = "Text",
		Parent = frame,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = 12,
		FontFace = Fonts.Get("Medium"),
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
		ZIndex = 9502,
	})
	Theme:Bind(label, "TextColor3", "TooltipText")

	self.Frame = frame
	self.Label = label
	self.Scale = scale
	return self
end

function Tooltip:Show(target, text)
	if not self.Frame or not text or text == "" then
		return
	end
	self._Token += 1
	local token = self._Token
	self._ActiveTarget = target
	self.Label.Text = tostring(text)

	task.delay(0.28, function()
		if self._Token ~= token or self._ActiveTarget ~= target or not self.Frame or not self.Frame.Parent then
			return
		end
		local vp = Services.Viewport()
		local mouseOk, mouse = pcall(function()
			return Services.UserInputService:GetMouseLocation()
		end)
		local posX = (mouseOk and mouse and mouse.X or 200) + 14
		local posY = (mouseOk and mouse and mouse.Y or 200) + 18
		if posX + 260 > vp.X - 12 then
			posX = math.max(12, vp.X - 272)
		end
		if posY + 60 > vp.Y - 12 then
			posY = math.max(12, posY - 64)
		end
		self.Frame.Position = UDim2.fromOffset(posX, posY)
		self.Frame.Visible = true
		self._Visible = true
		self.Scale.Scale = 0.94
		Anim.Scale(self.Scale, 1, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
end

function Tooltip:Hide(target)
	if target ~= nil and self._ActiveTarget ~= target then
		return
	end
	self._Token += 1
	self._ActiveTarget = nil
	self._Visible = false
	if self.Frame then
		self.Frame.Visible = false
	end
end

function Tooltip:Attach(target, textProvider)
	if not target then
		return nil
	end
	local enterConn = target.MouseEnter:Connect(function()
		local text = typeof(textProvider) == "function" and textProvider() or textProvider
		if text and text ~= "" then
			self:Show(target, text)
		end
	end)
	local leaveConn = target.MouseLeave:Connect(function()
		self:Hide(target)
	end)
	return {
		Disconnect = function()
			enterConn:Disconnect()
			leaveConn:Disconnect()
			self:Hide(target)
		end,
	}
end

function Tooltip:Destroy()
	self:Hide()
	if self.Frame then
		Theme:Cleanup(self.Frame)
		if self.Frame.Parent then
			self.Frame:Destroy()
		end
		self.Frame = nil
	end
end

return Tooltip
