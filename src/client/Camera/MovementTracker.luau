--!strict
-- Lê o movimento do personagem uma vez por frame, para um balanço. A arma e a câmera têm cada
-- uma a sua instância.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

export type Motion = {
	bob: Vector2, -- ciclo da passada, de -1 a 1
	strafe: number, -- quanto se pede para o lado: -1 (esquerda) a 1 (direita)
	hasJumped: boolean,
	hasLanded: boolean,
}

type State = {
	_humanoid: Humanoid,
	_rootPart: BasePart,
	_phase: number,
	_hasJumped: boolean,
	_hasLanded: boolean,
	_stateConnection: RBXScriptConnection?,
}

local MovementTracker = {}
MovementTracker.__index = MovementTracker

export type MovementTracker = typeof(setmetatable({} :: State, MovementTracker))

function MovementTracker.new(humanoid: Humanoid, rootPart: BasePart): MovementTracker
	local self = setmetatable({
		_humanoid = humanoid,
		_rootPart = rootPart,
		_phase = 0,
		_hasJumped = false,
		_hasLanded = false,
		_stateConnection = nil :: RBXScriptConnection?,
	}, MovementTracker)

	self._stateConnection = humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Jumping then
			self._hasJumped = true
		elseif newState == Enum.HumanoidStateType.Landed then
			self._hasLanded = true
		end
	end)

	return self
end

local function getWalkIntensity(self: MovementTracker): number
	if self._humanoid.FloorMaterial == Enum.Material.Air then
		return 0
	end

	local velocity = self._rootPart.AssemblyLinearVelocity
	local speed = Vector2.new(velocity.X, velocity.Z).Magnitude
	if speed < ViewModelConfig.Walk.MinSpeed then
		return 0
	end

	return math.min(speed / ViewModelConfig.Walk.ReferenceSpeed, 1)
end

function MovementTracker.update(self: MovementTracker, deltaTime: number): Motion
	local intensity = getWalkIntensity(self)
	local step = deltaTime * ViewModelConfig.Walk.CyclesPerSecond * intensity
	self._phase = (self._phase + step * 2 * math.pi) % (2 * math.pi)

	local motion: Motion = {
		-- A vertical tem o dobro da frequência: um sobe e desce por passo
		bob = Vector2.new(math.sin(self._phase), math.sin(self._phase * 2)) * intensity,
		-- O que o jogador pede, e não a velocidade: vale também encostado em uma parede
		strafe = math.clamp(
			self._humanoid.MoveDirection:Dot(self._rootPart.CFrame.RightVector),
			-1,
			1
		),
		hasJumped = self._hasJumped,
		hasLanded = self._hasLanded,
	}
	self._hasJumped = false
	self._hasLanded = false

	return motion
end

function MovementTracker.Destroy(self: MovementTracker)
	if self._stateConnection then
		self._stateConnection:Disconnect()
		self._stateConnection = nil
	end
end

return MovementTracker
