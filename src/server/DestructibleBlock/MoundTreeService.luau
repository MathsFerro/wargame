--!strict
-- As árvores das colinas quebram quando perdem o bloco em que o tronco se apoia. Voltam com a terra
-- do mapa, no fim da partida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local DestructibleBlockService = require(script.Parent.DestructibleBlockService)

local MOUND = BlockConfig.Mound
local BLOCK_RISE = Vector3.yAxis * BlockConfig.BlockSize
-- Bem menor que um bloco, para não alcançar o tronco vizinho
local PROBE_SIZE = Vector3.one

-- Só o tronco entra em consultas: a copa é apenas visual
local trunkParams = OverlapParams.new()
trunkParams.FilterType = Enum.RaycastFilterType.Include

local MoundTreeService = {}

local function findTrees(): Instance?
	local mound = Workspace:FindFirstChild(MOUND.ModelName)

	return if mound then mound:FindFirstChild(MOUND.TreesName) else nil
end

local function breakTreeOn(block: BasePart)
	if BlockHealthModule.isConstruction(block) then
		return
	end

	local trees = findTrees()
	if not trees then
		return
	end

	trunkParams.FilterDescendantsInstances = { trees }
	local above = block.CFrame + BLOCK_RISE
	local trunk = Workspace:GetPartBoundsInBox(above, PROBE_SIZE, trunkParams)[1]
	local tree = if trunk then trunk:FindFirstAncestorOfClass("Model") else nil
	if tree then
		DestructibleBlockService.breakScenery(tree)
	end
end

function MoundTreeService.init()
	DestructibleBlockService.observeDestroyed(breakTreeOn)
end

return table.freeze(MoundTreeService)
