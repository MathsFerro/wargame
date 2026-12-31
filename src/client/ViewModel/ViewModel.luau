--!strict
-- Um item em 1ª pessoa, com os braços, o recuo e o balanço. Só o próprio jogador o vê.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local MovementTracker = require(script.Parent.Parent.Camera.MovementTracker)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local ViewModelAim = require(script.Parent.ViewModelAim)
local ViewModelAnimator = require(script.Parent.ViewModelAnimator)
local ViewModelBolt = require(script.Parent.ViewModelBolt)
local ViewModelBuilder = require(script.Parent.ViewModelBuilder)
local ViewModelClip = require(script.Parent.ViewModelClip)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelHinge = require(script.Parent.ViewModelHinge)
local ViewModelPump = require(script.Parent.ViewModelPump)
local ViewModelSpin = require(script.Parent.ViewModelSpin)
local ViewModelSprint = require(script.Parent.ViewModelSprint)

-- O que o item precisa saber do jogador a cada frame
export type Frame = {
	motion: MovementTracker.Motion,
	isVisible: boolean,
	isAiming: boolean,
	isSprinting: boolean,
	isCrouching: boolean,
	barrelSpin: number, -- de 0 (canos parados) a 1
}

type Springs = {
	kick: SpringModule.Spring<Vector3>,
	rotation: SpringModule.Spring<Vector3>,
	motion: SpringModule.Spring<Vector3>,
	turn: SpringModule.Spring<Vector2>,
}

type State = {
	_item: ViewModelConfig.Item,
	_model: Model,
	_colorConnections: { RBXScriptConnection },
	_animator: ViewModelAnimator.ViewModelAnimator,
	_aim: ViewModelAim.ViewModelAim?,
	_sprint: ViewModelSprint.ViewModelSprint,
	_crouch: SpringModule.Spring<number>, -- 0 em pé, 1 deitado
	_pump: ViewModelPump.ViewModelPump?,
	_bolt: ViewModelBolt.ViewModelBolt?,
	_hinge: ViewModelHinge.ViewModelHinge?,
	_clip: ViewModelClip.ViewModelClip?,
	_spin: ViewModelSpin.ViewModelSpin?,
	_random: Random,
	_springs: Springs,
	_lastCameraCFrame: CFrame?,
	_isScoped: boolean,
	_scopeOpacity: number,
}

local ViewModel = {}
ViewModel.__index = ViewModel

export type ViewModel = typeof(setmetatable({} :: State, ViewModel))

local function createSpring<T>(initialValue: T, parameters: ViewModelConfig.SpringSettings)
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

-- A cor de pele pode chegar depois do personagem
local function watchArmColors(arms: { ViewModelBuilder.Arm }): { RBXScriptConnection }
	local connections = {}
	for _, arm in arms do
		local connection = arm.source:GetPropertyChangedSignal("Color"):Connect(function()
			arm.part.Color = arm.source.Color
		end)
		table.insert(connections, connection)
	end

	return connections
end

function ViewModel.new(item: ViewModelConfig.Item, character: Model): ViewModel
	local model, arms = ViewModelBuilder.build(item, character)
	local springs: Springs = {
		kick = createSpring(Vector3.zero, ViewModelConfig.Recoil.Spring),
		rotation = createSpring(Vector3.zero, ViewModelConfig.Recoil.Spring),
		motion = createSpring(Vector3.zero, ViewModelConfig.Motion.Spring),
		turn = createSpring(Vector2.zero, ViewModelConfig.Turn.Spring),
	}

	return setmetatable({
		_item = item,
		_model = model,
		_colorConnections = watchArmColors(arms),
		_animator = ViewModelAnimator.new(item.Animations),
		_aim = ViewModelAim.new(item),
		_sprint = ViewModelSprint.new(item.Sprint),
		_crouch = createSpring(0, CrouchConfig.Spring),
		_pump = ViewModelPump.new(item, model),
		_bolt = ViewModelBolt.new(item, model),
		_hinge = ViewModelHinge.new(item, model),
		_clip = ViewModelClip.new(item, model),
		_spin = ViewModelSpin.new(item, model),
		_random = Random.new(),
		_springs = springs,
		_lastCameraCFrame = nil :: CFrame?,
		_isScoped = false,
		_scopeOpacity = 0,
	}, ViewModel)
