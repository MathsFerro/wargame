--!strict
-- Controla a escolha de time, o nascimento, o respawn, a troca e o intervalo entre as partidas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local GearService = require(script.Parent.Parent.Gear.GearService)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local StarterToolService = require(script.Parent.Parent.Equipment.StarterToolService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TeamRulesModule = require(ReplicatedStorage.Shared.Modules.TeamRulesModule)

export type Response = { Success: boolean, Message: string }

-- Uma morte que aceita o Self-revive
export type Death = {
	id: number, -- para lembrar da morte sem segurar o personagem
	character: Model,
	team: Team?,
	cframe: CFrame, -- a raiz do personagem, só com o giro horizontal
}

type PlayerState = {
	characterConnection: RBXScriptConnection?,
	lifeConnections: { RBXScriptConnection },
	-- O respawn agendado ou, durante uma compra na tela de morte, o fim da espera por ela
	respawnThread: thread?,
	death: Death?,
	isSpawning: boolean,
	-- O personagem só nasce com um "Deploy": na entrada e depois de "Edit Loadout"
	isAwaitingDeploy: boolean,
	diedAt: number?,
	-- Desde quando o tempo do respawn está parado. nil com ele correndo
	pausedAt: number?,
	-- O personagem cuja morte ainda não passou pelo "onDeath". "diedAt" não serve: zera antes de o
	-- corpo morto ser trocado
	unreportedCharacter: Model?,
	isSwitchDeath: boolean, -- a morte pela troca de time não entra nas estatísticas
}

local states: { [Player]: PlayerState } = {}
local teams: { Team } = {}
-- Entre uma partida e outra ninguém nasce nem troca de time
local isIntermission = false
-- Com StreamingEnabled, quem não tem personagem precisa de um foco para receber o mapa que a
-- câmera aérea mostra
local overviewFocus: BasePart

local TeamService = {}

local function disconnectLife(state: PlayerState)
	for _, connection in state.lifeConnections do
		connection:Disconnect()
	end
	table.clear(state.lifeConnections)
end

local lastDeathId = 0

local function cancelRespawn(state: PlayerState)
	if state.respawnThread then
		task.cancel(state.respawnThread)
		state.respawnThread = nil
	end
end

-- Publicado porque, na queda do mapa, o Humanoid não avisa a morte ao client
local function setDiedAt(player: Player, state: PlayerState, diedAt: number?)
	state.diedAt = diedAt
	state.pausedAt = nil
	player:SetAttribute(TeamConfig.DeadAttribute, if diedAt then true else nil)
end

-- O tempo que passou parado não conta na espera: a hora da morte anda junto
local function endPause(state: PlayerState)
	if state.pausedAt and state.diedAt then
		state.diedAt += os.clock() - state.pausedAt
	end
	state.pausedAt = nil
end

-- O client mostra o botão "Revive" por este atributo
local function setDeath(player: Player, state: PlayerState, death: Death?)
	state.death = death
	player:SetAttribute(ReviveConfig.AvailableAttribute, if death then true else nil)
end

-- nil na queda do mapa, na troca de time e em quem morreu antes de receber os itens
local function readDeath(player: Player, state: PlayerState, character: Model): Death?
	local root = character:FindFirstChild("HumanoidRootPart")
	if
		state.isSwitchDeath
		or not character:IsDescendantOf(workspace)
		or not root
		or not root:IsA("BasePart")
		or root.Position.Y < ReviveConfig.MinDeathHeight
		or not StarterToolService.getKit(player, character)
	then
		return nil
	end

	local _, yaw = root.CFrame:ToEulerAnglesYXZ()

	lastDeathId += 1

	return {
		id = lastDeathId,
		character = character,
		team = player.Team,
		cframe = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0),
	}
end

