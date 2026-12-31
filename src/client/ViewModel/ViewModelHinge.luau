--!strict
-- Peças que abrem em torno de um eixo na recarga e fecham depois: o tambor do revólver, que também
-- gira a cada tiro, e os canos da escopeta de cano serrado. Só na 1ª pessoa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelParts = require(script.Parent.ViewModelParts)

type State = {
	_hinge: ViewModelConfig.Hinge,
	_model: Model,
	_moving: { ViewModelParts.Moving },
	_arm: ViewModelConfig.ArmSpec?, -- o braço que acompanha as peças, em repouso
	_armParts: { ViewModelParts.Moving },
	_openness: SpringModule.Spring<number>, -- 0 fechado, 1 aberto
	_closesIn: number?, -- segundos até começar a fechar sozinho
	_sinceShot: number, -- segundos desde o último tiro
}

local ViewModelHinge = {}
ViewModelHinge.__index = ViewModelHinge

export type ViewModelHinge = typeof(setmetatable({} :: State, ViewModelHinge))

-- O modelo precisa estar recém-montado, com o pivô na origem. nil se o item não tiver dobradiça
function ViewModelHinge.new(item: ViewModelConfig.Item, model: Model): ViewModelHinge?
	local hinge = item.Hinge
	if not hinge then
		return nil
	end

	local armLimb = hinge.ArmLimb
	local openness = SpringModule.new(0, {
		Frequency = hinge.Spring.Frequency,
		DampingRatio = hinge.Spring.DampingRatio,
		Manual = true,
	})

	return setmetatable({
		_hinge = hinge,
		_model = model,
		_moving = ViewModelParts.collect(model, hinge.PartNames),
		_arm = if armLimb then ViewModelParts.findArm(item, armLimb) else nil,
		_armParts = if armLimb then ViewModelParts.collect(model, { armLimb }) else {},
		_openness = openness,
		_closesIn = nil :: number?,
		_sinceShot = math.huge,
	}, ViewModelHinge)
end

function ViewModelHinge.cycle(self: ViewModelHinge)
	self._sinceShot = 0
end

-- duration é o tempo da recarga que começou agora. Já aberto, continua aberto
function ViewModelHinge.open(self: ViewModelHinge, duration: number)
	local closeBefore = self._hinge.CloseBefore
	self._closesIn = if closeBefore then duration - closeBefore else nil
	self._openness:SetTarget(1)
end

function ViewModelHinge.close(self: ViewModelHinge)
	self._closesIn = nil
	self._openness:SetTarget(0)
end

local function countDownToClose(self: ViewModelHinge, deltaTime: number)
	local closesIn = self._closesIn
	if not closesIn then
		return
	end

	if closesIn <= deltaTime then
		self:close()
		return
	end

	self._closesIn = closesIn - deltaTime
end

-- Giro em volta do próprio eixo Z. No fim dele, a volta a zero não aparece: o giro é de uma face
-- inteira
local function getSpin(self: ViewModelHinge): CFrame
	local spin = self._hinge.Spin
	if not spin or self._sinceShot >= spin.Duration then
		return CFrame.identity
	end

	local angle = spin.Angle * self._sinceShot / spin.Duration

	return CFrame.new(spin.Center) * CFrame.Angles(0, 0, angle) * CFrame.new(-spin.Center)
end

-- Chamado depois de o item ser posicionado
function ViewModelHinge.update(self: ViewModelHinge, deltaTime: number)
	self._sinceShot += deltaTime
	countDownToClose(self, deltaTime)
	self._openness:Step(deltaTime)

	local hinge = self._hinge
	local rotation = hinge.Rotation * self._openness:GetPosition()
	local transform = CFrame.new(hinge.Pivot)
		* CFrame.Angles(rotation.X, rotation.Y, rotation.Z)
		* CFrame.new(-hinge.Pivot)

	local pivot = self._model:GetPivot()
	ViewModelParts.move(self._moving, pivot, transform * getSpin(self))

	local arm = self._arm
	if arm then
		local armTransform = ViewModelParts.pointArm(arm, transform * arm.Hand)
		ViewModelParts.move(self._armParts, pivot, armTransform)
	end
end

function ViewModelHinge.Destroy(self: ViewModelHinge)
	self._openness:Destroy()
end

return ViewModelHinge
