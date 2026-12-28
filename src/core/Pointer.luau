local Services = require("./Services")
local Util = require("./Util")

local Pointer = {}

function Pointer.Get(input)
	local userInput = Services.UserInputService
	if input and input.UserInputType == Enum.UserInputType.Touch then
		return Vector2.new(input.Position.X, input.Position.Y)
	end
	local ok, location = pcall(function()
		return userInput:GetMouseLocation()
	end)
	if ok and location then
		return Vector2.new(location.X, location.Y)
	end
	return Vector2.new(input and input.Position.X or 0, input and input.Position.Y or 0)
end

function Pointer.Matches(startInput, input)
	if not startInput or not input then
		return false
	end
	if startInput.UserInputType == Enum.UserInputType.Touch then
		return startInput == input
	end
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.MouseButton1
end

function Pointer.Releases(startInput, input)
	if not startInput or not input then
		return false
	end
	return startInput == input
		or (
			startInput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseButton1
		)
end

function Pointer.Bind(options)
	options = options or {}
	local target = options.Target
	local userInput = Services.UserInputService
	local activeInput = nil
	local connections = {}

	local function Disconnect()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		activeInput = nil
	end

	connections[#connections + 1] = target.InputBegan:Connect(function(input)
		if activeInput then
			return
		end
		if not Util.IsClickInput(input) then
			return
		end
		if options.CanStart and not options.CanStart(input) then
			return
		end
		activeInput = input
		local cursor = Pointer.Get(input)
		if options.Start then
			options.Start(input, cursor)
		end
	end)

	connections[#connections + 1] = userInput.InputChanged:Connect(function(input)
		if not activeInput or not Pointer.Matches(activeInput, input) then
			return
		end
		if options.Move then
			options.Move(Pointer.Get(input), input)
		end
	end)

	connections[#connections + 1] = userInput.InputEnded:Connect(function(input)
		if not activeInput or not Pointer.Releases(activeInput, input) then
			return
		end
		activeInput = nil
		if options.End then
			options.End(Pointer.Get(input), input)
		end
	end)

	connections[#connections + 1] = userInput.WindowFocusReleased:Connect(function()
		if activeInput then
			activeInput = nil
			if options.Cancel then
				options.Cancel()
			end
		end
	end)

	return {
		Disconnect = Disconnect,
		IsActive = function()
			return activeInput ~= nil
		end,
	}
end

return Pointer