-- Uma morte no mesmo frame do fim da partida pode não ter avisado ainda, e a kill já foi contada
local function reportPendingDeath(player: Player, state: PlayerState, character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local isUnreported = character == state.unreportedCharacter and not state.isSwitchDeath
	if isUnreported and humanoid and humanoid.Health <= 0 then
		StatsService.reportDeath(player)
	end
end

-- Tira o personagem do jogo sem contar morte nem deixar arma no chão
local function collectCharacter(player: Player, state: PlayerState)
	player.ReplicationFocus = overviewFocus

	local character = player.Character
	if character then
		reportPendingDeath(player, state, character)
	end

	disconnectLife(state)
	setDeath(player, state, nil)
	setDiedAt(player, state, nil)
	state.unreportedCharacter = nil
	if not character then
		return
	end

	StarterToolService.takePrimary(player, character)
	-- O equipamento volta ao pool antes de o corpo sumir
	GearService.recover(character)
	player.Character = nil
	character:Destroy()
end

local scheduleRespawn: (player: Player, state: PlayerState) -> ()

-- nil se a criação falhou, o jogador saiu ou a partida acabou durante ela
local function loadCharacter(player: Player, state: PlayerState, isRevived: boolean): Model?
	-- A remoção do corpo antigo não pode agendar outro respawn
	disconnectLife(state)
	setDeath(player, state, nil)
	-- Antes do personagem, para o client já saber para onde virar a câmera
	player:SetAttribute(ReviveConfig.RevivedAttribute, if isRevived then true else nil)

	state.isAwaitingDeploy = false
	setDiedAt(player, state, nil)
	state.isSpawning = true
	-- Sem foco próprio, o streaming volta a seguir o personagem
	player.ReplicationFocus = nil
	local isOk, message = pcall(player.LoadCharacterAsync, player)
	state.isSpawning = false

	-- O jogador pode ter saído durante a criação
	if states[player] ~= state then
		return nil
	end

	if not isOk then
		warn(`[Team] falha ao criar o personagem: {message}`)
		scheduleRespawn(player, state)
		return nil
	end

	-- A partida acabou enquanto o personagem era criado
	if isIntermission then
		collectCharacter(player, state)
		state.isAwaitingDeploy = true
		return nil
	end

	return player.Character
end

local function spawnCharacter(player: Player, state: PlayerState)
	if loadCharacter(player, state, false) then
		StarterToolService.deliver(player)
	end
end

function scheduleRespawn(player: Player, state: PlayerState)
	if state.respawnThread or state.isAwaitingDeploy or isIntermission then
		return
	end

	endPause(state)
	-- Depois de uma compra cancelada, só falta o resto da espera. Sem a hora da morte, a criação do
	-- personagem falhou, e a nova tentativa espera o tempo inteiro
	local elapsed = if state.diedAt then os.clock() - state.diedAt else 0
	local delay = math.max(0, TeamConfig.RespawnDelay - elapsed)
	state.respawnThread = task.delay(delay, function()
		-- Liberada antes, para o novo personagem não cancelar a própria thread
		state.respawnThread = nil
		spawnCharacter(player, state)
	end)
end

local function onDeath(player: Player, state: PlayerState, character: Model)
	-- Died e a saída do corpo do mapa avisam a mesma morte. E, em quem sai vivo do servidor, o corpo some
	-- antes do PlayerRemoving: sair não é morrer
	if state.diedAt or player.Parent ~= Players then
		return
	end

	setDiedAt(player, state, os.clock())
	state.unreportedCharacter = nil
	if not state.isSwitchDeath then
		StatsService.reportDeath(player)
	end
	setDeath(player, state, readDeath(player, state, character))
	scheduleRespawn(player, state)
end

local function onCharacterAdded(player: Player, state: PlayerState, character: Model)
	-- O aviso pode chegar depois de a partida acabar e o personagem ser recolhido: aceitá-lo desfaria
	-- a espera pelo "Deploy" da partida seguinte. O que ainda está nascendo, o loadCharacter recolhe
	if isIntermission or player.Character ~= character then
		return
	end

	disconnectLife(state)
	cancelRespawn(state)
	setDeath(player, state, nil)
	state.isAwaitingDeploy = false
	setDiedAt(player, state, nil)
	state.unreportedCharacter = character
	state.isSwitchDeath = false
	-- Com StreamingEnabled, a câmera de morte precisa de um eliminador distante no client
	character.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- O jogador pode ter saído ou renascido durante a espera
	if states[player] ~= state or player.Character ~= character then
		return
	end

	-- Sem nome nem barra de vida acima da cabeça, para ninguém
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	table.insert(
		state.lifeConnections,
		humanoid.Died:Connect(function()
			onDeath(player, state, character)
		end)
	)
	-- Cobre o corpo destruído sem morte, como em uma queda do mapa
	table.insert(
		state.lifeConnections,
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(workspace) then
				onDeath(player, state, character)
			end
		end)
	)

	if humanoid.Health <= 0 then
		onDeath(player, state, character)
	end