end

-- Esconde só o item; os braços continuam na tela
function ViewModel.setItemVisible(self: ViewModel, isVisible: boolean)
	for _, spec in self._item.Parts do
		local part = self._model:FindFirstChild(spec.Name)
		if part and part:IsA("BasePart") then
			part.Transparency = if isVisible then 0 else 1
		end
	end
end

function ViewModel.recoil(self: ViewModel)
	if self._pump then
		self._pump:cycle()
	end
	if self._bolt then
		self._bolt:cycle()
	end
	if self._hinge then
		self._hinge:cycle()
	end

	local recoil = ViewModelConfig.Recoil
	local impulseScale = self._item.RecoilImpulseScale or 1
	local yawImpulse = recoil.YawImpulse * (self._item.RecoilYawScale or 1)
	self._springs.kick:Impulse(recoil.KickImpulse * impulseScale)
	self._springs.rotation:Impulse(
		Vector3.new(
			recoil.PitchImpulse,
			self._random:NextNumber(-yawImpulse, yawImpulse),
			self._random:NextNumber(-recoil.RollImpulse, recoil.RollImpulse)
		) * impulseScale
	)
end

-- 1 para um item que não muda a sensibilidade
function ViewModel.getAimSensitivityScale(self: ViewModel): number
	local aim = self._aim
	return if aim then aim:getSensitivityScale() else 1
end

function ViewModel.hasHipAim(self: ViewModel): boolean
	local aim = self._item.Aim
	return aim ~= nil and aim.IsHipAim == true
end

function ViewModel.canZoom(self: ViewModel): boolean
	local aim = self._aim
	return aim ~= nil and aim:canZoom()
end

function ViewModel.zoom(self: ViewModel, factor: number)
	if self._aim then
		self._aim:zoom(factor)
	end
end

-- De 0 (sem luneta) a 1 (opaca)
function ViewModel.getScopeOpacity(self: ViewModel): number
	return self._scopeOpacity
end

-- nil se o item não for uma arma ou não estiver na tela. Na luneta a arma não é desenhada, mas
-- o clarão e o rastro continuam saindo da boca dela
function ViewModel.getMuzzlePosition(self: ViewModel): Vector3?
	local muzzlePoint = self._item.MuzzlePoint
	if not muzzlePoint or not (self._model.Parent or self._isScoped) then
		return nil
	end

	return self._model:GetPivot():PointToWorldSpace(muzzlePoint)
end

function ViewModel.swing(self: ViewModel)
	self._animator:swing()
end

function ViewModel.reload(self: ViewModel, duration: number)
	self._animator:reload(duration)
	if self._hinge then
		self._hinge:open(duration)
	end
	if self._clip then
		self._clip:start(duration)
	end
end

function ViewModel.cancelReload(self: ViewModel)
	self._animator:cancelReload()
	if self._hinge then
		self._hinge:close()
	end
	if self._clip then
		self._clip:cancel()
	end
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

-- O item fica para trás do giro da câmera, na proporção da velocidade do giro
local function updateTurn(self: ViewModel, cameraCFrame: CFrame, deltaTime: number)
	local lastCFrame = self._lastCameraCFrame
	self._lastCameraCFrame = cameraCFrame
	if not lastCFrame or deltaTime <= 0 then
		return
	end

	local settings = ViewModelConfig.Turn
	local pitch, yaw = lastCFrame:ToObjectSpace(cameraCFrame):ToEulerAnglesYXZ()
	local factor = -settings.AnglePerSpeed / deltaTime
	self._springs.turn:SetTarget(
		Vector2.new(
			math.clamp(pitch * factor, -settings.MaxAngle, settings.MaxAngle),
			math.clamp(yaw * factor, -settings.MaxAngle, settings.MaxAngle)
		)
	)
end

