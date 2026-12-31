--!strict
-- Entrada da inclinação: quando começa e termina, o pedido ao server e a transição na tela.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local AimDownSightsState = require(script.Parent.Parent.AimDownSights.AimDownSightsState)
local CrouchState = require(script.Parent.Parent.Crouch.CrouchState)
local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local LadderState = require(script.Parent.Parent.Ladder.LadderState)
local LeanCamera = require(script.Parent.LeanCamera)
local LeanConfig = require(ReplicatedStorage.Shared.LeanConfig)
local LeanInput = require(script.Parent.LeanInput)
local LeanServiceClient = require(script.Parent.LeanServiceClient)
local LeanSpaceModule = require(ReplicatedStorage.Shared.Modules.LeanSpaceModule)
local LeanState = require(script.Parent.LeanState)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)
local SprintState = require(script.Parent.Parent.Sprint.SprintState)

-- Depois da câmera do Roblox
local RENDER_STEP_NAME = "LeanCamera"

-- O que só existe enquanto o personagem está vivo
type Life = {
	character: Model,
	diedConnection: RBXScriptConnection,
}

local player = Players.LocalPlayer
local input = LeanInput.new(player:WaitForChild("PlayerGui"))
local spring = SpringModule.new(0, {
	Frequency = LeanConfig.Spring.Frequency,
	DampingRatio = LeanConfig.Spring.DampingRatio,
	Manual = true,
})

local currentLife: Life? = nil
local activeSide = 0 -- o pedido ao server
local confirmedSide = 0 -- o último que o server aceitou, para onde uma recusa volta
-- Numera os pedidos, para a resposta de um antigo não desfazer o atual
local requestId = 0
local retryTime = 0
-- O último lado adotado e quando o outro passa a poder ser pedido
local lastSide = 0
local switchTime = 0

local function setActiveSide(side: number)
	activeSide = side
	LeanState.setLeaning(side ~= 0)
end

-- Muda na hora na tela e desfaz se o server recusar
local function changeSide(life: Life, side: number)
	setActiveSide(side)
	-- Inclinar vence a corrida
	if side ~= 0 then
		SprintState.interrupt()
		lastSide = side
		switchTime = os.clock() + LeanConfig.SideSwitchInterval + LeanConfig.SideSwitchMargin
	end
	requestId += 1
	local id = requestId

	task.spawn(function()
		local isAccepted = LeanServiceClient.setLean(side)
		if currentLife ~= life then
			return
		end
		-- As respostas chegam na ordem dos pedidos: a de um antigo também vale aqui
		if isAccepted then
			confirmedSide = side
			return
		end
		-- Um pedido de endireitar não é recusado
		if side == 0 or id ~= requestId then
			return
		end

		retryTime = os.clock() + LeanConfig.RetryDelay
		setActiveSide(confirmedSide)
	end)
end

-- Endireitar nunca espera. O outro lado fica pedido até o intervalo passar
local function canRequest(side: number): boolean
	if side == 0 then
		return true
	end

	local now = os.clock()

	return now >= retryTime and (side == lastSide or now >= switchTime)
end

local function updateRequest(life: Life)
	-- Deitar desliga já no comando, mesmo dado no ar
	local isCrouched = CrouchState.isCrouching() or CrouchState.isCommanded()
	-- Na escada também não se inclina
	local isBlocked = isCrouched or LadderState.isClimbing()
	if isBlocked then
		input:clearToggle()
	end

	local hasWeapon = HeldItemModule.findWeapon(life.character) ~= nil
	-- Um toque ainda não aplicado não sobrevive à arma: voltaria sozinho ao sacar outra
	if activeSide == 0 and not hasWeapon then
		input:clearToggle()
	end
	-- A arma só é exigida para começar
	local canLean = not isBlocked and not ActionLock.isLocked() and (activeSide ~= 0 or hasWeapon)
	local side = if canLean then input:getSide() else 0
	if side ~= activeSide and canRequest(side) then
		changeSide(life, side)
	end

	local isNeeded = AimDownSightsState.isAiming() or activeSide ~= 0 or input:hasToggle()
	input:setButtonsShown(not isBlocked and isNeeded)
end

local function updateOffset(life: Life, deltaTime: number)
	local target = 0
	if activeSide ~= 0 then
		target = activeSide * LeanSpaceModule.findAmount(life.character, activeSide)
	end
	spring:SetTarget(target)
	spring:Step(deltaTime)

	local offset = spring:GetPosition()
	if offset ~= 0 then
		-- A suavização nunca passa do que cabe, senão o corpo e a câmera atravessariam a parede
		local side = math.sign(offset)
		local limit = if side == activeSide
			then math.abs(target)
			else LeanSpaceModule.findAmount(life.character, side)
		if math.abs(offset) > limit then
			offset = side * limit
			spring:SetPosition(offset)
		end
	end
	LeanState.setOffset(offset)
end

local function update(deltaTime: number)
	local life = currentLife
	if life then
		updateRequest(life)
		updateOffset(life, deltaTime)
	end
end

local function reset()
	input:clear()
	setActiveSide(0)
	confirmedSide = 0
	spring:SetPosition(0)
	spring:SetTarget(0)
	LeanState.setOffset(0)
end

local function endLife()
	input:setAlive(false)
	reset()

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

	retryTime = 0
	lastSide = 0
	switchTime = 0
	input:setAlive(true)
	currentLife = {
		character = character,
		diedConnection = humanoid.Died:Connect(endLife),
	}
end

-- O último comando vence: a corrida endireita, e só um novo aperto volta a inclinar
LeanState.onCancelRequested(function()
	input:clear()
	local life = currentLife
	if life and activeSide ~= 0 then
		changeSide(life, 0)
	end
end)

RunService.PreSimulation:Connect(update)
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, LeanCamera.roll)

player.CharacterAdded:Connect(startLife)
player.CharacterRemoving:Connect(endLife)
LocalDeath.observe(endLife)
if player.Character then
	startLife(player.Character)
end
