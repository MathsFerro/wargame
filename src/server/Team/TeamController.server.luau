--!strict
-- Entrada do Remote de troca de time: limita a frequência e delega ao TeamService.
-- O pedido não tem argumentos: o server escolhe o time de destino.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TeamService = require(script.Parent.TeamService)

local events = ReplicatedStorage:WaitForChild("Events")
local switchTeam = events:WaitForChild("SwitchTeam") :: RemoteFunction

local lastRequestTimes: { [Player]: number } = {}

switchTeam.OnServerInvoke = function(player: Player): TeamService.Response
	local now = os.clock()
	local lastRequestTime = lastRequestTimes[player]
	if lastRequestTime and now - lastRequestTime < TeamConfig.SwitchRequestCooldown then
		return { Success = false, Message = "Please wait before trying again" }
	end

	lastRequestTimes[player] = now

	return TeamService.switchTeam(player)
end

Players.PlayerRemoving:Connect(function(player)
	lastRequestTimes[player] = nil
end)
