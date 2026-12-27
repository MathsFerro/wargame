--!strict
-- Entrada das caixas: tira a de quem troca de time ou sai, e avisa as soltas e as destruídas.
-- A morte do dono não a remove.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeployableBoxService = require(script.Parent.DeployableBoxService)

local events = ReplicatedStorage:WaitForChild("Events")
local boxDeployed = events:WaitForChild("BoxDeployed") :: RemoteEvent
local boxDestroyed = events:WaitForChild("BoxDestroyed") :: RemoteEvent

local teamConnections: { [Player]: RBXScriptConnection } = {}

local function addPlayer(player: Player)
	if teamConnections[player] then
		return
	end

	-- A caixa é do time em que foi solta
	teamConnections[player] = player:GetPropertyChangedSignal("Team"):Connect(function()
		DeployableBoxService.remove(player)
	end)
end

local function removePlayer(player: Player)
	local connection = teamConnections[player]
	if connection then
		connection:Disconnect()
		teamConnections[player] = nil
	end

	DeployableBoxService.remove(player)
end

DeployableBoxService.observeDeploy(function(position: Vector3)
	boxDeployed:FireAllClients(position)
end)

DeployableBoxService.observeDestroy(function(position: Vector3)
	boxDestroyed:FireAllClients(position)
end)

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(removePlayer)
for _, player in Players:GetPlayers() do
	addPlayer(player)
end
