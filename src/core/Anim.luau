local Services = require("./Services")

local Anim = {}

function Anim.Tween(instance, duration, properties, style, direction)
	if not instance then
		return nil
	end
	duration = duration or 0.2
	style = style or Enum.EasingStyle.Quad
	direction = direction or Enum.EasingDirection.Out
	local ok, tween = pcall(function()
		local tweenInfo = TweenInfo.new(duration, style, direction)
		local created = Services.TweenService:Create(instance, tweenInfo, properties)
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
