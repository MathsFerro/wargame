--!strict
-- Envia à vítima quem a eliminou. O Remote é só de ida: nada vem do client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeathCamService = require(script.Parent.DeathCamService)

local events = ReplicatedStorage:WaitForChild("Events")
local playerEliminated = events:WaitForChild("PlayerEliminated") :: RemoteEvent

DeathCamService.observeEliminations(function(victim, killer)
	playerEliminated:FireClient(victim, killer)
end)
