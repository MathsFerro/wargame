--!strict
-- Suaviza a pose das pernas de um personagem R6 agachado (atributo publicado pelo server). A pose
-- vai no C0, que a animação de andar não sobrescreve. O server aplica a mesma, de uma vez.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local CrouchPoseModule = require(ReplicatedStorage.Shared.Modules.CrouchPoseModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local JOINT_WAIT_TIMEOUT = 10

type Leg = { motor: Motor6D, hip: CrouchPoseModule.Hip }

type State = {
	_character: Model,
	_legs: { Leg },
	_amount: SpringModule.Spring<number>, -- 0 em pé, 1 agachado
	_targetAmount: number,
}

local CrouchPose = {}
CrouchPose.__index = CrouchPose

export type CrouchPose = typeof(setmetatable({} :: State, CrouchPose))

local function waitForLegs(torso: Instance): { Leg }?
	local legs: { Leg } = {}
	for _, hip in CrouchPoseModule.Hips do
		local motor = torso:WaitForChild(hip.jointName, JOINT_WAIT_TIMEOUT)
		if not motor or not motor:IsA("Motor6D") then
			return nil
		end
		table.insert(legs, { motor = motor, hip = hip })
	end

	return legs
end

local function isCrouching(character: Model): boolean
	return character:GetAttribute(CrouchConfig.CrouchingAttribute) == true
end

-- Espera as juntas replicarem. Retorna nil se o personagem não for R6
function CrouchPose.new(character: Model): CrouchPose?
	local torso = character:WaitForChild("Torso", JOINT_WAIT_TIMEOUT)
	if not torso then
		return nil
	end

	local legs = waitForLegs(torso)
	if not legs then
		return nil
	end

	-- Quem entra depois já encontra o personagem agachado, sem transição
	local amount = if isCrouching(character) then 1 else 0

	return setmetatable({
		_character = character,
		_legs = legs,
		_amount = SpringModule.new(amount, {
			Frequency = CrouchConfig.Spring.Frequency,
			DampingRatio = CrouchConfig.Spring.DampingRatio,
			Manual = true,
		}),
		_targetAmount = amount,
	}, CrouchPose)
end

function CrouchPose.update(self: CrouchPose, deltaTime: number)
	local target = if isCrouching(self._character) then 1 else 0
	if target ~= self._targetAmount then
		self._targetAmount = target
		self._amount:SetTarget(target)
	end
	self._amount:Step(deltaTime)

	-- Escrito todo frame: o C0 final que o server replica não pode cortar a transição
	local amount = self._amount:GetPosition()
	for _, leg in self._legs do
		leg.motor.C0 = CrouchPoseModule.hipC0(leg.hip, amount)
	end
end

function CrouchPose.Destroy(self: CrouchPose)
	self._amount:Destroy()
end

return CrouchPose
