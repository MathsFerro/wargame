--!strict
-- Ponto de vista do personagem vivo: o ombro na 3ª pessoa mais o balanço, nos dois modos, a
-- descida até a cabeça de quem está deitado e o lado para onde se inclina.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraSway = require(script.Parent.CameraSway)
local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local LeanPoseModule = require(ReplicatedStorage.Shared.Modules.LeanPoseModule)
local LeanState = require(script.Parent.Parent.Lean.LeanState)
local MovementTracker = require(script.Parent.MovementTracker)
local ShoulderOffset = require(script.Parent.ShoulderOffset)

type State = {
	_humanoid: Humanoid,
	_tracker: MovementTracker.MovementTracker,
	_sway: CameraSway.CameraSway,
	_shoulder: ShoulderOffset.ShoulderOffset,
}

local CameraFraming = {}
CameraFraming.__index = CameraFraming

export type CameraFraming = typeof(setmetatable({} :: State, CameraFraming))

function CameraFraming.new(humanoid: Humanoid, character: Model, rootPart: BasePart): CameraFraming
	return setmetatable({
		_humanoid = humanoid,
		_tracker = MovementTracker.new(humanoid, rootPart),
		_sway = CameraSway.new(humanoid),
		_shoulder = ShoulderOffset.new(character, rootPart),
	}, CameraFraming)
end

-- Acompanha o HipHeight, que já desce e sobe suavemente
local function proneOffset(humanoid: Humanoid): Vector3
	local drop = CrouchConfig.StandingHipHeight - humanoid.HipHeight

	return CrouchConfig.CameraOffset * math.clamp(drop / CrouchConfig.Drop, 0, 1)
end

function CameraFraming.update(self: CameraFraming, deltaTime: number)
	local motion = self._tracker:update(deltaTime)
	-- A inclinação já vem limitada pela parede, e a câmera não passa da cabeça
	local baseOffset = self._shoulder:update(deltaTime)
		+ proneOffset(self._humanoid)
		+ LeanPoseModule.headOffset(LeanState.getOffset())
	self._sway:update(deltaTime, motion, baseOffset)
end

function CameraFraming.Destroy(self: CameraFraming)
	self._tracker:Destroy()
	self._sway:Destroy()
	self._shoulder:Destroy()
end

return CameraFraming
