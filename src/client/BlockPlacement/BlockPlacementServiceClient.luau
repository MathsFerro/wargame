--!strict
-- Comunicação da colocação com o server. Só envia a intenção; o bloco é criado lá.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local placeBlock = events:WaitForChild("PlaceBlock") :: RemoteEvent
local blockCountChanged = events:WaitForChild("BlockCountChanged") :: RemoteEvent
local blockPlaced = events:WaitForChild("BlockPlaced") :: RemoteEvent

local BlockPlacementServiceClient = {}

function BlockPlacementServiceClient.place(cell: Vector3, point: Vector3)
	placeBlock:FireServer(cell, point)
end

function BlockPlacementServiceClient.onCountChanged(callback: (count: number, limit: number) -> ())
	blockCountChanged.OnClientEvent:Connect(callback)
end

function BlockPlacementServiceClient.onBlockPlaced(callback: (position: Vector3) -> ())
	blockPlaced.OnClientEvent:Connect(callback)
end

return table.freeze(BlockPlacementServiceClient)
