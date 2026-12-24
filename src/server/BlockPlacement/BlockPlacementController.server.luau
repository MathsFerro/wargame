--!strict
-- Entrada dos Remotes da colocação: valida os argumentos e delega aos services.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local BlockInventoryService = require(script.Parent.BlockInventoryService)
local BlockPlacementService = require(script.Parent.BlockPlacementService)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)

local events = ReplicatedStorage:WaitForChild("Events")
local placeBlock = events:WaitForChild("PlaceBlock") :: RemoteEvent
local blockCountChanged = events:WaitForChild("BlockCountChanged") :: RemoteEvent
local blockPlaced = events:WaitForChild("BlockPlaced") :: RemoteEvent

placeBlock.OnServerEvent:Connect(function(player: Player, cell: unknown, point: unknown)
	if typeof(cell) ~= "Vector3" or typeof(point) ~= "Vector3" then
		return
	end

	if not VectorModule.isFinite(cell) or not VectorModule.isFinite(point) then
		return
	end

	if not BlockGridModule.isCell(cell) then
		return
	end

	local response = BlockPlacementService.place(player, cell, point)
	-- Diagnóstico temporário: o fantasma apareceu, mas o server recusou
	if RunService:IsStudio() and not response.Success then
		print(`[BlockPlacement] refused: {response.Message} | cell {cell}`)
	end
end)

BlockInventoryService.observeCount(function(player, count, limit)
	blockCountChanged:FireClient(player, count, limit)
	BlockPlacementService.setHeldBlockVisible(player, count > 0)
end)

BlockPlacementService.observePlaced(function(position)
	blockPlaced:FireAllClients(position)
end)
