--!strict
-- Avisa a todos cada golpe aceito em uma pilha ou Caixa de Terra, para os pedacinhos e o som.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DirtPileService = require(script.Parent.DirtPileService)

local events = ReplicatedStorage:WaitForChild("Events")
local dirtPileDug = events:WaitForChild("DirtPileDug") :: UnreliableRemoteEvent

DirtPileService.observeDug(function(point)
	dirtPileDug:FireAllClients(point)
end)
