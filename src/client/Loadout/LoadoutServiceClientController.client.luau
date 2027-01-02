--!strict
-- Entrada do loadout no client: tela na entrada, "Edit Loadout" na morte, tecla no PC, botão do topo
-- no toque e contagem do respawn. No intervalo entre as partidas, o personagem some sem morte, e a partida seguinte abre a tela.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local Cursor = require(script.Parent.Parent.Input.Cursor)
local DeathCamState = require(script.Parent.Parent.DeathCam.DeathCamState)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutChat = require(script.Parent.LoadoutChat)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutEditButton = require(script.Parent.LoadoutEditButton)
local LoadoutPassServiceClient = require(script.Parent.LoadoutPassServiceClient)
local LoadoutScreen = require(script.Parent.LoadoutScreen)
local LoadoutScreenState = require(script.Parent.LoadoutScreenState)
local LoadoutServiceClient = require(script.Parent.LoadoutServiceClient)
local LoadoutTopbarButton = require(script.Parent.LoadoutTopbarButton)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local MatchState = require(script.Parent.Parent.Match.MatchState)
local MenuButtons = require(script.Parent.Parent.Hud.MenuButtons)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local RespawnPauseState = require(script.Parent.Parent.Revive.RespawnPauseState)
local ReviveButton = require(script.Parent.Parent.Revive.ReviveButton)
local SettingsMenuState = require(script.Parent.Parent.Settings.SettingsMenuState)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)

local COUNTDOWN_STEP = 0.1

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local screen = LoadoutScreen.new(playerGui)
local editButton = LoadoutEditButton.new(playerGui)
local topbarButton = LoadoutTopbarButton.new(playerGui)

-- A última aceita pelo server, que já vem marcada na próxima abertura
local usedLoadout: LoadoutConfig.Loadout = LoadoutConfig.DefaultLoadout
-- nil com o personagem vivo ou antes do primeiro nascimento
local deathTime: number? = nil
-- Desde quando o tempo do respawn está parado pelo menu de compra do Self-revive. nil com ele correndo
local pausedAt: number? = nil
local countdownThread: thread? = nil
-- Ativa enquanto um "Deploy" aceito espera o personagem
local spawnTimeoutThread: thread? = nil
local isRequesting = false
local isTouch = false
local lifeConnections: { RBXScriptConnection } = {}

local function setMenuCursor(isMenuVisible: boolean)
	Cursor.setVisible("Loadout", isMenuVisible)
end

local function isAlive(): boolean
	return deathTime == nil and player.Character ~= nil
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

	return math.max(0, delay - ((pausedAt or os.clock()) - diedAt))
end

-- A folga não aparece no número: a contagem começa no tempo de respawn
local function showCountdown()
	local remainingTime = getRemainingTime()
	local shownTime = math.min(remainingTime, TeamConfig.RespawnDelay)
	screen:setCountdown(shownTime)
	editButton:setCountdown(shownTime)

	-- Morto e já podendo renascer: a tela deixa de mostrar o jogo
	if deathTime and remainingTime <= 0 and screen:isOpen() then
		screen:darken()
		DeathCamState.stopFollowing()
	end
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

-- O tempo que passou parado não conta na espera: a hora da morte anda junto, como no server
local function onRespawnPauseChanged()
	if RespawnPauseState.isPaused() then
		pausedAt = pausedAt or os.clock()
		return
	end

	if pausedAt and deathTime then
		deathTime += os.clock() - pausedAt
		startCountdown()
	end
	pausedAt = nil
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

local function showScreen()
	editButton:setVisible(false)
	screen:open(usedLoadout)
	setMenuCursor(true)
	ActionLock.set("Loadout", true)
	LoadoutScreenState.setOpen(true)
	LoadoutChat.setVisible(false)
end

local function openScreen()
	MenuButtons.setLoadoutClose(nil)
	showScreen()
	startCountdown()
end

