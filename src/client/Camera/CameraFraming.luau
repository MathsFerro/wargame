--!strict
-- Ponto de vista do personagem vivo: o ombro na 3ª pessoa mais o balanço, nos dois modos.

local CameraSway = require(script.Parent.CameraSway)
local MovementTracker = require(script.Parent.MovementTracker)
local ShoulderOffset = require(script.Parent.ShoulderOffset)

type State = {
	_tracker: MovementTracker.MovementTracker,
	_sway: CameraSway.CameraSway,
	_shoulder: ShoulderOffset.ShoulderOffset,
}

local CameraFraming = {}
CameraFraming.__index = CameraFraming

export type CameraFraming = typeof(setmetatable({} :: State, CameraFraming))

function CameraFraming.new(humanoid: Humanoid, character: Model, rootPart: BasePart): CameraFraming
	return setmetatable({
		_tracker = MovementTracker.new(humanoid, rootPart),
		_sway = CameraSway.new(humanoid),
		_shoulder = ShoulderOffset.new(character, rootPart),
	}, CameraFraming)
end

function CameraFraming.update(self: CameraFraming, deltaTime: number)
	local motion = self._tracker:update(deltaTime)
	self._sway:update(deltaTime, motion, self._shoulder:update(deltaTime))
end

function CameraFraming.Destroy(self: CameraFraming)
	self._tracker:Destroy()
	self._sway:Destroy()
	self._shoulder:Destroy()
end

return CameraFraming
