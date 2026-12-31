--!strict
-- O clipe de balas na recarga: a mão o busca fora da tela, leva até cima da arma, empurra para
-- dentro da caixa e volta. Só na 1ª pessoa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelParts = require(script.Parent.ViewModelParts)

-- Frações da duração da recarga em que cada fase começa. Antes de RAISE_AT, a mão vai buscar o
-- clipe; de RELEASE_AT em diante, volta para a arma
local RAISE_AT = 0.2
local INSERT_AT = 0.47
local RELEASE_AT = 0.66

type State = {
	_clip: ViewModelConfig.Clip,
	_model: Model,
	_clipParts: { ViewModelParts.Moving },
	_arm: ViewModelConfig.ArmSpec, -- o braço que leva o clipe, em repouso
	_armParts: { ViewModelParts.Moving },
	_insertedHand: Vector3, -- onde a mão fica com o clipe já dentro da caixa
	_raisedHand: Vector3, -- e com o clipe em cima da arma, antes de empurrar
	_hand: SpringModule.Spring<Vector3>,
	_target: Vector3, -- o alvo atual da mola da mão
	_progress: number, -- fração da recarga que já passou; 1 fora dela
	_duration: number,
}

local ViewModelClip = {}
ViewModelClip.__index = ViewModelClip

export type ViewModelClip = typeof(setmetatable({} :: State, ViewModelClip))

-- O modelo precisa estar recém-montado, com o pivô na origem. nil se o item não tiver clipe
function ViewModelClip.new(item: ViewModelConfig.Item, model: Model): ViewModelClip?
	local clip = item.Clip
	if not clip then
		return nil
	end

	local clipParts = ViewModelParts.collect(model, { clip.PartName })
	assert(#clipParts == 1, `item "{item.ToolName}" sem a peça do clipe "{clip.PartName}"`)

	local arm = ViewModelParts.findArm(item, clip.ArmLimb)
	local insertedHand = clipParts[1].base.Position + clip.HandOffset
	local hand = SpringModule.new(arm.Hand, {
		Frequency = clip.Spring.Frequency,
		DampingRatio = clip.Spring.DampingRatio,
		Manual = true,
	})

	return setmetatable({
		_clip = clip,
		_model = model,
		_clipParts = clipParts,
		_arm = arm,
		_armParts = ViewModelParts.collect(model, { clip.ArmLimb }),
		_insertedHand = insertedHand,
		_raisedHand = insertedHand + clip.RaisedOffset,
		_hand = hand,
		_target = arm.Hand,
		_progress = 1,
		_duration = 1,
	}, ViewModelClip)
end

function ViewModelClip.start(self: ViewModelClip, duration: number)
	self._progress = 0
	self._duration = duration
end

-- O clipe volta a ficar escondido na hora, e a mão volta para a arma
function ViewModelClip.cancel(self: ViewModelClip)
	self._progress = 1
end

local function findHandTarget(self: ViewModelClip): Vector3
	local progress = self._progress
	if progress >= RELEASE_AT then
		return self._arm.Hand
	end
	if progress >= INSERT_AT then
		return self._insertedHand
	end
	if progress >= RAISE_AT then
		return self._raisedHand
	end

	return self._clip.PickupHand
end

-- Chamado depois de o item ser posicionado
function ViewModelClip.update(self: ViewModelClip, deltaTime: number)
	self._progress = math.min(self._progress + deltaTime / self._duration, 1)
	-- Só na troca de fase: a mola aloca a cada alvo novo
	local target = findHandTarget(self)
	if target ~= self._target then
		self._target = target
		self._hand:SetTarget(target)
	end
	self._hand:Step(deltaTime)

	local hand = self._hand:GetPosition()
	local isHeld = self._progress >= RAISE_AT and self._progress < RELEASE_AT
	local clipOffset = if isHeld then hand - self._insertedHand else Vector3.zero

	local pivot = self._model:GetPivot()
	ViewModelParts.move(self._clipParts, pivot, CFrame.new(clipOffset))
	ViewModelParts.move(self._armParts, pivot, ViewModelParts.pointArm(self._arm, hand))
end

function ViewModelClip.Destroy(self: ViewModelClip)
	self._hand:Destroy()
end

return ViewModelClip
