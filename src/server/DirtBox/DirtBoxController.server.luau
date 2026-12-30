--!strict
-- Avisa a todos cada golpe aceito em uma Caixa de Terra, para os pedacinhos e o som.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DirtBoxService = require(script.Parent.DirtBoxService)

local events = ReplicatedStorage:WaitForChild("Events")
local dirtBoxDug = events:WaitForChild("DirtBoxDug") :: UnreliableRemoteEvent

DirtBoxService.observeDug(function(point)
	dirtBoxDug:FireAllClients(point)
end)
