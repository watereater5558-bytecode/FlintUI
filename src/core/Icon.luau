local Fonts = require("./Fonts")
local Icons = require("./Icons")
local Theme = require("./Theme")

local Icon = {}

local function MakeImage(parent)
	local image = Instance.new("ImageLabel")
	image.Name = "Glyph"
	image.BackgroundTransparency = 1
	image.BorderSizePixel = 0
	image.Size = UDim2.fromScale(1, 1)
	image.Position = UDim2.fromScale(0, 0)
	image.ScaleType = Enum.ScaleType.Fit
	image.Parent = parent
	return image
end

local function MakeFallback(parent, glyph, colorSpec)
	local label = Instance.new("TextLabel")
	label.Name = "Fallback"
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Size = UDim2.fromScale(1, 1)
	label.Position = UDim2.fromScale(0, 0)
	label.Text = glyph
	label.FontFace = Fonts.Get("SemiBold")
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.RichText = false
	label.Parent = parent
	Theme:Bind(label, "TextColor3", colorSpec)
	return label
end

function Icon.Create(options)
	options = options or {}
	local size = options.Size or 18
	local width, height = size, size
	if typeof(size) == "Vector2" then
		width = size.X
		height = size.Y
	end
	local frame = Instance.new("Frame")
	frame.Name = options.Name or "Icon"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromOffset(width, height)
	frame.ClipsDescendants = false
	frame.Active = false

	local handle = {
		Instance = frame,
		Icon = options.Icon,
		Color = options.Color or "Icon",
		Colors = options.Colors,
		Type = options.Type,
		Alive = true,
		_Children = {},
		_ReadyConnection = nil,
	}

	local function Clear()
		for _, child in handle._Children do
			if child and child.Parent then
				child:Destroy()
			end
		end
		table.clear(handle._Children)
	end

	function handle.Render()
		if not handle.Alive then
			return
		end
		Clear()
		local resolved = Icons.Resolve(handle.Icon, handle.Type)
		local colors = handle.Colors
		if resolved then
			local primaryColor = colors and colors[1] or handle.Color
			local function AddImage(sheet, rectSize, rectOffset, colorSpec, zIndex)
				local image = MakeImage(frame)
				image.Image = sheet
				if rectSize and rectOffset and (rectSize.X > 0 or rectSize.Y > 0) then
					image.ImageRectSize = rectSize
					image.ImageRectOffset = rectOffset
				end
				image.ZIndex = zIndex
				Theme:Bind(image, "ImageColor3", colorSpec or primaryColor)
				handle._Children[#handle._Children + 1] = image
				return image
			end
			if resolved.Direct then
				AddImage(resolved.Direct, nil, nil, primaryColor, 1)
			elseif resolved.Sheet then
				AddImage(resolved.Sheet, resolved.RectSize, resolved.RectOffset, primaryColor, 1)
				if resolved.Parts then
					for index, part in resolved.Parts do
						local partColor = (colors and colors[index + 1]) or primaryColor
						if part.Direct then
							AddImage(part.Direct, nil, nil, partColor, index + 1)
						elseif part.Sheet then
							AddImage(part.Sheet, part.RectSize, part.RectOffset, partColor, index + 1)
						end
					end
				end
			end
			if #handle._Children == 0 then
				handle._Children[#handle._Children + 1] =
					MakeFallback(frame, Icons.FallbackGlyph(handle.Icon), primaryColor)
			end
		else
			handle._Children[#handle._Children + 1] =
				MakeFallback(frame, Icons.FallbackGlyph(handle.Icon), colors and colors[1] or handle.Color)
		end
	end

	function handle.SetColor(_, color)
		handle.Color = color
		handle.Render()
		return handle
	end

	function handle.SetSize(_, newSize)
		local w, h = newSize, newSize
		if typeof(newSize) == "Vector2" then
			w = newSize.X
			h = newSize.Y
		end
		frame.Size = UDim2.fromOffset(w, h)
		return handle
	end

	function handle.Set(_, icon, color)
		local iconChanged = handle.Icon ~= icon
		local colorChanged = color ~= nil and handle.Color ~= color
		handle.Icon = icon
		if color ~= nil then
			handle.Color = color
		end
		if iconChanged or colorChanged then
			handle.Render()
		end
		return handle
	end

	function handle.Destroy()
		if not handle.Alive then
			return
		end
		handle.Alive = false
		if handle._ReadyConnection then
			handle._ReadyConnection:Disconnect()
			handle._ReadyConnection = nil
		end
		Clear()
		if frame.Parent then
			frame:Destroy()
		end
	end

	if options.Parent then
		frame.Parent = options.Parent
	end
	handle.Render()
	if not Icons.Loaded then
		handle._ReadyConnection = Icons.Ready:Connect(function()
			if handle._ReadyConnection then
				handle._ReadyConnection:Disconnect()
				handle._ReadyConnection = nil
			end
			if handle.Alive then
				handle.Render()
			end
		end)
	end
	return handle
end

return Icon