end

local function addPlayer(player: Player)
	if states[player] then
		return
	end

	local state: PlayerState = {
		lifeConnections = {},
		isSpawning = false,
		isAwaitingDeploy = true,
		isSwitchDeath = false,
	}
	states[player] = state
	player.ReplicationFocus = overviewFocus

	state.characterConnection = player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, state, character)
	end)
end

local function removePlayer(player: Player)
	local state = states[player]
	if not state then
		return
	end

	states[player] = nil
	cancelRespawn(state)
	disconnectLife(state)

	if state.characterConnection then
		state.characterConnection:Disconnect()
	end
end

local function protectSpawn(instance: Instance)
	if instance:IsA("SpawnLocation") then
		instance.Duration = TeamConfig.SpawnProtectionDuration
	end
end

local function setUpTeams()
	for index, settings in TeamConfig.Teams do
		local team = Teams:WaitForChild(settings.Name) :: Team
		team.TeamColor = settings.Color
		teams[index] = team
	end
end

local function createOverviewFocus(): BasePart
	local part = Instance.new("Part")
	part.Name = "OverviewFocus"
	part.Size = Vector3.one
	part.Position = TeamConfig.OverviewCamera.LookAt
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Parent = workspace

	return part
end

function TeamService.init()
	setUpTeams()
	overviewFocus = createOverviewFocus()

	workspace.DescendantAdded:Connect(protectSpawn)
	for _, descendant in workspace:GetDescendants() do
		protectSpawn(descendant)
	end

	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

-- Recolhe todos os personagens e segura nascimentos e trocas até o "startRound"
function TeamService.endRound()
	isIntermission = true
	for player, state in states do
		cancelRespawn(state)
		collectCharacter(player, state)
		-- Na partida seguinte, todos nascem só com um novo "Deploy"
		state.isAwaitingDeploy = true
	end
end

-- Tira o time de todos, que escolhem de novo. Ninguém nasce sozinho
function TeamService.startRound()
	isIntermission = false
	for player in states do
		player.Team = nil
		player.Neutral = true
	end
end

