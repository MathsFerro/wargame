--!strict
-- Suaviza a pose de um personagem R6 deitado (atributo publicado pelo server) e o faz rastejar.
-- O tronco vai no C0 da RootJoint; o Transform, que a animação escreve, precisa ser sobrescrito em
-- PreSimulation. Cabeça e braços são do AimPose.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local CrouchPoseModule = require(ReplicatedStorage.Shared.Modules.CrouchPoseModule)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local JOINT_WAIT_TIMEOUT = 10

type State = {
	_character: Model,
	_rootPart: BasePart,
	_rootJoint: Motor6D,
	_rightHip: Motor6D,
	_leftHip: Motor6D,
	_amount: SpringModule.Spring<number>, -- 0 em pé, 1 deitado
	_targetAmount: number,
	_phase: number, -- do ciclo de rastejar
	_intensity: number, -- 0 parado, 1 na velocidade de rastejar
}

local CrouchPose = {}
CrouchPose.__index = CrouchPose

export type CrouchPose = typeof(setmetatable({} :: State, CrouchPose))

local function waitForMotor(parent: Instance, name: string): Motor6D?
	local motor = parent:WaitForChild(name, JOINT_WAIT_TIMEOUT)

	return if motor and motor:IsA("Motor6D") then motor else nil
end

-- Espera as juntas replicarem. Retorna nil se o personagem não for R6
function CrouchPose.new(character: Model): CrouchPose?
	local rootPart = character:WaitForChild("HumanoidRootPart", JOINT_WAIT_TIMEOUT)
	local torso = character:WaitForChild("Torso", JOINT_WAIT_TIMEOUT)
	if not rootPart or not rootPart:IsA("BasePart") or not torso then
		return nil
	end

	local rootJoint = waitForMotor(rootPart, "RootJoint")
	local rightHip = waitForMotor(torso, "Right Hip")
	local leftHip = waitForMotor(torso, "Left Hip")
	if not rootJoint or not rightHip or not leftHip then
		return nil
	end

	-- Quem entra depois já encontra o personagem deitado, sem transição
	local amount = if CrouchPoseModule.isProne(character) then 1 else 0

	return setmetatable({
		_character = character,
		_rootPart = rootPart,
		_rootJoint = rootJoint,
		_rightHip = rightHip,
		_leftHip = leftHip,
		_amount = SpringModule.new(amount, {
			Frequency = CrouchConfig.Spring.Frequency,
			DampingRatio = CrouchConfig.Spring.DampingRatio,
			Manual = true,
		}),
		_targetAmount = amount,
		_phase = 0,
		_intensity = 0,
	}, CrouchPose)
end

function CrouchPose.amount(self: CrouchPose): number
	return math.clamp(self._amount:GetPosition(), 0, 1)
end

local function advanceCrawl(self: CrouchPose, deltaTime: number)
	local velocity = self._rootPart.AssemblyLinearVelocity
	local speed = Vector2.new(velocity.X, velocity.Z).Magnitude

	self._phase = (self._phase + speed * deltaTime * CrouchConfig.CrawlRadiansPerStud)
		% (2 * math.pi)
	self._intensity = math.clamp(speed / CrouchConfig.WalkSpeed, 0, 1)
end

-- Abertura de um membro rente ao chão: cada lado avança em uma metade do ciclo
local function swing(self: CrouchPose, side: number, spread: number): CFrame
	local reach = math.max(0, math.sin(self._phase) * side) * self._intensity

	return CFrame.Angles(0, 0, side * spread * reach)
end

-- side é 1 no braço direito e -1 no esquerdo. Cada braço avança com a perna oposta
function CrouchPose.armSwing(self: CrouchPose, side: number): CFrame
	return swing(self, -side, CrouchConfig.CrawlArmSpread)
end

local function crawlLeg(motor: Motor6D, rotation: CFrame, amount: number)
	local target = CrouchPoseModule.limbTransform(motor.C0, rotation)
	motor.Transform = motor.Transform:Lerp(target, amount)
end

function CrouchPose.update(self: CrouchPose, deltaTime: number)
	local target = if CrouchPoseModule.isProne(self._character) then 1 else 0
	if target ~= self._targetAmount then
		self._targetAmount = target
		self._amount:SetTarget(target)
	end
	self._amount:Step(deltaTime)

	-- Escrito todo frame: o C0 final que o server replica não pode cortar a transição
	local amount = self:amount()
	self._rootJoint.C0 = CrouchPoseModule.rootC0(amount)
	if amount <= 0 then
		return
	end

	advanceCrawl(self, deltaTime)
	self._rootJoint.Transform = self._rootJoint.Transform:Lerp(CFrame.identity, amount)
	crawlLeg(self._rightHip, swing(self, 1, CrouchConfig.CrawlLegSpread), amount)
	crawlLeg(self._leftHip, swing(self, -1, CrouchConfig.CrawlLegSpread), amount)
end

function CrouchPose.Destroy(self: CrouchPose)
	self._amount:Destroy()
end

return CrouchPose
