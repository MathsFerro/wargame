--!strict
-- Para onde o corpo de um bot fica virado. Com um ponto para olhar, ele gira o corpo no lugar do giro
-- automático do Humanoid e publica a inclinação da mira, que os clients usam na pose. Usado apenas pelo
-- BotNavigator.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local CameraConfig = require(ReplicatedStorage.Shared.CameraConfig)

local PITCH = CameraConfig.AimPitch
local FACING = BotCombatConfig.Facing

type State = {
	_character: Model,
	_humanoid: Humanoid,
	_root: BasePart,
	_turner: AlignOrientation,
	_pitch: number, -- a última publicada
	_nextPitchAt: number,
}

local BotFacing = {}
BotFacing.__index = BotFacing

export type BotFacing = typeof(setmetatable({} :: State, BotFacing))

function BotFacing.new(character: Model, humanoid: Humanoid, root: BasePart): BotFacing
	return setmetatable({
		_character = character,
		_humanoid = humanoid,
		_root = root,
		-- Criado junto com o corpo, no BotBodyFactory
		_turner = root:FindFirstChildOfClass("AlignOrientation") :: AlignOrientation,
		_pitch = 0,
		_nextPitchAt = 0,
	}, BotFacing)
end

local function publishPitch(self: BotFacing, pitch: number)
	local now = os.clock()
	local isSmallChange = math.abs(pitch - self._pitch) <= PITCH.SendThreshold
	if now < self._nextPitchAt or isSmallChange then
		return
	end

	self._pitch = pitch
	self._nextPitchAt = now + FACING.PitchInterval
	self._character:SetAttribute(PITCH.AttributeName, pitch)
end

local function setTurning(self: BotFacing, isTurning: boolean)
	self._humanoid.AutoRotate = not isTurning
	self._turner.Enabled = isTurning
end

-- nil devolve o giro ao Humanoid. isCalm vira devagar, como quem só olha em volta
function BotFacing.update(self: BotFacing, focus: Vector3?, isCalm: boolean?)
	if not focus then
		setTurning(self, false)
		publishPitch(self, 0)
		return
	end

	local offset = focus - self._root.Position
	local flatOffset = Vector3.new(offset.X, 0, offset.Z)
	if flatOffset.Magnitude == 0 then
		return
	end

	self._turner.Responsiveness = if isCalm
		then FACING.CalmResponsiveness
		else FACING.Responsiveness
	self._turner.CFrame = CFrame.lookAlong(Vector3.zero, flatOffset)
	setTurning(self, true)
	publishPitch(
		self,
		math.clamp(math.atan2(offset.Y, flatOffset.Magnitude), -PITCH.MaxAngle, PITCH.MaxAngle)
	)
end

return BotFacing
