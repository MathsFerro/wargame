--!strict
-- Entrada da caixa médica: tira a caixa de quem troca de time ou sai, e avisa as curas. A morte
-- do dono não a remove. Avisa também cada caixa solta.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MedKitHealer = require(script.Parent.MedKitHealer)
local MedKitService = require(script.Parent.MedKitService)

local events = ReplicatedStorage:WaitForChild("Events")
local medKitHealed = events:WaitForChild("MedKitHealed") :: RemoteEvent
local medKitDeployed = events:WaitForChild("MedKitDeployed") :: RemoteEvent
local medKitDestroyed = events:WaitForChild("MedKitDestroyed") :: RemoteEvent

local teamConnections: { [Player]: RBXScriptConnection } = {}

local function addPlayer(player: Player)
	if teamConnections[player] then
		return
	end

	-- A caixa é do time em que foi solta
	teamConnections[player] = player:GetPropertyChangedSignal("Team"):Connect(function()
		MedKitService.remove(player)
	end)
end

local function removePlayer(player: Player)
	local connection = teamConnections[player]
	if connection then
		connection:Disconnect()
		teamConnections[player] = nil
	end

	MedKitService.remove(player)
end

MedKitHealer.observeHeal(function(player: Player)
	medKitHealed:FireClient(player)
end)

MedKitService.observeDeploy(function(position: Vector3)
	medKitDeployed:FireAllClients(position)
end)

MedKitService.observeDestroy(function(position: Vector3)
	medKitDestroyed:FireAllClients(position)
end)

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(removePlayer)
for _, player in Players:GetPlayers() do
	addPlayer(player)
end
