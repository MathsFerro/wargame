--!strict
-- Pose de um personagem R6 mirando: cabeça e braços inclinam, e os braços seguram a pistola.
-- A inclinação vai no C0, que as animações não sobrescrevem. Os braços com a pistola vão no
-- Transform, que precisa ser escrito em PreSimulation para prevalecer sobre a animação.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraConfig = require(ReplicatedStorage.Shared.CameraConfig)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local settings = CameraConfig.AimPitch

local JOINT_WAIT_TIMEOUT = 10
-- Braços esticados para a frente, em relação ao tronco
local RIGHT_ARM_AIM = CFrame.Angles(math.rad(90), 0, 0)
local LEFT_ARM_AIM = CFrame.Angles(0, -settings.SupportArmYaw, 0) * RIGHT_ARM_AIM

type Joint = { motor: Motor6D, originalC0: CFrame }
type Joints = { neck: Joint, rightShoulder: Joint, leftShoulder: Joint }

type State = {
	_character: Model,
	_humanoid: Humanoid,
	_joints: Joints,
	_pitch: SpringModule.Spring<number>,
	-- Para só mexer na mola e nas juntas quando algo muda: há um AimPose por jogador
	_targetPitch: number,
	_appliedPitch: number,
	_isHoldingPistol: boolean,
}

local AimPose = {}
AimPose.__index = AimPose

export type AimPose = typeof(setmetatable({} :: State, AimPose))

local function waitForJoint(torso: Instance, name: string): Joint?
	local motor = torso:WaitForChild(name, JOINT_WAIT_TIMEOUT)
	if not motor or not motor:IsA("Motor6D") then
		return nil
	end

	return { motor = motor, originalC0 = motor.C0 }
end

local function waitForJoints(character: Model): Joints?
	local torso = character:WaitForChild("Torso", JOINT_WAIT_TIMEOUT)
	if not torso then
		return nil
	end

	local neck = waitForJoint(torso, "Neck")
	local rightShoulder = waitForJoint(torso, "Right Shoulder")
	local leftShoulder = waitForJoint(torso, "Left Shoulder")
	if not neck or not rightShoulder or not leftShoulder then
		return nil
	end

	return { neck = neck, rightShoulder = rightShoulder, leftShoulder = leftShoulder }
end

-- Espera as juntas replicarem. Retorna nil se o personagem não for R6
function AimPose.new(character: Model): AimPose?
	local humanoid = character:WaitForChild("Humanoid", JOINT_WAIT_TIMEOUT)
	local joints = waitForJoints(character)
	if not humanoid or not humanoid:IsA("Humanoid") or not joints then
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
		_isHoldingPistol = false,
	}, AimPose)
end

local function tilt(joint: Joint, rotation: CFrame)
	local original = joint.originalC0
	joint.motor.C0 = CFrame.new(original.Position) * rotation * original.Rotation
end

local function pointArm(joint: Joint, aim: CFrame)
	joint.motor.Transform = joint.originalC0.Rotation:Inverse() * aim * joint.motor.C1.Rotation
end

-- Com a pá na mão, os braços voltam para a animação
local function updateArms(self: AimPose)
	local joints = self._joints
	local wasHoldingPistol = self._isHoldingPistol
	self._isHoldingPistol = self._character:FindFirstChild(ShovelConfig.ToolName) == nil

	if self._isHoldingPistol then
		pointArm(joints.rightShoulder, RIGHT_ARM_AIM)
		pointArm(joints.leftShoulder, LEFT_ARM_AIM)
	elseif wasHoldingPistol then
		-- A animação pode não mexer nas duas juntas, e a pose antiga ficaria presa
		joints.rightShoulder.motor.Transform = CFrame.identity
		joints.leftShoulder.motor.Transform = CFrame.identity
	end
end

local function updateTilt(self: AimPose, pitch: number, deltaTime: number)
	if pitch ~= self._targetPitch then
		self._targetPitch = pitch
		self._pitch:SetTarget(pitch)
	end
	self._pitch:Step(deltaTime)

	local position = self._pitch:GetPosition()
	if position == self._appliedPitch then
		return
	end

	self._appliedPitch = position
	local rotation = CFrame.Angles(position, 0, 0)
	tilt(self._joints.neck, rotation)
	tilt(self._joints.rightShoulder, rotation)
	tilt(self._joints.leftShoulder, rotation)
end

function AimPose.update(self: AimPose, pitch: number, deltaTime: number)
	if self._humanoid.Health <= 0 then
		return
	end

	updateTilt(self, pitch, deltaTime)
	-- Todo frame, porque a animação sobrescreve o Transform
	updateArms(self)
end

function AimPose.Destroy(self: AimPose)
	self._pitch:Destroy()
end

return AimPose
