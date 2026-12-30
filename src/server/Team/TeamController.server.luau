--!strict
-- Entrada dos Remotes de escolha e troca de time: limita a frequência e delega ao TeamService.
-- A troca não tem argumentos: o server escolhe o time de destino.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TeamService = require(script.Parent.TeamService)

local events = ReplicatedStorage:WaitForChild("Events")
local chooseTeam = events:WaitForChild("ChooseTeam") :: RemoteFunction
local switchTeam = events:WaitForChild("SwitchTeam") :: RemoteFunction

local lastRequestTimes: { [Player]: number } = {}
local lastChoiceTimes: { [Player]: number } = {}

chooseTeam.OnServerInvoke = function(player: Player, teamName: unknown): TeamService.Response
	local now = os.clock()
	local lastChoiceTime = lastChoiceTimes[player]
	if lastChoiceTime and now - lastChoiceTime < TeamConfig.ChooseRequestCooldown then
		return { Success = false, Message = "Please wait before trying again" }
	end

	lastChoiceTimes[player] = now

	if typeof(teamName) ~= "string" then
		return { Success = false, Message = "Invalid team" }
	end

	return TeamService.chooseTeam(player, teamName)
end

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
	lastChoiceTimes[player] = nil
end)
