--!strict
-- Arma provisória em 1ª pessoa, com recuo e balanço. Só o próprio jogador a vê.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MovementTracker = require(script.Parent.Parent.Camera.MovementTracker)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

type Springs = {
	kick: SpringModule.Spring<Vector3>,
	rotation: SpringModule.Spring<Vector3>,
	motion: SpringModule.Spring<Vector3>,
	turn: SpringModule.Spring<Vector2>,
}

type State = {
	_model: Model,
	_random: Random,
	_springs: Springs?,
	_lastCameraCFrame: CFrame?,
}

local ViewModel = {}
ViewModel.__index = ViewModel

export type ViewModel = typeof(setmetatable({} :: State, ViewModel))

local function buildGun(): Model
	local model = Instance.new("Model")
	model.Name = "ViewModel"

	for _, spec in ViewModelConfig.Gun.Parts do
		local part = Instance.new("Part")
		part.Name = spec.Name
		part.Size = spec.Size
		part.CFrame = spec.Offset
		part.Color = spec.Color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Parent = model
	end
	model.WorldPivot = CFrame.identity

	return model
end

type SpringSettings = { Frequency: number, DampingRatio: number }

local function createSpring<T>(initialValue: T, parameters: SpringSettings)
	return SpringModule.new(initialValue, {
		Frequency = parameters.Frequency,
		DampingRatio = parameters.DampingRatio,
		Manual = true,
	})
end

local function clampLength(vector: Vector3, maxLength: number): Vector3
	if vector.Magnitude <= maxLength then
		return vector
	end

	return vector.Unit * maxLength
end

function ViewModel.new(): ViewModel
	return setmetatable({
		_model = buildGun(),
		_random = Random.new(),
		_springs = nil :: Springs?,
		_lastCameraCFrame = nil :: CFrame?,
	}, ViewModel)
end

function ViewModel.unequip(self: ViewModel)
	self._model.Parent = nil
	self._lastCameraCFrame = nil

	local springs = self._springs
	if not springs then
		return
	end

	springs.kick:Destroy()
	springs.rotation:Destroy()
	springs.motion:Destroy()
	springs.turn:Destroy()
	self._springs = nil
end

-- Molas novas a cada vida, para o movimento não se acumular depois do respawn
function ViewModel.equip(self: ViewModel)
	self:unequip()
	self._springs = {
		kick = createSpring(Vector3.zero, ViewModelConfig.Recoil.Spring),
		rotation = createSpring(Vector3.zero, ViewModelConfig.Recoil.Spring),
		motion = createSpring(Vector3.zero, ViewModelConfig.Motion.Spring),
		turn = createSpring(Vector2.zero, ViewModelConfig.Turn.Spring),
	}
end

function ViewModel.recoil(self: ViewModel)
	local springs = self._springs
	if not springs then
		return
	end

	local recoil = ViewModelConfig.Recoil
	springs.kick:Impulse(recoil.KickImpulse)
	springs.rotation:Impulse(
		Vector3.new(
			recoil.PitchImpulse,
			self._random:NextNumber(-recoil.YawImpulse, recoil.YawImpulse),
			self._random:NextNumber(-recoil.RollImpulse, recoil.RollImpulse)
		)
	)
end

local function updateMotion(springs: Springs, motion: MovementTracker.Motion)
	local settings = ViewModelConfig.Motion
	local bob = motion.bob * settings.BobAmplitude
	springs.motion:SetTarget(Vector3.new(bob.X, bob.Y, 0))

	if motion.hasJumped then
		springs.motion:Impulse(Vector3.new(0, settings.JumpImpulse, 0))
	end
	if motion.hasLanded then
		springs.motion:Impulse(Vector3.new(0, settings.LandImpulse, 0))
	end
end

-- A arma fica para trás do giro da câmera, na proporção da velocidade do giro
local function updateTurn(
	self: ViewModel,
	springs: Springs,
	cameraCFrame: CFrame,
	deltaTime: number
)
	local lastCFrame = self._lastCameraCFrame
	self._lastCameraCFrame = cameraCFrame
	if not lastCFrame or deltaTime <= 0 then
		return
	end

	local settings = ViewModelConfig.Turn
	local pitch, yaw = lastCFrame:ToObjectSpace(cameraCFrame):ToEulerAnglesYXZ()
	local factor = -settings.AnglePerSpeed / deltaTime
	springs.turn:SetTarget(
		Vector2.new(
			math.clamp(pitch * factor, -settings.MaxAngle, settings.MaxAngle),
			math.clamp(yaw * factor, -settings.MaxAngle, settings.MaxAngle)
		)
	)
end

local function getGunCFrame(springs: Springs, cameraCFrame: CFrame): CFrame
	local recoil = ViewModelConfig.Recoil
	local offset = clampLength(springs.kick:GetPosition(), recoil.MaxKick)
		+ clampLength(springs.motion:GetPosition(), ViewModelConfig.Motion.MaxOffset)
	local rotation = clampLength(springs.rotation:GetPosition(), recoil.MaxRotation)
	local turn = springs.turn:GetPosition()

	return cameraCFrame
		* (ViewModelConfig.Gun.RestOffset + offset)
		* CFrame.Angles(rotation.X + turn.X, rotation.Y + turn.Y, rotation.Z)
end

function ViewModel.update(self: ViewModel, deltaTime: number, motion: MovementTracker.Motion)
	local springs = self._springs
	local camera = workspace.CurrentCamera
	if not springs or not camera then
		return
	end

	updateMotion(springs, motion)
	updateTurn(self, springs, camera.CFrame, deltaTime)

	springs.kick:Step(deltaTime)
	springs.rotation:Step(deltaTime)
	springs.motion:Step(deltaTime)
	springs.turn:Step(deltaTime)

	self._model:PivotTo(getGunCFrame(springs, camera.CFrame))
	if self._model.Parent ~= camera then
		self._model.Parent = camera
	end
end

return ViewModel
