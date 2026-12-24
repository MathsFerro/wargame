--!strict
-- Atribui o time de cada jogador e controla o spawn, o respawn e a troca.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local FriendQuery = require(script.Parent.FriendQuery)
local TeamAppearance = require(script.Parent.TeamAppearance)
local TeamAssigner = require(script.Parent.TeamAssigner)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TeamRulesModule = require(ReplicatedStorage.Shared.Modules.TeamRulesModule)

export type Response = { Success: boolean, Message: string }

type PlayerState = {
	appearanceConnection: RBXScriptConnection?,
	characterConnection: RBXScriptConnection?,
	lifeConnections: { RBXScriptConnection },
	respawnThread: thread?,
	isSpawning: boolean,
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

	state.isSpawning = true
	local isOk, message = pcall(player.LoadCharacterAsync, player)
	state.isSpawning = false

	if not isOk and states[player] == state then
		warn(`[Team] falha ao criar o personagem: {message}`)
		scheduleRespawn(player, state)
	end
end

function scheduleRespawn(player: Player, state: PlayerState)
	if state.respawnThread then
		return
	end

	state.respawnThread = task.delay(TeamConfig.RespawnDelay, function()
		-- Liberada antes, para o novo personagem não cancelar a própria thread
		state.respawnThread = nil
		spawnCharacter(player, state)
	end)
end

local function onCharacterAdded(player: Player, state: PlayerState, character: Model)
	disconnectLife(state)
	cancelRespawn(state)
	-- Com StreamingEnabled, a câmera de morte precisa de um eliminador distante no client
	character.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- O jogador pode ter saído ou renascido durante a espera
	if states[player] ~= state or player.Character ~= character then
		return
	end

	table.insert(
		state.lifeConnections,
		humanoid.Died:Connect(function()
			scheduleRespawn(player, state)
		end)
	)
	-- Cobre o corpo destruído sem morte, como em uma queda do mapa
	table.insert(
		state.lifeConnections,
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(workspace) then
				scheduleRespawn(player, state)
			end
		end)
	)

	if humanoid.Health <= 0 then
		scheduleRespawn(player, state)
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
	spawnCharacter(player, state)
end

local function addPlayer(player: Player)
	if states[player] then
		return
	end

	local state: PlayerState = { lifeConnections = {}, isSpawning = false }
	states[player] = state

	state.characterConnection = player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, state, character)
	end)
	state.appearanceConnection = player.CharacterAppearanceLoaded:Connect(function(character)
		local team = player.Team
		if team then
			TeamAppearance.apply(character, team.TeamColor.Color)
		end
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
	if state.appearanceConnection then
		state.appearanceConnection:Disconnect()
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

-- Quem ataca abre mão da proteção ao nascer
function TeamService.endSpawnProtection(character: Model)
	for _, child in character:GetChildren() do
		if child:IsA("ForceField") then
			child:Destroy()
		end
	end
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

	-- Zerar a vida não passa pela arma, então não conta kill. Quem já morreu só renasce na base nova
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid and humanoid.Health > 0 then
		humanoid.Health = 0
	end

	return { Success = true, Message = "Team switched" }
end

return table.freeze(TeamService)