local function openScreenAlive()
	showScreen()
	screen:setNextRespawn()
end

local function closeScreen()
	MenuButtons.setLoadoutClose(nil)
	screen:close()
	setMenuCursor(false)
	ActionLock.set("Loadout", false)
	LoadoutScreenState.setOpen(false)
	LoadoutChat.setVisible(true)
end

local function closeMenus()
	stopCountdown()
	stopWaitingSpawn()
	editButton:setVisible(false)
	closeScreen()
end

local function onDeath()
	-- Died, a saída do corpo do mapa e o server avisam a mesma morte. No intervalo não há morte
	if deathTime or MatchState.isIntermission() then
		return
	end

	deathTime = os.clock()
	setMenuCursor(true)
	if not screen:isOpen() then
		editButton:setVisible(true)
		startCountdown()
		return
	end

	-- Morreu escolhendo: vale como "Edit Loadout", e a escolha em andamento é mantida. Agora só o
	-- "Deploy" fecha a tela
	MenuButtons.setLoadoutClose(nil)
	LoadoutServiceClient.editLoadout()
	screen:setMessage("")
	screen:closeChangeMenu()
	startCountdown()
end

local function disconnectLife()
	for _, connection in lifeConnections do
		connection:Disconnect()
	end
	table.clear(lifeConnections)
end

-- O server recolhe os personagens: quem está na tela de loadout continua nela
local function onIntermission()
	local isDead = deathTime ~= nil
	disconnectLife()
	stopCountdown()
	stopWaitingSpawn()
	deathTime = nil
	editButton:setVisible(false)
	if not screen:isOpen() then
		setMenuCursor(false)
		return
	end

	-- Morto na tela, a câmera de morte não pode seguir atrás dela
	if isDead then
		screen:darken()
		DeathCamState.stopFollowing()
	end

	MenuButtons.setLoadoutClose(nil)
	screen:setMessage("")
	screen:setCountdown(0)
end

-- Na partida seguinte ninguém nasce sozinho: a tela volta a aparecer depois da escolha de time
local function onNewMatch()
	if player.Character or not player.Team then
		return
	end

	if not screen:isOpen() then
		openScreen()
		return
	end

	stopWaitingSpawn()
	screen:setMessage("")
	startCountdown()
end

-- Sem time, quem está na frente é a tela de escolha
local function onTeamChanged()
	if not player.Team then
		deathTime = nil
		closeMenus()
		return
	end

	if not player.Character and not screen:isOpen() then
		openScreen()
	end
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

-- Vivo: salva sem nascer e fecha a tela. Sem troca, só fecha
local function confirmNextRespawn()
	if isRequesting then
		return
	end

	local selection = screen:getSelection()
	local isUnchanged = selection.Primary == usedLoadout.Primary
		and selection.Secondary == usedLoadout.Secondary
		and selection.Gadget == usedLoadout.Gadget
		and selection.Throwable == usedLoadout.Throwable
	if isUnchanged then
		closeScreen()
		return
	end

	isRequesting = true
	local response = LoadoutServiceClient.save(selection)
	isRequesting = false

	if response.Success then
		usedLoadout = selection
	end

	-- O jogador pode ter morrido antes da resposta, e a tela passou a ser a do "Deploy"
	if not isAlive() or not screen:isOpen() then
		return
	end

	if not response.Success then
		screen:setMessage(response.Message)
		return
	end

	closeScreen()
end

-- Aberta em vida, o "X" do toque vale como "Confirm"
local function openScreenToEdit()
	openScreenAlive()
	MenuButtons.setLoadoutClose(confirmNextRespawn)
end

local function editAfterDeath()
	LoadoutServiceClient.editLoadout()
	openScreen()
end

local function onToggleKey()
	if isAlive() then
		if screen:isOpen() then
			confirmNextRespawn()
		else
			openScreenToEdit()
		end
		return
	end

	-- Morto, a tecla vale como o botão "Edit Loadout"
	if deathTime and not screen:isOpen() then
		editAfterDeath()
	end
