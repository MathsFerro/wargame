--!strict
-- Entrada do agachar: tecla C, botão Crouch, pulo e a transição da altura do próprio personagem.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local CrouchConfig = require(ReplicatedStorage.Shared.CrouchConfig)
local CrouchServiceClient = require(script.Parent.CrouchServiceClient)
local CrouchSpaceModule = require(ReplicatedStorage.Shared.Modules.CrouchSpaceModule)
local CrouchState = require(script.Parent.CrouchState)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)
local ToggleButton = require(script.Parent.Parent.Input.ToggleButton)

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
local button = ToggleButton.new(player:WaitForChild("PlayerGui"), {
	name = "Crouch",
	screenName = "CrouchControls",
})

local currentLife: Life? = nil
-- Alternado pela tecla C e pelo botão de toque
local isToggled = false
-- Numera os pedidos, para a resposta de um antigo não desfazer o atual
local requestId = 0
local retryTime = 0
-- Antes disso não deita nem levanta
local nextChangeTime = 0
local jumpGuardEnd = 0
local ceilingExitTime = 0

local function setToggled(value: boolean)
	isToggled = value
	button:setOn(value)
	CrouchState.setCommanded(value)
end

local function setJumpEnabled(life: Life, isEnabled: boolean)
	if life.isJumpEnabled == isEnabled then
		return
	end

	life.isJumpEnabled = isEnabled
	life.humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, isEnabled)
end

local function apply(life: Life, isCrouching: boolean)
	-- Repetir o pedido recusado embaixo de um teto não é uma troca
	if CrouchState.isCrouching() ~= isCrouching then
		nextChangeTime = os.clock() + CrouchConfig.ChangeDelay
	end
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

-- Sem espaço acima ou logo depois de deitar, o pulo fica bloqueado
local function checkHeadroom(life: Life): boolean
	local now = os.clock()
	life.nextHeadroomCheck = now + CrouchConfig.HeadroomCheckInterval
	life.canStand = CrouchSpaceModule.canStand(life.character)
	setJumpEnabled(life, life.canStand and now >= nextChangeTime)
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

	local readyTime = math.max(retryTime, ceilingExitTime, nextChangeTime)
	if not life.canStand or isToggled or now < readyTime then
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
	local readyTime = math.max(retryTime, jumpGuardEnd, nextChangeTime)
	if isToggled and now >= readyTime and isOnGround(life.humanoid) then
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
	-- Só o client o escreve: vindo do server, daria um tranco no meio da transição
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
		-- Pular também levanta, e não pode furar a espera
		if not checkHeadroom(life) or os.clock() < nextChangeTime then
			return
		end

		setToggled(false)
		changeCrouching(life, false)
	end

	jumpGuardEnd = os.clock() + CrouchConfig.JumpGuard
end

-- Agachar vence a corrida
local function onToggleRequested()
	if ActionLock.isLocked() or LadderState.isClimbing() then
		return
	end

	setToggled(not isToggled)
	if isToggled then
		SprintState.interrupt()
	end
end

-- O último comando vence: a corrida levanta
local function onStandRequested()
	setToggled(false)
end

-- Um comando dado no ar, antes de agarrar a escada, faria deitar ao sair dela
local function onLadderChanged()
	if LadderState.isClimbing() then
		setToggled(false)
	end
end

local function endLife()
	setToggled(false)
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
	nextChangeTime = 0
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
	if not isGameProcessed and table.find(CrouchConfig.Keys, input.KeyCode) then
		onToggleRequested()
	end
end)

button:onPressed(onToggleRequested)
CrouchState.onStandRequested(onStandRequested)
LadderState.onChanged(onLadderChanged)
UserInputService.JumpRequest:Connect(onJumpRequest)
RunService.PreSimulation:Connect(update)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
LocalDeath.observe(endLife)
if player.Character then
	startLife(player.Character)
end
