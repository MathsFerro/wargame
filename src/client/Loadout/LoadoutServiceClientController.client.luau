--!strict
-- Entrada do loadout no client: tela na entrada, "Edit Loadout" na morte e contagem do respawn.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutEditButton = require(script.Parent.LoadoutEditButton)
local LoadoutScreen = require(script.Parent.LoadoutScreen)
local LoadoutServiceClient = require(script.Parent.LoadoutServiceClient)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local COUNTDOWN_STEP = 0.1

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local screen = LoadoutScreen.new(playerGui)
local editButton = LoadoutEditButton.new(playerGui)

-- A do último "Deploy" aceito, que já vem marcada na próxima abertura
local usedLoadout: WeaponConfig.Loadout = WeaponConfig.DefaultLoadout
-- nil com o personagem vivo ou antes do primeiro nascimento
local deathTime: number? = nil
local countdownThread: thread? = nil
-- Ativa enquanto um "Deploy" aceito espera o personagem
local spawnTimeoutThread: thread? = nil
local isRequesting = false
local lifeConnections: { RBXScriptConnection } = {}

-- Único dono do cursor: a mira substitui o cursor no jogo, e os menus precisam dele
local function setMenuCursor(isMenuVisible: boolean)
	UserInputService.MouseIconEnabled = isMenuVisible
end

local function stopCountdown()
	if countdownThread then
		task.cancel(countdownThread)
		countdownThread = nil
	end
end

local function getRemainingTime(): number
	local diedAt = deathTime
	if not diedAt then
		return 0
	end

	local delay = TeamConfig.RespawnDelay + LoadoutConfig.CountdownMargin

	return math.max(0, delay - (os.clock() - diedAt))
end

-- A folga não aparece no número: a contagem começa no tempo de respawn
local function showCountdown()
	screen:setCountdown(math.min(getRemainingTime(), TeamConfig.RespawnDelay))
end

local function startCountdown()
	stopCountdown()
	showCountdown()

	countdownThread = task.spawn(function()
		while getRemainingTime() > 0 do
			task.wait(COUNTDOWN_STEP)
			showCountdown()
		end
		countdownThread = nil
	end)
end

local function stopWaitingSpawn()
	if spawnTimeoutThread then
		task.cancel(spawnTimeoutThread)
		spawnTimeoutThread = nil
	end
end

-- Se o personagem não vier, a tela não pode ficar presa em "Deploying..."
local function waitForSpawn()
	spawnTimeoutThread = task.delay(LoadoutConfig.SpawnTimeout, function()
		spawnTimeoutThread = nil
		startCountdown()
		screen:setMessage("Deploy is taking too long. Try again")
	end)
end

local function openScreen()
	editButton:setVisible(false)
	screen:open(usedLoadout)
	-- A barra de itens fica por cima da tela e cobriria o "Deploy"
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	setMenuCursor(true)
	startCountdown()
end

local function closeMenus()
	stopCountdown()
	stopWaitingSpawn()
	editButton:setVisible(false)
	if screen:isOpen() then
		screen:close()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
	end
	setMenuCursor(false)
end

local function onDeath()
	-- Died e a saída do corpo do mapa avisam a mesma morte
	if deathTime then
		return
	end

	deathTime = os.clock()
	editButton:setVisible(true)
	setMenuCursor(true)
end

local function disconnectLife()
	for _, connection in lifeConnections do
		connection:Disconnect()
	end
	table.clear(lifeConnections)
end

local function onCharacterAdded(character: Model)
	disconnectLife()
	deathTime = nil
	closeMenus()

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter renascido durante a espera
	if player.Character ~= character then
		return
	end

	table.insert(lifeConnections, humanoid.Died:Connect(onDeath))
	table.insert(
		lifeConnections,
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(workspace) then
				onDeath()
			end
		end)
	)

	if humanoid.Health <= 0 then
		onDeath()
	end
end

local function requestDeploy()
	if isRequesting or spawnTimeoutThread then
		return
	end

	isRequesting = true
	stopCountdown()
	screen:setDeploying()
	local selection = screen:getSelection()
	local response = LoadoutServiceClient.deploy(selection)
	isRequesting = false

	if response.Success then
		usedLoadout = selection
	end

	-- O personagem pode ter nascido, e fechado a tela, antes da resposta
	if not screen:isOpen() then
		return
	end

	if not response.Success then
		startCountdown()
		screen:setMessage(response.Message)
		return
	end

	waitForSpawn()
end

editButton:onPressed(function()
	LoadoutServiceClient.editLoadout()
	openScreen()
end)
screen:onDeployPressed(requestDeploy)

player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
	onCharacterAdded(player.Character)
else
	openScreen()
end
