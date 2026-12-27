--!strict
-- Comunicação da colocação com o server. Só envia a intenção; o bloco é criado lá.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local placeBlock = events:WaitForChild("PlaceBlock") :: RemoteEvent
local blockCountChanged = events:WaitForChild("BlockCountChanged") :: RemoteEvent
local blockPlaced = events:WaitForChild("BlockPlaced") :: RemoteEvent

-- isReset marca o estoque do nascimento (ou o já conhecido), que não é ganho nem gasto
type CountListener = (count: number, limit: number, isReset: boolean) -> ()

local countListeners: { CountListener } = {}
local lastCount: number? = nil
local lastLimit: number? = nil

-- Uma só conexão, com o último valor guardado: quem ouve depois não perde a primeira quantidade,
-- que o evento entrega apenas a quem já estava conectado
blockCountChanged.OnClientEvent:Connect(function(count: number, limit: number, isReset: boolean)
	lastCount, lastLimit = count, limit
	for _, listener in countListeners do
		task.spawn(listener, count, limit, isReset)
	end
end)

local BlockPlacementServiceClient = {}

function BlockPlacementServiceClient.place(
	constructionId: string,
	cell: Vector3,
	point: Vector3,
	facing: number
)
	placeBlock:FireServer(constructionId, cell, point, facing)
end

function BlockPlacementServiceClient.onCountChanged(callback: CountListener)
	table.insert(countListeners, callback)
	if lastCount and lastLimit then
		task.spawn(callback, lastCount, lastLimit, true)
	end
end

function BlockPlacementServiceClient.onBlockPlaced(callback: (position: Vector3) -> ())
	blockPlaced.OnClientEvent:Connect(callback)
end

return table.freeze(BlockPlacementServiceClient)
