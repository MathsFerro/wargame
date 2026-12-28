--!strict
-- Avisa todos os clients dos blocos quebrados. O Remote é só do server para o client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructibleBlockService = require(script.Parent.DestructibleBlockService)

local events = ReplicatedStorage:WaitForChild("Events")
local blockBroken = events:WaitForChild("BlockBroken") :: RemoteEvent

DestructibleBlockService.observeBreak(function(brokenBlocks)
	blockBroken:FireAllClients(brokenBlocks)
end)
