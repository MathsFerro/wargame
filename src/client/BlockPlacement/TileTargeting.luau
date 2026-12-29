--!strict
-- Mira das peças do grid de quadrados, como no Fortnite: a peça vai para o quadrado que a mira
-- atravessa, mesmo sem nada no ponto mirado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementModule = require(ReplicatedStorage.Shared.Modules.BlockPlacementModule)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)

export type Target = {
	cell: Vector3, -- a âncora
	point: Vector3,
	facing: number,
}

export type Search = {
	head: BasePart,
	construction: ConstructionConfig.Construction,
	facing: number,
	start: Vector3,
	direction: Vector3,
	length: number, -- até onde a mira vai: o que foi atingido ou o alcance
	hit: RaycastResult?, -- o que está no centro da tela
	stackHit: RaycastResult?, -- o mesmo, ou a construção em que se pisa
	isValid: (target: Target) -> boolean,
}

local TileTargeting = {}

-- A peça sobre a linha fica na frente de quem constrói, nunca nas costas
local function isAhead(search: Search, anchor: Vector3): boolean
	if not search.construction.IsOnGridLine then
		return true
	end

	local cframe = ConstructionModule.getCFrame(search.construction, anchor, search.facing)
	local forward = ConstructionModule.getForward(search.facing)

	return (cframe.Position - search.head.Position):Dot(forward) > 0
end

local function findStack(search: Search): Target?
	local hit = search.stackHit
	if not hit then
		return nil
	end

	local snap, facing =
		ConstructionModule.findSnap(search.construction, search.facing, hit.Instance)
	if not snap then
		return nil
	end

	local target = { cell = snap, point = hit.Position, facing = facing }

	return if search.isValid(target) then target else nil
end

local function isSameTile(cell: Vector3, other: Vector3, facing: number): boolean
	local first = ConstructionModule.getTileAnchor(cell, facing)
	local second = ConstructionModule.getTileAnchor(other, facing)

	return first.X == second.X and first.Z == second.Z
end

-- Os quadrados que a mira atravessa fora do de quem constrói, do mais perto ao mais longe. Numa
-- peça com mais de uma célula de altura, a base mais baixa vem primeiro
local function collectAlongAim(search: Search): { Target }
	local targets: { Target } = {}
	local seen: { [Vector3]: boolean } = {}
	local ownCell = BlockGridModule.toCell(search.head.Position)
	local height = search.construction.Footprint.Y

	for distance = 0, search.length, BlockPlacementConfig.TileSampleStep do
		local point = search.start + search.direction * distance
		local cell = BlockGridModule.toCell(point)
		if isSameTile(cell, ownCell, search.facing) then
			continue
		end

		local anchor = ConstructionModule.getTileAnchor(cell, search.facing)
		for drop = height - 1, 0, -1 do
			local candidate = anchor - Vector3.yAxis * drop
			if not seen[candidate] and isAhead(search, candidate) then
				seen[candidate] = true
				table.insert(targets, { cell = candidate, point = point, facing = search.facing })
			end
		end
	end

	return targets
end

-- O quadrado da superfície mirada. Olhando para o chão do próprio quadrado, a peça sobre a linha
-- vai para a borda da frente
local function findOnSurface(search: Search): Target?
	local hit = search.hit
	if not hit then
		return nil
	end

	local aimed = BlockGridModule.toCell(hit.Position + hit.Normal * BlockPlacementConfig.FaceNudge)
	local anchor = ConstructionModule.getTileAnchor(aimed, search.facing)
	if not isAhead(search, anchor) then
		anchor += ConstructionModule.getForward(search.facing) * ConstructionConfig.TileCells
	end
	local target = { cell = anchor, point = hit.Position, facing = search.facing }

	return if search.isValid(target) then target else nil
end

local function findBeside(search: Search, targets: { Target }): Target?
	for _, target in targets do
		local isBeside =
			BlockPlacementModule.touchesNeighbor(search.construction, target.cell, target.facing)
		if isBeside and search.isValid(target) then
			return target
		end
	end

	return nil
end

local function findFree(search: Search, targets: { Target }): Target?
	for _, target in targets do
		if search.isValid(target) then
			return target
		end
	end

	return nil
end

-- Em ordem de preferência: o encaixe na peça mirada, o quadrado ao lado de uma construção, o da
-- superfície mirada e o primeiro livre no caminho da mira
function TileTargeting.find(search: Search): Target?
	local stack = findStack(search)
	if stack then
		return stack
	end

	local alongAim = collectAlongAim(search)

	return findBeside(search, alongAim) or findOnSurface(search) or findFree(search, alongAim)
end

return table.freeze(TileTargeting)