function TeamService.chooseTeam(player: Player, teamName: string): Response
	if isIntermission then
		return { Success = false, Message = "Wait for the next match" }
	end

	if not states[player] or table.find(teams, player.Team) then
		return { Success = false, Message = "You can't choose a team right now" }
	end

	local index: number? = nil
	for candidate, team in teams do
		if team.Name == teamName then
			index = candidate
		end
	end
	if not index then
		return { Success = false, Message = "Invalid team" }
	end

	-- Nada pode pausar a thread entre a contagem e a atribuição
	local team = teams[index]
	local otherTeam = teams[if index == 1 then 2 else 1]
	if not TeamRulesModule.canJoin(#team:GetPlayers(), #otherTeam:GetPlayers()) then
		return { Success = false, Message = "That team is full" }
	end

	player.Team = team

	return { Success = true, Message = "Team chosen" }
end

-- Já deu "Deploy" nesta partida: vale vivo ou esperando o respawn, e não na tela de loadout
function TeamService.isPlaying(player: Player): boolean
	local state = states[player]
	return not isIntermission and state ~= nil and not state.isAwaitingDeploy
end

-- A morte atual, se o jogador ainda pode reviver nela
function TeamService.getDeath(player: Player): Death?
	local state = states[player]
	local death = if state then state.death else nil
	if not state or not death or state.isSpawning or isIntermission then
		return nil
	end

	return if player.Team == death.team then death else nil
end

-- Segura o respawn daquela morte por até duration, contados de agora
function TeamService.delayRespawn(player: Player, death: Death, duration: number)
	if TeamService.getDeath(player) ~= death then
		return
	end

	local state = states[player]
	cancelRespawn(state)
	state.respawnThread = task.delay(duration, function()
		state.respawnThread = nil
		scheduleRespawn(player, state)
	end)
end

-- Como o delayRespawn, mas com o tempo do respawn parado: o que passar até o resumeRespawn, ou até o
-- fim da espera, não conta. Um delayRespawn durante a pausa a mantém
function TeamService.pauseRespawn(player: Player, death: Death, duration: number)
	if TeamService.getDeath(player) ~= death then
		return
	end

	local state = states[player]
	state.pausedAt = state.pausedAt or os.clock()
	TeamService.delayRespawn(player, death, duration)
end

-- Desfaz o delayRespawn e o pauseRespawn: o jogador renasce no tempo que falta ou, se já passou, na
-- hora
function TeamService.resumeRespawn(player: Player, death: Death)
	if TeamService.getDeath(player) ~= death then
		return
	end

	local state = states[player]
	cancelRespawn(state)
	scheduleRespawn(player, state)
end

-- Nasce sem itens com a raiz em rootCFrame. nil se o personagem não chegou a existir. Não pausa a
-- thread antes de cancelar o respawn, para nunca haver dois nascimentos
function TeamService.revive(player: Player, rootCFrame: CFrame): Model?
	if not TeamService.getDeath(player) then
		return nil
	end

	local state = states[player]
	cancelRespawn(state)
	local character = loadCharacter(player, state, true)
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if character and root and root:IsA("BasePart") then
		-- O pivô do R6 pode não ser a raiz
		character:PivotTo(rootCFrame * root.CFrame:ToObjectSpace(character:GetPivot()))
	end

	return character
end

-- Cancela o respawn automático de quem morreu, que passa a esperar o "Deploy". Também desiste do
-- Self-revive nesta morte
function TeamService.holdRespawn(player: Player)
	local state = states[player]
	if not state or state.isSpawning or not state.diedAt then
		return
	end

	state.isAwaitingDeploy = true
	cancelRespawn(state)
	-- O "Deploy" confere a espera pela hora da morte
	endPause(state)
	setDeath(player, state, nil)
end

-- Diz se um "Deploy" seria aceito agora, sem criar o personagem
function TeamService.checkDeploy(player: Player): Response
	if isIntermission then
		return { Success = false, Message = "Wait for the next match" }
	end

	local state = states[player]
	if not state or not state.isAwaitingDeploy or state.isSpawning then
		return { Success = false, Message = "You can't deploy right now" }
	end

	if not table.find(teams, player.Team) then
		return { Success = false, Message = "Choose a team first" }
	end

	if state.diedAt and os.clock() - state.diedAt < TeamConfig.RespawnDelay then
		return { Success = false, Message = "Wait for the respawn timer" }
	end

	return { Success = true, Message = "Ready to deploy" }
end

function TeamService.deploy(player: Player): Response
	local response = TeamService.checkDeploy(player)
	if not response.Success then
		return response
	end

	task.spawn(spawnCharacter, player, states[player])

	return { Success = true, Message = "Deploying" }
end

function TeamService.switchTeam(player: Player): Response
	local state = states[player]
	local currentIndex = table.find(teams, player.Team)
	if isIntermission or not state or not currentIndex or state.isSpawning then
		return { Success = false, Message = "You can't switch teams right now" }
	end

	local currentTeam = teams[currentIndex]
	local otherTeam = teams[if currentIndex == 1 then 2 else 1]
	if not TeamRulesModule.canSwitch(#currentTeam:GetPlayers(), #otherTeam:GetPlayers()) then
		return { Success = false, Message = "Teams would be unbalanced" }
	end

	-- Quem já morreu perde o revive, e a espera de uma compra acaba
	local death = TeamService.getDeath(player)
	if death then
		TeamService.resumeRespawn(player, death)
		setDeath(player, state, nil)
	end

	player.Team = otherTeam
	StatsService.resetStreak(player)

	-- Zerar a vida não passa pela arma, então não conta kill. Quem já morreu só renasce na base nova
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid and humanoid.Health > 0 then
		state.isSwitchDeath = true
		humanoid.Health = 0
	end

	return { Success = true, Message = "Team switched" }
end

return table.freeze(TeamService)
