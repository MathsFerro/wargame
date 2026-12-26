--!strict
-- Atribui o time de cada jogador e controla o nascimento, o respawn e a troca.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local FriendQuery = require(script.Parent.FriendQuery)
local StarterToolService = require(script.Parent.Parent.Equipment.StarterToolService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local TeamAssigner = require(script.Parent.TeamAssigner)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TeamRulesModule = require(ReplicatedStorage.Shared.Modules.TeamRulesModule)

export type Response = { Success: boolean, Message: string }

type PlayerState = {
	characterConnection: RBXScriptConnection?,
	lifeConnections: { RBXScriptConnection },
	respawnThread: thread?,
	isSpawning: boolean,
	-- O personagem só nasce com um "Deploy": na entrada e depois de "Edit Loadout"
	isAwaitingDeploy: boolean,
	-- "Deploy" feito antes de o time ser definido
	isDeployRequested: boolean,
	diedAt: number?,
	isSwitchDeath: boolean, -- a morte pela troca de time não entra nas estatísticas
}

local states: { [Player]: PlayerState } = {}
local teams: { Team } = {}

local TeamService = {}

local function disconnectLife(state: PlayerState)
	for _, connection in state.lifeConnections do
		connection:Disconnect()
	end
	table.clear(state.lifeConnections)
end

local function cancelRespawn(state: PlayerState)
	if state.respawnThread then
		task.cancel(state.respawnThread)
		state.respawnThread = nil
	end
end

local scheduleRespawn: (player: Player, state: PlayerState) -> ()

local function spawnCharacter(player: Player, state: PlayerState)
	-- A remoção do corpo antigo não pode agendar outro respawn
	disconnectLife(state)

	state.isAwaitingDeploy = false
	state.isDeployRequested = false
	state.diedAt = nil
	state.isSpawning = true
	local isOk, message = pcall(player.LoadCharacterAsync, player)
	state.isSpawning = false

	-- O jogador pode ter saído durante a criação
	if states[player] ~= state then
		return
	end

	if not isOk then
		warn(`[Team] falha ao criar o personagem: {message}`)
		scheduleRespawn(player, state)
		return
	end

	StarterToolService.deliver(player)
end

function scheduleRespawn(player: Player, state: PlayerState)
	if state.respawnThread or state.isAwaitingDeploy then
		return
	end

	state.respawnThread = task.delay(TeamConfig.RespawnDelay, function()
		-- Liberada antes, para o novo personagem não cancelar a própria thread
		state.respawnThread = nil
		spawnCharacter(player, state)
	end)
end

local function onDeath(player: Player, state: PlayerState)
	-- Died e a saída do corpo do mapa avisam a mesma morte
	if state.diedAt then
		return
	end

	state.diedAt = os.clock()
	if not state.isSwitchDeath then
		StatsService.reportDeath(player)
	end
	scheduleRespawn(player, state)
end

local function onCharacterAdded(player: Player, state: PlayerState, character: Model)
	disconnectLife(state)
	cancelRespawn(state)
	state.isAwaitingDeploy = false
	state.diedAt = nil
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
			onDeath(player, state)
		end)
	)
	-- Cobre o corpo destruído sem morte, como em uma queda do mapa
	table.insert(
		state.lifeConnections,
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(workspace) then
				onDeath(player, state)
			end
		end)
	)

	if humanoid.Health <= 0 then
		onDeath(player, state)
	end
end

local function countFriendsPerTeam(friends: { Player }): TeamAssigner.PerTeam
	local friendCounts = { 0, 0 }

	for _, friend in friends do
		local index = table.find(teams, friend.Team)
		if index then
			friendCounts[index] += 1
		end
	end

	return friendCounts
end

local function joinTeam(player: Player, state: PlayerState)
	FriendQuery.query(player)
	if states[player] ~= state then
		return
	end

	-- Nada pode pausar a thread entre a contagem e a atribuição
	local counts = { #teams[1]:GetPlayers(), #teams[2]:GetPlayers() }
	local index =
		TeamAssigner.chooseTeam(counts, countFriendsPerTeam(FriendQuery.getFriends(player)))
	if not index then
		warn("[Team] os dois times estão cheios; confira o limite de jogadores do servidor")
		return
	end

	player.Team = teams[index]
	if state.isDeployRequested then
		spawnCharacter(player, state)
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
		isDeployRequested = false,
		isSwitchDeath = false,
	}
	states[player] = state

	state.characterConnection = player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, state, character)
	end)

	task.spawn(joinTeam, player, state)
end

local function removePlayer(player: Player)
	local state = states[player]
	if not state then
		return
	end

	states[player] = nil
	FriendQuery.forget(player)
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

function TeamService.init()
	setUpTeams()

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

-- Cancela o respawn automático de quem morreu, que passa a esperar o "Deploy"
function TeamService.holdRespawn(player: Player)
	local state = states[player]
	if not state or not state.diedAt or state.isSpawning then
		return
	end

	state.isAwaitingDeploy = true
	cancelRespawn(state)
end

-- Diz se um "Deploy" seria aceito agora, sem criar o personagem
function TeamService.checkDeploy(player: Player): Response
	local state = states[player]
	if not state or not state.isAwaitingDeploy or state.isDeployRequested or state.isSpawning then
		return { Success = false, Message = "You can't deploy right now" }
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

	local state = states[player]
	if not table.find(teams, player.Team) then
		state.isDeployRequested = true
		return { Success = true, Message = "Deploying when your team is ready" }
	end

	task.spawn(spawnCharacter, player, state)

	return { Success = true, Message = "Deploying" }
end

function TeamService.switchTeam(player: Player): Response
	local state = states[player]
	local currentIndex = table.find(teams, player.Team)
	if not state or not currentIndex or state.isSpawning then
		return { Success = false, Message = "You can't switch teams right now" }
	end

	local currentTeam = teams[currentIndex]
	local otherTeam = teams[if currentIndex == 1 then 2 else 1]
	if not TeamRulesModule.canSwitch(#currentTeam:GetPlayers(), #otherTeam:GetPlayers()) then
		return { Success = false, Message = "Teams would be unbalanced" }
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
