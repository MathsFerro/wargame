--!strict
-- Entrada dos Remotes da colocação: valida os argumentos e delega aos services.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockInventoryService = require(script.Parent.BlockInventoryService)
local BlockPlacementService = require(script.Parent.BlockPlacementService)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)

local events = ReplicatedStorage:WaitForChild("Events")
local placeBlock = events:WaitForChild("PlaceBlock") :: RemoteEvent
local blockCountChanged = events:WaitForChild("BlockCountChanged") :: RemoteEvent
local blockPlaced = events:WaitForChild("BlockPlaced") :: RemoteEvent

-- O giro chega de atan2, entre -pi e pi
local MAXIMUM_YAW = math.pi + 1e-3

placeBlock.OnServerEvent:Connect(
	function(player: Player, constructionId: unknown, point: unknown, yaw: unknown, snap: unknown)
		if typeof(constructionId) ~= "string" then
			return
		end

		local construction = ConstructionConfig.Catalog[constructionId]
		if not construction then
			return
		end

		if typeof(point) ~= "Vector3" or not VectorModule.isFinite(point) then
			return
		end

		-- A comparação com NaN é sempre falsa
		if typeof(yaw) ~= "number" or not (math.abs(yaw) <= MAXIMUM_YAW) then
			return
		end

		local target: BasePart? = nil
		if snap ~= nil then
			if typeof(snap) ~= "Instance" or not snap:IsA("BasePart") then
				return
			end
			if not snap:IsDescendantOf(workspace) or not snap:HasTag(ConstructionConfig.Tag) then
				return
			end
			target = snap
		end

		BlockPlacementService.place(player, {
			construction = construction,
			point = point,
			yaw = yaw,
			target = target,
		})
	end
)

BlockInventoryService.observeCount(function(player, count, limit, isReset)
	blockCountChanged:FireClient(player, count, limit, isReset)
end)

BlockPlacementService.observePlaced(function(position)
	blockPlaced:FireAllClients(position)
end)
