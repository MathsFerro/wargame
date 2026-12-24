--!strict
-- Balanço suave da câmera por Humanoid.CameraOffset: move o ponto de vista sem girar a mira.
-- baseOffset é o enquadramento sobre o qual o balanço acontece (o ombro, na 3ª pessoa).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MovementTracker = require(script.Parent.MovementTracker)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local settings = ViewModelConfig.Camera

type State = {
	_humanoid: Humanoid,
	_spring: SpringModule.Spring<Vector3>,
}

local CameraSway = {}
CameraSway.__index = CameraSway

export type CameraSway = typeof(setmetatable({} :: State, CameraSway))

function CameraSway.new(humanoid: Humanoid): CameraSway
	local spring = SpringModule.new(Vector3.zero, {
		Frequency = settings.Spring.Frequency,
		DampingRatio = settings.Spring.DampingRatio,
		Manual = true,
	})

	return setmetatable({ _humanoid = humanoid, _spring = spring }, CameraSway)
end

function CameraSway.update(
	self: CameraSway,
	deltaTime: number,
	motion: MovementTracker.Motion,
	baseOffset: Vector3
)
	local bob = motion.bob * settings.BobAmplitude
	self._spring:SetTarget(Vector3.new(bob.X, bob.Y, 0))

	if motion.hasJumped then
		self._spring:Impulse(Vector3.new(0, settings.JumpImpulse, 0))
	end
	if motion.hasLanded then
		self._spring:Impulse(Vector3.new(0, settings.LandImpulse, 0))
	end

	self._spring:Step(deltaTime)

	local offset = self._spring:GetPosition()
	if offset.Magnitude > settings.MaxOffset then
		offset = offset.Unit * settings.MaxOffset
	end
	self._humanoid.CameraOffset = baseOffset + offset
end

function CameraSway.Destroy(self: CameraSway)
	self._spring:Destroy()
	self._humanoid.CameraOffset = Vector3.zero
end

return CameraSway
