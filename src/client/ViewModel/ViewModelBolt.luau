--!strict
-- O ciclo do ferrolho depois de cada tiro: a mão vai à alavanca, levanta, puxa, empurra, abaixa e
-- volta. Só na 1ª pessoa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelParts = require(script.Parent.ViewModelParts)

type State = {
	_bolt: ViewModelConfig.Bolt,
	_model: Model,
	_boltParts: { ViewModelParts.Moving },
	_armParts: { ViewModelParts.Moving },
	_arm: ViewModelConfig.ArmSpec, -- o braço que puxa, em repouso
	_knob: Vector3, -- posição de repouso da bola da alavanca
	_elapsed: number, -- segundos desde o último tiro
}

local ViewModelBolt = {}
ViewModelBolt.__index = ViewModelBolt

export type ViewModelBolt = typeof(setmetatable({} :: State, ViewModelBolt))

local function findKnob(item: ViewModelConfig.Item, partName: string): Vector3
	for _, spec in item.Parts do
		if spec.Name == partName then
			return spec.Offset.Position
		end
	end

	error(`item "{item.ToolName}" sem a peça do ferrolho "{partName}"`)
end

-- O modelo precisa estar recém-montado, com o pivô na origem. nil se o item não tiver ferrolho
function ViewModelBolt.new(item: ViewModelConfig.Item, model: Model): ViewModelBolt?
	local bolt = item.Bolt
	if not bolt then
		return nil
	end

	return setmetatable({
		_bolt = bolt,
		_model = model,
		_boltParts = ViewModelParts.collect(model, bolt.PartNames),
		_armParts = ViewModelParts.collect(model, { bolt.ArmLimb }),
		_arm = ViewModelParts.findArm(item, bolt.ArmLimb),
		_knob = findKnob(item, bolt.KnobPartName),
		_elapsed = math.huge,
	}, ViewModelBolt)
end

function ViewModelBolt.cycle(self: ViewModelBolt)
	self._elapsed = 0
end

-- De 0 (até from) a 1 (a partir de to), saindo e chegando devagar
local function ramp(progress: number, from: number, to: number): number
	local alpha = math.clamp((progress - from) / (to - from), 0, 1)

	return alpha * alpha * (3 - 2 * alpha)
end

-- Chamado depois de o item ser posicionado
function ViewModelBolt.update(self: ViewModelBolt, deltaTime: number)
	self._elapsed += deltaTime
	local bolt = self._bolt
	local progress = math.clamp((self._elapsed - bolt.Delay) / bolt.Duration, 0, 1)

	-- Frações da duração em que cada fase começa e termina
	local handWeight = ramp(progress, 0, 0.2) - ramp(progress, 0.85, 1)
	local lift = ramp(progress, 0.2, 0.35) - ramp(progress, 0.75, 0.85)
	local pull = ramp(progress, 0.35, 0.55) - ramp(progress, 0.55, 0.75)

	local boltTransform = CFrame.new(0, 0, pull * bolt.Travel)
		* CFrame.new(bolt.Axis)
		* CFrame.Angles(0, 0, lift * bolt.LiftAngle)
		* CFrame.new(-bolt.Axis)

	-- O cotovelo fica parado, e o braço aponta para onde a mão está
	local arm = self._arm
	local grip = boltTransform * self._knob + bolt.HandOffset
	local hand = arm.Hand:Lerp(grip, handWeight)
	local armTransform = ViewModelParts.pointArm(arm, hand)

	local pivot = self._model:GetPivot()
	ViewModelParts.move(self._boltParts, pivot, boltTransform)
	ViewModelParts.move(self._armParts, pivot, armTransform)
end

return ViewModelBolt
