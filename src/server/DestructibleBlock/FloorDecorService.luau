--!strict
-- A decoração rasteira (tufos, flores, pedras e árvores soltas) some quando cavam o bloco do chão
-- embaixo dela, e volta no fim da partida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local DestructibleBlockService = require(script.Parent.DestructibleBlockService)
local MapConfig = require(ReplicatedStorage.Shared.MapConfig)

type Removed = { item: Instance, parent: Instance }

-- O que está sobre cada bloco do chão, pela célula dele, no mapa indexado
local itemsByCell: { [Vector3]: { Instance } } = {}
local indexedMap: Instance? = nil
local removed: { Removed } = {}

local FloorDecorService = {}

-- A peça mais baixa é a que toca o chão
local function findBasePart(item: Instance): BasePart?
	if item:IsA("BasePart") then
		return item
	end

	local lowest: BasePart? = nil
	for _, part in item:GetDescendants() do
		if part:IsA("BasePart") and (not lowest or part.Position.Y < lowest.Position.Y) then
			lowest = part
		end
	end

	return lowest
end

local function index(map: Instance)
	indexedMap = map
	itemsByCell = {}
	removed = {}

	local decoration = map:FindFirstChild(BlockConfig.Floor.DecorationName)
	for _, folder in if decoration then decoration:GetChildren() else {} do
		for _, item in folder:GetChildren() do
			local base = findBasePart(item)
			if not base then
				continue
			end

			local column = BlockGridModule.toCell(base.Position)
			local cell = Vector3.new(column.X, BlockConfig.Floor.TopCell, column.Z)
			local items = itemsByCell[cell] or {}
			table.insert(items, item)
			itemsByCell[cell] = items
		end
	end
end

local function onBlockDestroyed(block: BasePart)
	if BlockHealthModule.isConstruction(block) then
		return
	end

	local cell = BlockGridModule.toCell(block.Position)
	local map = Workspace:FindFirstChild(MapConfig.FolderName)
	if cell.Y ~= BlockConfig.Floor.TopCell or not map then
		return
	end

	if map ~= indexedMap then
		index(map)
	end
	local items = itemsByCell[cell]
	if not items then
		return
	end

	itemsByCell[cell] = nil
	for _, item in items do
		-- Tufos e flores só somem; uma árvore inteira sumindo sem efeito pareceria um defeito
		if item:IsA("Model") and item:FindFirstChild("Trunk") then
			DestructibleBlockService.reportSceneryBreak(item)
		end
		table.insert(removed, { item = item, parent = item.Parent :: Instance })
		item.Parent = nil
	end
end

-- Devolve o que sumiu. Com o mapa trocado, não há o que devolver
function FloorDecorService.restore()
	for _, entry in removed do
		entry.item.Parent = entry.parent
	end
	removed = {}
	indexedMap = nil
end

function FloorDecorService.init()
	DestructibleBlockService.observeDestroyed(onBlockDestroyed)
end

return table.freeze(FloorDecorService)