local function getItemCFrame(self: ViewModel, cameraCFrame: CFrame, isCrouching: boolean): CFrame
	local springs = self._springs
	local recoil = ViewModelConfig.Recoil
	local baseCFrame = CFrame.new(self._item.RestOffset)
	local recoilScale, swayScale, tilt = 1, 1, 0
	local centerProgress = 0
	local aim = self._aim
	if aim then
		baseCFrame = aim:getBaseCFrame()
		recoilScale, swayScale = aim:getScales()
		tilt = aim:getTilt()
		centerProgress = aim:getCenterProgress()
	end
	if isCrouching then
		recoilScale *= CrouchConfig.RecoilScale
	end

	local offset = clampLength(springs.kick:GetPosition(), recoil.MaxKick) * recoilScale
		+ clampLength(springs.motion:GetPosition(), ViewModelConfig.Motion.MaxOffset)
			* swayScale
	local rotation = clampLength(springs.rotation:GetPosition(), recoil.MaxRotation) * recoilScale
	local turn = springs.turn:GetPosition() * swayScale

	local sprintOffset, sprintRotation = self._sprint:getPose()

	local crouch = self._crouch:GetPosition() * (1 - centerProgress)

	return cameraCFrame
		* CFrame.Angles(0, 0, tilt)
		* CFrame.new(offset + sprintOffset + CrouchConfig.ViewModelOffset * crouch)
		* baseCFrame
		* CFrame.Angles(sprintRotation.X, sprintRotation.Y, sprintRotation.Z)
		* CFrame.Angles(CrouchConfig.ViewModelPitch * crouch, 0, 0)
		* CFrame.Angles(rotation.X + turn.X, rotation.Y + turn.Y, rotation.Z)
		* self._animator:getCFrame()
end

-- Invisível, o item continua animando, para não voltar em uma pose antiga
function ViewModel.update(self: ViewModel, deltaTime: number, frame: Frame)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local springs = self._springs
	updateMotion(springs, frame.motion)
	updateTurn(self, camera.CFrame, deltaTime)

	springs.kick:Step(deltaTime)
	springs.rotation:Step(deltaTime)
	springs.motion:Step(deltaTime)
	springs.turn:Step(deltaTime)
	self._animator:step(deltaTime)
	if self._aim then
		self._aim:update(deltaTime, frame.isAiming, frame.isVisible, frame.motion.strafe)
	end
	self._sprint:update(deltaTime, frame.isSprinting)
	self._crouch:SetTarget(if frame.isCrouching then 1 else 0)
	self._crouch:Step(deltaTime)

	local aim = self._aim
	self._isScoped = frame.isVisible and aim ~= nil and aim:isScoped()
	self._scopeOpacity = if frame.isVisible and aim then aim:getScopeOpacity() else 0
	if not frame.isVisible then
		self._model.Parent = nil
		return
	end

	-- Posicionado antes de voltar à tela, para não aparecer um frame na posição antiga
	self._model:PivotTo(getItemCFrame(self, camera.CFrame, frame.isCrouching))
	if self._pump then
		self._pump:update(deltaTime)
	end
	if self._bolt then
		self._bolt:update(deltaTime)
	end
	if self._hinge then
		self._hinge:update(deltaTime)
	end
	if self._clip then
		self._clip:update(deltaTime)
	end
	if self._spin then
		self._spin:update(deltaTime, frame.barrelSpin)
	end
	local parent = if self._isScoped then nil else camera
	if self._model.Parent ~= parent then
		self._model.Parent = parent
	end
end

function ViewModel.Destroy(self: ViewModel)
	for _, connection in self._colorConnections do
		connection:Disconnect()
	end
	self._model:Destroy()
	self._animator:Destroy()
	if self._aim then
		self._aim:Destroy()
	end
	self._sprint:Destroy()
	self._crouch:Destroy()
	if self._hinge then
		self._hinge:Destroy()
	end
	if self._clip then
		self._clip:Destroy()
	end

	local springs = self._springs
	springs.kick:Destroy()
	springs.rotation:Destroy()
	springs.motion:Destroy()
	springs.turn:Destroy()
end

return ViewModel
