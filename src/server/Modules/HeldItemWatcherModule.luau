--!strict
-- Acompanha a vida de cada jogador e o item na mão dele, com uma só série de conexões para todos os
-- services que dependem disso. Quem observa lê a mão de novo a cada aviso, sem guardar o anterior.

local Players = game:GetService("Players")

export type Observer = {
	-- No começo da vida e sempre que uma Tool entra ou sai da mão
	onChanged: (player: Player, character: Model, humanoid: Humanoid) -> (),
	-- Na morte, na remoção do personagem e na saída do servidor, uma vez por vida
	onEnded: (player: Player) -> (),
}

type Life = { connections: { RBXScriptConnection } }

local observers: { Observer } = {}
local lives: { [Player]: Life } = {}
local playerConnections: { [Player]: { RBXScriptConnection } } = {}
local isStarted = false

local HeldItemWatcherModule = {}

local function endLife(player: Player)
	local life = lives[player]
	if not life then
		return
	end

	lives[player] = nil
	for _, connection in life.connections do
		connection:Disconnect()
	end
	for _, observer in observers do
		observer.onEnded(player)
	end
end

local function startLife(player: Player, character: Model)
	endLife(player)

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter morrido, renascido ou saído durante a espera
	if player.Character ~= character or humanoid.Health <= 0 or not playerConnections[player] then
		return
	end

	local function notify()
		for _, observer in observers do
			observer.onChanged(player, character, humanoid)
		end
	end

	local function onChildChanged(child: Instance)
		if child:IsA("Tool") then
			notify()
		end
	end

	lives[player] = {
		connections = {
			character.ChildAdded:Connect(onChildChanged),
			character.ChildRemoved:Connect(onChildChanged),
			humanoid.Died:Connect(function()
				endLife(player)
			end),
		},
	}
	-- A Tool pode ter chegado antes das conexões
	notify()
end

local function addPlayer(player: Player)
	if playerConnections[player] then
		return
	end

	playerConnections[player] = {
		player.CharacterAdded:Connect(function(character)
			startLife(player, character)
		end),
		player.CharacterRemoving:Connect(function()
			endLife(player)
		end),
	}
	if player.Character then
		task.spawn(startLife, player, player.Character)
	end
end

local function removePlayer(player: Player)
	local connections = playerConnections[player]
	if not connections then
		return
	end

	playerConnections[player] = nil
	for _, connection in connections do
		connection:Disconnect()
	end
	endLife(player)
end

-- Chamar no init do service, antes de haver personagens
function HeldItemWatcherModule.observe(observer: Observer)
	table.insert(observers, observer)
	if isStarted then
		return
	end

	isStarted = true
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)
	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(HeldItemWatcherModule)
