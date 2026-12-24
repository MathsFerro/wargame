--!strict
-- Avisa todos os clients de cada bloco quebrado. O Remote é só do server para o client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructibleBlockService = require(script.Parent.DestructibleBlockService)

local events = ReplicatedStorage:WaitForChild("Events")
local blockBroken = events:WaitForChild("BlockBroken") :: RemoteEvent

DestructibleBlockService.observeBreak(function(brokenBlock)
	blockBroken:FireAllClients(brokenBlock)
end)
