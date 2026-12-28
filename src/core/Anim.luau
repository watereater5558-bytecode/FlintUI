local Services = require("./Services")

local Anim = {
	ReducedMotion = false,
	_InfoCache = {},
}

local function GetInfo(duration, style, direction)
	local key = string.format("%.3f:%s:%s", duration, tostring(style), tostring(direction))
	local info = Anim._InfoCache[key]
	if not info then
		info = TweenInfo.new(duration, style, direction)
		Anim._InfoCache[key] = info
	end
	return info
end

function Anim.Tween(instance, duration, properties, style, direction)
	if not instance then
		return nil
	end
	duration = duration or 0.2
	if Anim.ReducedMotion and duration > 0.08 then
		duration = 0.08
	end
	style = style or Enum.EasingStyle.Quad
	direction = direction or Enum.EasingDirection.Out
	local ok, tween = pcall(function()
		local created = Services.TweenService:Create(instance, GetInfo(duration, style, direction), properties)
		created:Play()
		return created
	end)
	if ok then
		return tween
	end
	pcall(function()
		for property, value in properties do
			instance[property] = value
		end
	end)
	return nil
end

function Anim.Cancel(tween)
	if tween then
		pcall(function()
			tween:Cancel()
		end)
	end
end

function Anim.Set(instance, properties)
	if not instance then
		return
	end
	for property, value in properties do
		pcall(function()
			instance[property] = value
		end)
	end
end

function Anim.Scale(scaleObject, target, duration, style, direction)
	if not scaleObject then
		return nil
	end
	return Anim.Tween(scaleObject, duration or 0.2, {
		Scale = target,
	}, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out)
end

return Anim
