--!strict
-- O gesto de arremesso de um personagem, a partir do que o server publica nele: a pose do braço
-- direito e o item escondido na mão, porque o dele já está no ar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local HeldPoseConfig = require(ReplicatedStorage.Shared.HeldPoseConfig)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)

local ANIMATION = ThrowableConfig.Animation

type State = {
	_character: Model,
	-- O próprio item já é escondido pela 1ª pessoa, e mostrá-lo aqui o deixaria dobrado
	_hidesItem: boolean,
	_hidden: { BasePart },
}

local ThrowPose = {}
ThrowPose.__index = ThrowPose

export type ThrowPose = typeof(setmetatable({} :: State, ThrowPose))

function ThrowPose.new(character: Model, hidesItem: boolean): ThrowPose
	return setmetatable({
		_character = character,
		_hidesItem = hidesItem,
		_hidden = {},
	}, ThrowPose)
end

local function lerp(from: number, to: number, alpha: number): number
	return from + (to - from) * alpha
end

-- Rápido na saída, freando no fim
local function getArm(progress: number): HeldPoseConfig.Arm
	local alpha = 1 - (1 - progress) ^ 2
	local from, to = ANIMATION.StartArm, ANIMATION.EndArm

	return {
		Pitch = lerp(from.Pitch, to.Pitch, alpha),
		Yaw = lerp(from.Yaw, to.Yaw, alpha),
		Extend = lerp(from.Extend, to.Extend, alpha),
	}
end

local function showItem(self: ThrowPose)
	for _, part in self._hidden do
		part.LocalTransparencyModifier = 0
	end
	table.clear(self._hidden)
end

local function hideItem(self: ThrowPose)
	if not self._hidesItem or #self._hidden > 0 then
		return
	end

	local tool = self._character:FindFirstChildOfClass("Tool")
	if not tool or not ThrowableConfig.Throwables[tool.Name] then
		return
	end

	for _, descendant in tool:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = 1
			table.insert(self._hidden, descendant)
		end
	end
end

-- nil fora do gesto
function ThrowPose.update(self: ThrowPose): HeldPoseConfig.Arm?
	local thrownAt = self._character:GetAttribute(ThrowableConfig.ThrownAtAttribute)
	local elapsed = if type(thrownAt) == "number"
		then Workspace:GetServerTimeNow() - thrownAt
		else math.huge
	if elapsed >= ANIMATION.Duration then
		showItem(self)
		return nil
	end

	hideItem(self)

	return getArm(math.max(0, elapsed) / ANIMATION.Duration)
end

function ThrowPose.Destroy(self: ThrowPose)
	showItem(self)
end

return ThrowPose
