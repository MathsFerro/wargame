--!strict
-- Ajusta o avatar de quem nasce: os CharacterMesh mudam o formato do corpo R6, então saem.
-- Cor de pele, roupas e acessórios ficam como são.

local Players = game:GetService("Players")

local meshConnections: { [Player]: RBXScriptConnection } = {}
local characterConnections: { [Player]: RBXScriptConnection } = {}

local AppearanceService = {}

-- Adiado porque não se pode tirar do pai uma instância que ainda está entrando nele
local function removeBodyMesh(instance: Instance)
	if instance:IsA("CharacterMesh") then
		task.defer(instance.Destroy, instance)
	end
end

local function stopWatchingCharacter(player: Player)
	local connection = meshConnections[player]
	if connection then
		connection:Disconnect()
		meshConnections[player] = nil
	end
end

local function watchCharacter(player: Player, character: Model)
	stopWatchingCharacter(player)

	-- A aparência pode terminar de carregar depois do CharacterAdded
	meshConnections[player] = character.ChildAdded:Connect(removeBodyMesh)
	for _, child in character:GetChildren() do
		removeBodyMesh(child)
	end
end

local function addPlayer(player: Player)
	if characterConnections[player] then
		return
	end

	characterConnections[player] = player.CharacterAdded:Connect(function(character)
		watchCharacter(player, character)
	end)

	if player.Character then
		watchCharacter(player, player.Character)
	end
end

local function removePlayer(player: Player)
	stopWatchingCharacter(player)

	local connection = characterConnections[player]
	if connection then
		connection:Disconnect()
		characterConnections[player] = nil
	end
end

function AppearanceService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(AppearanceService)
