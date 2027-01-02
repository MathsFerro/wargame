--!strict
-- Pose de um personagem R6: os braços seguram o item na mão, e eles e a cabeça inclinam com a
-- mira. A inclinação vai no C0, que as animações não sobrescrevem. Os braços com item vão no
-- Transform, que precisa ser escrito em PreSimulation para prevalecer sobre a animação.
-- Correndo (atributo publicado pelo server), os braços com item abaixam e não seguem a mira.
-- O tronco e as pernas de quem está deitado ficam com o CrouchPose; aqui a cabeça e os braços
-- compensam o tronco deitado.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraConfig = require(ReplicatedStorage.Shared.CameraConfig)
local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local CrouchPose = require(script.Parent.Parent.Crouch.CrouchPose)
local CrouchPoseModule = require(ReplicatedStorage.Shared.Modules.CrouchPoseModule)
local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local HeldPoseConfig = require(ReplicatedStorage.Shared.HeldPoseConfig)
local HeldPoseModule = require(ReplicatedStorage.Shared.Modules.HeldPoseModule)
local MovementConfig = require(ReplicatedStorage.Shared.MovementConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ThrowPose = require(script.Parent.ThrowPose)

local settings = CameraConfig.AimPitch

local JOINT_WAIT_TIMEOUT = 10

-- appliedC0 é o último escrito aqui: o server também escreve, ao deitar e levantar
type Joint = { motor: Motor6D, originalC0: CFrame, appliedC0: CFrame? }
type Joints = { neck: Joint, rightShoulder: Joint, leftShoulder: Joint }

type State = {
	_character: Model,
	_humanoid: Humanoid,
	_joints: Joints,
	_pitch: SpringModule.Spring<number>,
	-- Para só mexer na mola e nas juntas quando algo muda: há um AimPose por jogador
	_targetPitch: number,
	_appliedPitch: number,
	_lowering: SpringModule.Spring<number>, -- 0 na pose de mira, 1 abaixado pela corrida
	_targetLowering: number,
	_appliedLowering: number,
	_heldPose: HeldPoseConfig.Pose?,
	-- Transform de cada braço; nil no que não segura item
	_rightTransform: CFrame?,
	_leftTransform: CFrame?,
	_crouch: CrouchPose.CrouchPose,
	_appliedProne: number,
	_throw: ThrowPose.ThrowPose,
}

local AimPose = {}
AimPose.__index = AimPose

export type AimPose = typeof(setmetatable({} :: State, AimPose))

local function waitForJoint(torso: Instance, name: string, originalC0: CFrame): Joint?
	local motor = torso:WaitForChild(name, JOINT_WAIT_TIMEOUT)
	if not motor or not motor:IsA("Motor6D") then
		return nil
	end

	return { motor = motor, originalC0 = originalC0 }
end

local function waitForJoints(character: Model): Joints?
	local torso = character:WaitForChild("Torso", JOINT_WAIT_TIMEOUT)
	if not torso then
		return nil
	end

	local standing = CrouchPoseModule.Standing
	local neck = waitForJoint(torso, "Neck", standing.Neck)
	local rightShoulder = waitForJoint(torso, "Right Shoulder", standing.RightShoulder)
	local leftShoulder = waitForJoint(torso, "Left Shoulder", standing.LeftShoulder)
	if not neck or not rightShoulder or not leftShoulder then
		return nil
	end

	return { neck = neck, rightShoulder = rightShoulder, leftShoulder = leftShoulder }
end

-- Espera as juntas replicarem. Retorna nil se o personagem não for R6
function AimPose.new(character: Model): AimPose?
	local humanoid = character:WaitForChild("Humanoid", JOINT_WAIT_TIMEOUT)
	local joints = waitForJoints(character)
	local crouch = CrouchPose.new(character)
	if not humanoid or not humanoid:IsA("Humanoid") or not joints or not crouch then
		return nil
	end

	return setmetatable({
		_character = character,
		_humanoid = humanoid,
		_joints = joints,
		_pitch = SpringModule.new(0, {
			Frequency = settings.Spring.Frequency,
			DampingRatio = settings.Spring.DampingRatio,
			Manual = true,
		}),
		_targetPitch = 0,
		_appliedPitch = 0,
		_lowering = SpringModule.new(0, {
			Frequency = HeldPoseConfig.SprintSpring.Frequency,
			DampingRatio = HeldPoseConfig.SprintSpring.DampingRatio,
			Manual = true,
		}),
		_targetLowering = 0,
		_appliedLowering = 0,
		_crouch = crouch,
		-- Força a primeira escrita de quem já está deitado
		_appliedProne = 0,
		_throw = ThrowPose.new(character, character ~= Players.LocalPlayer.Character),
	}, AimPose)
end

local function tilt(joint: Joint, pitch: number)
	local c0 = CrouchPoseModule.tiltC0(joint.originalC0, pitch)
	joint.motor.C0 = c0
	joint.appliedC0 = c0
end

local function isOverwritten(joint: Joint): boolean
	return joint.appliedC0 ~= nil and joint.motor.C0 ~= joint.appliedC0
end

local function armTransform(joint: Joint, arm: HeldPoseConfig.Arm, inwardSign: number): CFrame
	local aim = HeldPoseModule.armAim(arm, inwardSign)

	return joint.originalC0.Rotation:Inverse() * aim * joint.motor.C1.Rotation
end

-- O braço solto recebe nil e volta para a animação
local function releaseArm(joint: Joint, previous: CFrame?, transform: CFrame?)
	-- A animação pode não mexer na junta, e a pose antiga ficaria presa
	if previous and not transform then
		joint.motor.Transform = CFrame.identity
	end
end

local function changeHeldPose(self: AimPose, pose: HeldPoseConfig.Pose?)
	local joints = self._joints
	local rightArm = if pose then pose.RightArm else nil
	local leftArm = if pose then pose.LeftArm else nil
	local right = if rightArm then armTransform(joints.rightShoulder, rightArm, 1) else nil
	local left = if leftArm then armTransform(joints.leftShoulder, leftArm, -1) else nil

	releaseArm(joints.rightShoulder, self._rightTransform, right)
	releaseArm(joints.leftShoulder, self._leftTransform, left)
	self._heldPose = pose
	self._rightTransform = right
	self._leftTransform = left
end

-- A cabeça sempre segue a mira; o braço, só se segura um item, e correndo ele abaixa. Deitado, a
-- cabeça e os braços voltam para a frente
local function applyTilt(self: AimPose)
	local pitch = self._appliedPitch
	local prone = self._appliedProne
	local joints = self._joints
	local pose = self._heldPose
	local armPitch = if pose
		then pitch + (pose.SprintPitch - pitch) * self._appliedLowering
		else pitch
	local heldPitch = armPitch + CrouchConfig.HeadLift * prone
	local emptyPitch = CrouchConfig.EmptyArmLift * prone
	local headPitch = math.min(pitch + CrouchConfig.HeadLift * prone, CrouchConfig.MaxHeadAngle)

	tilt(joints.neck, headPitch)
	tilt(joints.rightShoulder, if self._rightTransform then heldPitch else emptyPitch)
	tilt(joints.leftShoulder, if self._leftTransform then heldPitch else emptyPitch)
end

local function hasOverwrittenJoint(joints: Joints): boolean
	return isOverwritten(joints.neck)
		or isOverwritten(joints.rightShoulder)
		or isOverwritten(joints.leftShoulder)
end

-- Sem item, o braço de quem está deitado rasteja no lugar da animação de andar
local function crawlArm(self: AimPose, joint: Joint, side: number)
	local motor = joint.motor
	local target = CrouchPoseModule.limbTransform(motor.C0, self._crouch:armSwing(side))
	motor.Transform = motor.Transform:Lerp(target, self._appliedProne)
end

local function stepPitch(self: AimPose, pitch: number, deltaTime: number): number
	if pitch ~= self._targetPitch then
		self._targetPitch = pitch
		self._pitch:SetTarget(pitch)
	end
	self._pitch:Step(deltaTime)

	return self._pitch:GetPosition()
end

local function stepLowering(self: AimPose, deltaTime: number): number
	local isSprinting = self._character:GetAttribute(MovementConfig.SprintingAttribute) == true
	local target = if isSprinting then 1 else 0
	if target ~= self._targetLowering then
		self._targetLowering = target
		self._lowering:SetTarget(target)
	end
	self._lowering:Step(deltaTime)

	return self._lowering:GetPosition()
end

function AimPose.update(self: AimPose, pitch: number, deltaTime: number)
	if self._humanoid.Health <= 0 then
		return
	end

	self._crouch:update(deltaTime)

	local position = stepPitch(self, pitch, deltaTime)
	local lowering = stepLowering(self, deltaTime)
	local pose = HeldItemModule.findPose(self._character)
	local hasNewPose = pose ~= self._heldPose
	if hasNewPose then
		changeHeldPose(self, pose)
	end
	local prone = self._crouch:amount()
	local hasChanged = hasNewPose
		or position ~= self._appliedPitch
		or lowering ~= self._appliedLowering
		or prone ~= self._appliedProne
	if hasChanged or hasOverwrittenJoint(self._joints) then
		self._appliedPitch = position
		self._appliedLowering = lowering
		self._appliedProne = prone
		applyTilt(self)
	end

	-- Todo frame, porque a animação sobrescreve o Transform
	if self._rightTransform then
		self._joints.rightShoulder.motor.Transform = self._rightTransform
	elseif HeldItemModule.isHoldingHiddenItem(self._character) then
		-- Com a Tool equipada, o Animate do R6 estica o braço direito (toolnone)
		self._joints.rightShoulder.motor.Transform = CFrame.identity
	end
	if self._leftTransform then
		self._joints.leftShoulder.motor.Transform = self._leftTransform
	end

	-- Por cima da pose do item: o arremesso aparece mesmo já com outro item na mão
	local throwArm = self._throw:update()
	if throwArm then
		self._joints.rightShoulder.motor.Transform =
			armTransform(self._joints.rightShoulder, throwArm, 1)
	end

	if prone <= 0 then
		return
	end
	if not self._rightTransform then
		crawlArm(self, self._joints.rightShoulder, 1)
	end
	if not self._leftTransform then
		crawlArm(self, self._joints.leftShoulder, -1)
	end
end

function AimPose.Destroy(self: AimPose)
	self._pitch:Destroy()
	self._lowering:Destroy()
	self._crouch:Destroy()
	self._throw:Destroy()
end

return AimPose
