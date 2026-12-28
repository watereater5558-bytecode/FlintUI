local Capabilities = require("./Capabilities")
local Services = require("./Services")

local Haptic = {
	Enabled = false,
	_Effects = {},
	_Types = {},
	_Container = nil,
}

local function ResolveTypes()
	local types = {}
	if not Capabilities.HapticEffect then
		return types
	end
	pcall(function()
		types.Click = Enum.HapticEffectType.UIHover or Enum.HapticEffectType.UIClick
	end)
	pcall(function()
		types.Notify = Enum.HapticEffectType.UIClick
	end)
	return types
end

Haptic._Types = ResolveTypes()

function Haptic.SetContainer(container)
	Haptic._Container = container
end

local function GetEffect(kind)
	local effectType = Haptic._Types[kind]
	if not effectType then
		return nil
	end
	local existing = Haptic._Effects[kind]
	if existing and existing.Parent then
		return existing
	end
	local ok, effect = pcall(Instance.new, "HapticEffect")
	if not ok or not effect then
		return nil
	end
	local configured = pcall(function()
		effect.Type = effectType
		effect.Parent = Haptic._Container or Services.Container
	end)
	if not configured then
		pcall(effect.Destroy, effect)
		return nil
	end
	Haptic._Effects[kind] = effect
	return effect
end

function Haptic.Play(kind)
	if not Haptic.Enabled or not Haptic._Types[kind] then
		return
	end
	local effect = GetEffect(kind)
	if effect then
		pcall(function()
			effect:Play()
		end)
	end
end

function Haptic.Click()
	Haptic.Play("Click")
end

function Haptic.Notify()
	Haptic.Play("Notify")
end

function Haptic.Success()
	Haptic.Play("Notify")
end

function Haptic.Error()
	Haptic.Play("Click")
end

function Haptic.SetEnabled(enabled)
	Haptic.Enabled = enabled == true
	if not Haptic.Enabled then
		for kind, effect in Haptic._Effects do
			pcall(effect.Destroy, effect)
			Haptic._Effects[kind] = nil
		end
	end
end

return Haptic
