--!strict
-- Entrada da corrida: Shift, botão Sprint, sentido do movimento e o que a interrompe.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local BarbedWireConfig = require(ReplicatedStorage.Shared.BarbedWireConfig)
local CrouchState = require(script.Parent.Parent.Crouch.CrouchState)
local LeanState = require(script.Parent.Parent.Lean.LeanState)
local MovementConfig = require(ReplicatedStorage.Shared.MovementConfig)
local ReloadState = require(script.Parent.Parent.Weapon.ReloadState)
local SprintButton = require(script.Parent.SprintButton)
local SprintServiceClient = require(script.Parent.SprintServiceClient)
local SprintState = require(script.Parent.SprintState)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)
local WeaponServiceClient = require(script.Parent.Parent.Weapon.WeaponServiceClient)

-- Abaixo disso o jogador está parado
local MIN_MOVE_MAGNITUDE = 0.1
local START_FORWARD_DOT = math.cos(MovementConfig.SprintStartAngle)
local STOP_FORWARD_DOT = math.cos(MovementConfig.SprintStopAngle)
local UP = Vector3.yAxis

-- O que só existe enquanto o personagem está vivo
type Life = {
	humanoid: Humanoid,
	diedConnection: RBXScriptConnection,
}

local player = Players.LocalPlayer
local button = SprintButton.new(player:WaitForChild("PlayerGui"))

local currentLife: Life? = nil
local heldKeys: { [Enum.KeyCode]: boolean } = {}
-- Ligada pelo botão de toque
local isToggled = false
-- Antes disso, uma ação recente ainda segura a corrida
local resumeTime = 0
-- Corrida pedida durante a recarga: ao começar, cancela a recarga em vez de esperar
local isOverridingReload = false

local function setSprinting(isSprinting: boolean)
	if isSprinting == SprintState.isSprinting() then
		return
	end

	SprintState.setSprinting(isSprinting)
	SprintServiceClient.setSprinting(isSprinting)
end

local function setToggled(value: boolean)
	isToggled = value
	button:setOn(value)
end

local function isMoving(humanoid: Humanoid): boolean
	return humanoid.MoveDirection.Magnitude > MIN_MOVE_MAGNITUDE
end

-- A frente vem do eixo lateral da câmera, que continua válido olhando para cima ou para baixo
local function isMovingForward(humanoid: Humanoid): boolean
	local camera = workspace.CurrentCamera
	if not camera or not isMoving(humanoid) then
		return false
	end

	local forward = UP:Cross(camera.CFrame.RightVector).Unit

	local minimumDot = if SprintState.isSprinting() then STOP_FORWARD_DOT else START_FORWARD_DOT

	return humanoid.MoveDirection.Unit:Dot(forward) >= minimumDot
end

-- O último comando vence: pedir corrida levanta o personagem, endireita quem está inclinado e
-- desfaz a mira, inclusive a que aguarda a recarga
local function requestSprint()
	if CrouchState.isCrouching() or CrouchState.isCommanded() then
		resumeTime = 0
		CrouchState.requestStand()
	end
	if ReloadState.isReloading() then
		isOverridingReload = true
		resumeTime = 0
	end
	if AimDownSightsState.isAiming() then
		resumeTime = 0
	end
	if LeanState.isLeaning() then
		resumeTime = 0
	end

	-- Também sem estar inclinado, para uma tecla ainda segurada não vencer a corrida depois
	LeanState.requestCancel()
	AimDownSightsState.requestCancel()
end

local function interrupt()
	isOverridingReload = false
	resumeTime = os.clock() + MovementConfig.ResumeDelay
	setToggled(false)
	setSprinting(false)
end

local function onButtonPressed()
	if ActionLock.isLocked() then
		return
	end

	if isToggled then
		setToggled(false)
		return
	end

	local life = currentLife
	if life and isMoving(life.humanoid) then
		setToggled(true)
		requestSprint()
	end
end

local function cancelReload()
	ReloadState.setReloading(false)
	WeaponServiceClient.cancelReload()
end

-- Atributo escrito pelo server no personagem
local function isInBarbedWire(humanoid: Humanoid): boolean
	local character = humanoid.Parent

	return character ~= nil and character:GetAttribute(BarbedWireConfig.CharacterAttribute) == true
end

local function update()
	local life = currentLife
	if not life then
		return
	end

	-- Dentro do arame a corrida para, e o botão de toque desliga
	if isInBarbedWire(life.humanoid) then
		interrupt()
		return
	end

	-- Mirando não se corre, e a retomada conta a partir do fim da mira
	if AimDownSightsState.isAiming() then
		resumeTime = os.clock() + MovementConfig.ResumeDelay
	end
	if ReloadState.isReloading() and not isOverridingReload then
		resumeTime = os.clock() + MovementConfig.ResumeDelay
	end
	-- Com o comando de agachar não se corre, e a retomada conta a partir do fim dele
	if CrouchState.isCommanded() then
		resumeTime = os.clock() + MovementConfig.ResumeDelay
	end
	-- Inclinado não se corre, e a retomada conta a partir do fim da inclinação
	if LeanState.isLeaning() then
		resumeTime = os.clock() + MovementConfig.ResumeDelay
	end
	if isToggled and not isMoving(life.humanoid) then
		setToggled(false)
	end

	local isRequested = isToggled or next(heldKeys) ~= nil
	-- Sob um teto o personagem continua agachado, e a corrida espera ele sair
	local canSprint = isRequested
		and not CrouchState.isCrouching()
		and os.clock() >= resumeTime
		and isMovingForward(life.humanoid)
	-- Antes de avisar a corrida, que o server recusa durante a recarga
	if canSprint and ReloadState.isReloading() then
		cancelReload()
	end
	setSprinting(canSprint)
end

local function endLife()
	setToggled(false)
	setSprinting(false)
	button:setAlive(false)

	local life = currentLife
	if life then
		currentLife = nil
		life.diedConnection:Disconnect()
	end
end

local function startLife(character: Model)
	endLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	resumeTime = 0
	isOverridingReload = false
	button:setAlive(true)
	currentLife = {
		humanoid = humanoid,
		diedConnection = humanoid.Died:Connect(endLife),
	}
end

UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if isGameProcessed or ActionLock.isLocked() then
		return
	end

	if table.find(MovementConfig.SprintKeys, input.KeyCode) then
		heldKeys[input.KeyCode] = true
		requestSprint()
	end
end)

-- Sem filtrar isGameProcessed: a tecla pode ser solta com o chat aberto
UserInputService.InputEnded:Connect(function(input)
	heldKeys[input.KeyCode] = nil
end)

-- Fora da janela, o soltar da tecla não chega
UserInputService.WindowFocusReleased:Connect(function()
	table.clear(heldKeys)
end)

-- Sem toque o botão some, e a corrida ligada por ele não teria como ser desligada
TouchInput.observe(function(isTouch)
	if not isTouch then
		setToggled(false)
	end
end)

-- Fechar o menu não retoma a corrida: a tecla precisa ser apertada de novo
ActionLock.onLocked(function()
	table.clear(heldKeys)
	interrupt()
end)

button:onPressed(onButtonPressed)
SprintState.onInterrupted(interrupt)
RunService.PreSimulation:Connect(update)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
if player.Character then
	startLife(player.Character)
end
