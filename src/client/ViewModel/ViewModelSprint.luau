--!strict
-- Leva o item em 1ª pessoa até a pose abaixada da corrida, e de volta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

type State = {
	_pose: ViewModelConfig.Pose,
	_progress: SpringModule.Spring<number>, -- 0 erguido, 1 abaixado
	_target: number,
}

local ViewModelSprint = {}
ViewModelSprint.__index = ViewModelSprint

export type ViewModelSprint = typeof(setmetatable({} :: State, ViewModelSprint))

function ViewModelSprint.new(pose: ViewModelConfig.Pose): ViewModelSprint
	local progress = SpringModule.new(0, {
		Frequency = pose.Spring.Frequency,
		DampingRatio = pose.Spring.DampingRatio,
		Manual = true,
	})

	return setmetatable({
		_pose = pose,
		_progress = progress,
		_target = 0,
	}, ViewModelSprint)
end

function ViewModelSprint.update(self: ViewModelSprint, deltaTime: number, isSprinting: boolean)
	local target = if isSprinting then 1 else 0
	if target ~= self._target then
		self._target = target
		self._progress:SetTarget(target)
	end
	self._progress:Step(deltaTime)
end

-- Deslocamento (nos eixos da câmera) e giro que a corrida soma ao item neste frame
function ViewModelSprint.getPose(self: ViewModelSprint): (Vector3, Vector3)
	local progress = self._progress:GetPosition()

	return self._pose.Offset * progress, self._pose.Rotation * progress
end

function ViewModelSprint.Destroy(self: ViewModelSprint)
	self._progress:Destroy()
end

return ViewModelSprint
