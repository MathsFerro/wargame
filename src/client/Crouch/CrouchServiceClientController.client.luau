--!strict
-- Entrada do agachar: Ctrl, botão Crouch, pulo e a transição da altura do próprio personagem.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local CrouchServiceClient = require(script.Parent.CrouchServiceClient)
local CrouchSpaceModule = require(ReplicatedStorage.Shared.Modules.CrouchSpaceModule)
local CrouchState = require(script.Parent.CrouchState)
local SettingsMenuState = require(script.Parent.Parent.Settings.SettingsMenuState)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local ToggleButton = require(script.Parent.Parent.Input.ToggleButton)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)

if not CrouchConfig.IsEnabled then
	return
end

-- O que só existe enquanto o personagem está vivo
type Life = {
	character: Model,
	humanoid: Humanoid,
	hipHeight: SpringModule.Spring<number>,
	diedConnection: RBXScriptConnection,
	canStand: boolean, -- da última checagem do teto
	nextHeadroomCheck: number,
	isJumpEnabled: boolean,
	isUnderCeiling: boolean,
	-- Agachado só na tela: o server recusou e não há espaço para levantar
	isUnconfirmed: boolean,
}

local player = Players.LocalPlayer
-- À esquerda do botão Aim
local button = ToggleButton.new(player:WaitForChild("PlayerGui"), {
	text = "Crouch",
	screenName = "CrouchControls",
	position = UDim2.new(1, -274, 1, -76),
})

local currentLife: Life? = nil
local heldKeys: { [Enum.KeyCode]: boolean } = {}
-- Ligado pelo botão de toque
local isToggled = false
-- A corrida venceu o Ctrl que continua segurado; só um novo aperto volta a valer
local isKeySuppressed = false
-- Numera os pedidos, para a resposta de um antigo não desfazer o atual
local requestId = 0
local retryTime = 0
local jumpGuardEnd = 0
local ceilingExitTime = 0

local function isCommanded(): boolean
	return isToggled or (next(heldKeys) ~= nil and not isKeySuppressed)
end

local function publishCommand()
	CrouchState.setCommanded(isCommanded())
end

local function setToggled(value: boolean)
	isToggled = value
	button:setOn(value)
	publishCommand()
end

local function setJumpEnabled(life: Life, isEnabled: boolean)
	if life.isJumpEnabled == isEnabled then
		return
	end

	life.isJumpEnabled = isEnabled
	life.humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, isEnabled)
end

local function apply(life: Life, isCrouching: boolean)
	CrouchState.setCrouching(isCrouching)
	local drop = if isCrouching then CrouchConfig.Drop else 0
	life.hipHeight:SetTarget(CrouchConfig.StandingHipHeight - drop)
	if isCrouching then
		life.canStand = false
		life.nextHeadroomCheck = 0
	else
		setJumpEnabled(life, true)
	end
end

-- Muda na hora na tela e desfaz se o server recusar
local function changeCrouching(life: Life, isCrouching: boolean)
	life.isUnconfirmed = false
	apply(life, isCrouching)
	requestId += 1
	local id = requestId

	task.spawn(function()
		local isAccepted = CrouchServiceClient.setCrouching(isCrouching)
		if isAccepted or id ~= requestId or currentLife ~= life then
			return
		end

		retryTime = os.clock() + CrouchConfig.RetryDelay
		-- Recusado já embaixo de um teto, levantar atravessaria: continua e pede de novo
		if isCrouching and not CrouchSpaceModule.canStand(life.character) then
			life.isUnconfirmed = true
			return
		end

		apply(life, not isCrouching)
	end)
end

local function isOnGround(humanoid: Humanoid): boolean
	local state = humanoid:GetState()

	return humanoid.FloorMaterial ~= Enum.Material.Air
		and state ~= Enum.HumanoidStateType.Jumping
		and state ~= Enum.HumanoidStateType.Freefall
end

-- Sem espaço acima, o pulo fica bloqueado
local function checkHeadroom(life: Life): boolean
	local now = os.clock()
	life.nextHeadroomCheck = now + CrouchConfig.HeadroomCheckInterval
	life.canStand = CrouchSpaceModule.canStand(life.character)
	setJumpEnabled(life, life.canStand)
	-- A espera conta da primeira checagem livre depois de um teto, e não da última com teto
	if life.canStand and life.isUnderCeiling then
		ceilingExitTime = now + CrouchConfig.CeilingExitDelay
	end
	life.isUnderCeiling = not life.canStand

	return life.canStand
