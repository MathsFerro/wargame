--!strict
-- Avisa o jogador de cada XP de apoio ou de tempo jogado. O Remote é só de ida: nada vem do client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProgressionService = require(script.Parent.ProgressionService)

local events = ReplicatedStorage:WaitForChild("Events")
local supportXpGained = events:WaitForChild("SupportXpGained") :: RemoteEvent

ProgressionService.observeSupport(function(owner, source, xp)
	supportXpGained:FireClient(owner, source, xp)
end)