end

-- Aberta, o botão vale como a tecla, inclusive sem agir sob o Settings. No intervalo e no loading ele não abre a tela
local function onTopbarButton()
	if screen:isOpen() then
		if not SettingsMenuState.isOpen() then
			onToggleKey()
		end
		return
	end

	if MatchState.isIntermission() or workspace:GetAttribute(MapConfig.LoadingAttribute) ~= nil then
		return
	end

	SettingsMenuState.setOpen(false)
	onToggleKey()
	if screen:isOpen() then
		LoadoutScreenState.notifyOpenedByButton()
	end
end

-- Só para quem joga por toque: no PC há a tecla. Sem time não há tela para abrir
local function updateTopbarButton()
	topbarButton:setVisible(isTouch and player.Team ~= nil)
end

-- Sem o atributo (carregando ou sem sessão), só os itens livres, e o header fica sem o nível
local function updateLevel()
	screen:setLevel(player:GetAttribute(ProgressionConfig.Attributes.Level) :: number?)
end

-- A barra do header mostra a XP já feita dentro do nível atual; a do próximo desbloqueio usa a total
local function updateLevelProgress()
	local totalXp = player:GetAttribute(ProgressionConfig.Attributes.Xp)
	if typeof(totalXp) ~= "number" then
		return
	end

	local progress = LevelModule.fromXp(totalXp)
	screen:setLevelProgress(progress.xpInLevel / progress.xpToNext)
	screen:setTotalXp(totalXp)
end

player:GetAttributeChangedSignal(ProgressionConfig.Attributes.Level):Connect(updateLevel)
player:GetAttributeChangedSignal(ProgressionConfig.Attributes.Xp):Connect(updateLevelProgress)
updateLevelProgress()
updateLevel()

-- O item comprado já fica marcado; vale no "Deploy" ou no "Confirm", como qualquer escolha
LoadoutPassServiceClient.observeOwnership(function(itemId, wasRequested)
	-- Passe que não é item do loadout (a capacidade de terra) não tem o que equipar
	if wasRequested and LoadoutCatalog.Items[itemId] then
		screen:equip(itemId)
	else
		screen:refresh()
	end
end)
LoadoutPassServiceClient.onPriceLoaded(function()
	screen:refresh()
end)
screen:onBuyPressed(LoadoutPassServiceClient.promptPurchase)

MatchState.onChanged(function()
	if MatchState.isIntermission() then
		onIntermission()
	else
		onNewMatch()
	end
end)

RespawnPauseState.onChanged(onRespawnPauseChanged)
editButton:onPressed(editAfterDeath)
-- Some junto com o "Edit Loadout": tocar nele, usar a tecla ou morrer com a tela aberta desiste do revive
ReviveButton.mount(editButton:getRow())
-- No toque, o "X" do canto daria lugar a dois botões de fechar quase encostados
screen:onChangeMenuToggled(MenuButtons.setLoadoutCloseHidden)
screen:onDeployPressed(function()
	if isAlive() then
		confirmNextRespawn()
	else
		requestDeploy()
	end
end)

-- isGameProcessed cobre quem está digitando no chat
UserInputService.InputBegan:Connect(function(input, isGameProcessed)
	if isGameProcessed or SettingsMenuState.isOpen() then
		return
	end

	if input.KeyCode == LoadoutConfig.ToggleKey and player.Team then
		onToggleKey()
	end
end)

topbarButton:onPressed(onTopbarButton)
TouchInput.observe(function(value)
	isTouch = value
	updateTopbarButton()
end)

player:GetPropertyChangedSignal("Team"):Connect(updateTopbarButton)
player:GetPropertyChangedSignal("Team"):Connect(onTeamChanged)
-- Na queda do mapa só este aviso chega
LocalDeath.observe(onDeath)
player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
	onCharacterAdded(player.Character)
else
	onTeamChanged()
end
