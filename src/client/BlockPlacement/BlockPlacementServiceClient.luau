--!strict
-- Comunicação da colocação com o server. Só envia a intenção; o bloco é criado lá.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local placeBlock = events:WaitForChild("PlaceBlock") :: RemoteEvent
local blockCountChanged = events:WaitForChild("BlockCountChanged") :: RemoteEvent
local blockPlaced = events:WaitForChild("BlockPlaced") :: RemoteEvent

type CountListener = (count: number, limit: number) -> ()

local countListeners: { CountListener } = {}
local lastCount: number? = nil
local lastLimit: number? = nil

-- Uma só conexão, com o último valor guardado: quem ouve depois não perde a primeira quantidade,
-- que o evento entrega apenas a quem já estava conectado
blockCountChanged.OnClientEvent:Connect(function(count: number, limit: number)
	lastCount, lastLimit = count, limit
	for _, listener in countListeners do
		task.spawn(listener, count, limit)
	end
end)

local BlockPlacementServiceClient = {}

function BlockPlacementServiceClient.place(cell: Vector3, point: Vector3)
	placeBlock:FireServer(cell, point)
end

function BlockPlacementServiceClient.onCountChanged(callback: CountListener)
	table.insert(countListeners, callback)
	if lastCount and lastLimit then
		task.spawn(callback, lastCount, lastLimit)
	end
end

function BlockPlacementServiceClient.onBlockPlaced(callback: (position: Vector3) -> ())
	blockPlaced.OnClientEvent:Connect(callback)
end

return table.freeze(BlockPlacementServiceClient)
