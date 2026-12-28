--!strict
-- Comunicação dos blocos destrutíveis com o server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)

local events = ReplicatedStorage:WaitForChild("Events")
local blockBroken = events:WaitForChild("BlockBroken") :: RemoteEvent

local DestructibleBlockServiceClient = {}

function DestructibleBlockServiceClient.onBlocksBroken(callback: (
	brokenBlocks: { BlockConfig.BrokenBlock }
) -> ())
	blockBroken.OnClientEvent:Connect(callback)
end

return table.freeze(DestructibleBlockServiceClient)