end

local function updateCrouched(life: Life)
	local now = os.clock()
	if life.isUnconfirmed and now >= retryTime then
		changeCrouching(life, true)
	end
	if now >= life.nextHeadroomCheck then
		checkHeadroom(life)
	end

	if not life.canStand or isCommanded() or now < math.max(retryTime, ceilingExitTime) then
		return
	end

	-- A última checagem pode ser de antes de ele entrar embaixo de um teto. Saindo de um agora
	-- mesmo, esta é a que começa a espera
	if checkHeadroom(life) and now >= ceilingExitTime then
		changeCrouching(life, false)
	end
end

local function updateStanding(life: Life)
	local now = os.clock()
	if isCommanded() and now >= math.max(retryTime, jumpGuardEnd) and isOnGround(life.humanoid) then
		changeCrouching(life, true)
	end
end

local function update(deltaTime: number)
	local life = currentLife
	if not life then
		return
	end

	if CrouchState.isCrouching() then
		updateCrouched(life)
	else
		updateStanding(life)
	end

	life.hipHeight:Step(deltaTime)
	-- Escrito todo frame: o valor final que o server replica não pode cortar a transição
	life.humanoid.HipHeight = math.clamp(
		life.hipHeight:GetPosition(),
		CrouchConfig.StandingHipHeight - CrouchConfig.Drop,
		CrouchConfig.StandingHipHeight
	)
end

local function onJumpRequest()
	local life = currentLife
	if not life then
		return
	end

	if CrouchState.isCrouching() then
		if not checkHeadroom(life) then
			return
		end

		setToggled(false)
		changeCrouching(life, false)
	end

	jumpGuardEnd = os.clock() + CrouchConfig.JumpGuard
end

-- Agachar vence a corrida
local function onCommandStarted()
	publishCommand()
	SprintState.interrupt()
end

local function onButtonPressed()
	if SettingsMenuState.isOpen() then
		return
	end

	setToggled(not isToggled)
	if isToggled then
		onCommandStarted()
	end
end

-- O último comando vence: a corrida desliga o botão e passa por cima do Ctrl segurado
local function onStandRequested()
	isKeySuppressed = true
	setToggled(false)
end

local function clearInput()
	table.clear(heldKeys)
	isKeySuppressed = false
	setToggled(false)
end

local function endLife()
	clearInput()
	button:setAlive(false)
	CrouchState.setCrouching(false)

	local life = currentLife
	if life then
		currentLife = nil
		life.diedConnection:Disconnect()
		life.hipHeight:Destroy()
	end
end

local function startLife(character: Model)
	endLife()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter morrido ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	retryTime = 0
	jumpGuardEnd = 0
	ceilingExitTime = 0
	button:setAlive(true)
	currentLife = {
		character = character,
		humanoid = humanoid,
		hipHeight = SpringModule.new(CrouchConfig.StandingHipHeight, {
			Frequency = CrouchConfig.Spring.Frequency,
			DampingRatio = CrouchConfig.Spring.DampingRatio,
			Manual = true,
		}),
		diedConnection = humanoid.Died:Connect(endLife),
		canStand = false,
		nextHeadroomCheck = 0,
		isJumpEnabled = true,
		isUnderCeiling = false,
		isUnconfirmed = false,
	}
end

UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if isGameProcessed or SettingsMenuState.isOpen() then
		return
	end

	if table.find(CrouchConfig.Keys, input.KeyCode) then
		heldKeys[input.KeyCode] = true
		isKeySuppressed = false
		onCommandStarted()
	end
end)

-- Sem filtrar isGameProcessed: a tecla pode ser solta com o chat aberto
UserInputService.InputEnded:Connect(function(input)
	if heldKeys[input.KeyCode] then
		heldKeys[input.KeyCode] = nil
		publishCommand()
	end
end)

-- Fora da janela, o soltar da tecla não chega
UserInputService.WindowFocusReleased:Connect(function()
	table.clear(heldKeys)
	publishCommand()
end)

-- Sem toque o botão some, e o que ele ligou não teria como ser desligado
TouchInput.observe(function(isTouch)
	if not isTouch then
		setToggled(false)
	end
end)

button:onPressed(onButtonPressed)
CrouchState.onStandRequested(onStandRequested)
UserInputService.JumpRequest:Connect(onJumpRequest)
RunService.PreSimulation:Connect(update)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
if player.Character then
	startLife(player.Character)
end
