--!strict
-- Entrada da corrida: Shift, analógico, sentido do movimento e o que a interrompe.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local BinocularsState = require(script.Parent.Parent.Binoculars.BinocularsState)
local CrouchState = require(script.Parent.Parent.Crouch.CrouchState)
local LeanState = require(script.Parent.Parent.Lean.LeanState)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local MovementConfig = require(ReplicatedStorage.Shared.MovementConfig)
local ReloadState = require(script.Parent.Parent.Weapon.ReloadState)
local SiteHammer = require(script.Parent.Parent.ConstructionSite.SiteHammer)
local SprintBlockModule = require(ReplicatedStorage.Shared.Modules.SprintBlockModule)
local SprintServiceClient = require(script.Parent.SprintServiceClient)
local SprintState = require(script.Parent.SprintState)
local SprintStick = require(script.Parent.SprintStick)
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

local currentLife: Life? = nil
local heldKeys: { [Enum.KeyCode]: boolean } = {}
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

-- Só o Shift pede assim: o analógico não desfaz nada, só espera.
-- O último comando vence: pedir corrida levanta o personagem, endireita quem está inclinado e
-- desfaz a mira, inclusive a que aguarda a recarga
local function requestSprint()
	-- Com uma arma pesada na mão, o pedido não faz nada disso
	local character = player.Character
	if character and SprintBlockModule.isBlockedByWeapon(character) then
		return
	end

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
	setSprinting(false)
end

local function cancelReload()
	ReloadState.setReloading(false)
	WeaponServiceClient.cancelReload()
end

local function isSprintBlocked(humanoid: Humanoid): boolean
	local character = humanoid.Parent

	return character ~= nil and SprintBlockModule.isBlocked(character)
end

-- O que impede a corrida por agora: a retomada conta a partir do fim disto
local function isResumeHeld(isStickPushed: boolean): boolean
	-- Mirando não se corre
	if AimDownSightsState.isAiming() then
		return true
	end
	if ReloadState.isReloading() and not isOverridingReload then
		return true
	end
	-- Nem com o comando de agachar, nem inclinado
	if CrouchState.isCommanded() or LeanState.isLeaning() then
		return true
	end

	-- O zoom do Binóculo conta como mirar, e o botão de uma ação segurado também espera. O Shift
	-- não passa por aqui: ele tira o zoom
	return isStickPushed and (BinocularsState.isZoomed() or SprintState.isActionHeld())
end

local function update()
	-- Fechar o menu não retoma a corrida: o analógico precisa recuar
	if ActionLock.isLocked() then
		SprintStick.requireRelease()
	end
	local isStickPushed = SprintStick.isPushed()

	local life = currentLife
	if not life then
		return
	end

	-- Dentro do arame ou da água, com uma arma pesada na mão ou batendo em uma obra, a corrida para. A
	-- batida é conferida também aqui, sem esperar o server
	if isSprintBlocked(life.humanoid) or SiteHammer.isHammering() then
		interrupt()
		return
	end

	if isResumeHeld(isStickPushed) then
		resumeTime = os.clock() + MovementConfig.ResumeDelay
	end

	local isRequested = isStickPushed or next(heldKeys) ~= nil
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
	setSprinting(false)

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

-- Fechar o menu não retoma a corrida: a tecla precisa ser apertada de novo
ActionLock.onLocked(function()
	table.clear(heldKeys)
	interrupt()
end)

SprintState.onInterrupted(interrupt)
RunService.PreSimulation:Connect(update)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
LocalDeath.observe(endLife)
if player.Character then
	startLife(player.Character)
end
