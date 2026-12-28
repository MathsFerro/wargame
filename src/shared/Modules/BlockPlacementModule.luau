--!strict
-- Regra de onde um bloco pode ser colocado. O server decide com ela, e o client a usa para
-- mostrar o fantasma só onde o pedido seria aceito.

local BlockConfig = require(script.Parent.Parent.BlockConfig)
local BlockGridModule = require(script.Parent.BlockGridModule)
local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local BlockSpaceModule = require(script.Parent.BlockSpaceModule)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionModule = require(script.Parent.ConstructionModule)

local SIZE = BlockConfig.BlockSize

export type Request = {
	character: Model,
	head: BasePart,
	cell: Vector3, -- inteira; a âncora da construção
	construction: ConstructionConfig.Construction,
	facing: number,
	point: Vector3, -- ponto mirado: no chão, em um bloco ou na peça em que se encaixa
	maxDistance: number, -- da cabeça até o ponto
	jumpTolerance: number?, -- só o server usa, pelo atraso de rede
}

-- RespectCanCollide atravessa acessórios
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local BlockPlacementModule = {}

local function isWithinHeight(cell: Vector3): boolean
	return cell.Y >= 0 and (cell.Y + 1) * SIZE <= BlockPlacementConfig.MaxHeight
end

-- Sem isto, mirar em um ponto próximo permitiria escolher uma célula distante
local function isPointOnCell(cell: Vector3, point: Vector3): boolean
	local offset = (point - BlockGridModule.toPosition(cell)):Abs()
	local limit = SIZE / 2 + BlockPlacementConfig.PointTolerance

	return offset.X <= limit and offset.Y <= limit and offset.Z <= limit
end

-- O que há no ponto mirado. O raio precisa parar nele: nada na frente e nada mirado no ar
local function findAimed(request: Request): BasePart?
	raycastParams.FilterDescendantsInstances = { request.character }
	local from = request.head.Position
	local toPoint = request.point - from
	local direction = toPoint + toPoint.Unit * BlockPlacementConfig.AimRayOvershoot
	local result = workspace:Raycast(from, direction, raycastParams)
	if
		not result
		or (result.Position - request.point).Magnitude > BlockPlacementConfig.PointTolerance
		or BlockSpaceModule.isCharacterPart(result.Instance)
	then
		return nil
	end

	return result.Instance
end

-- A célula precisa ser a do encaixe na peça mirada, ou o ponto estar na fileira da frente
local function isAimedCell(request: Request, aimed: BasePart): boolean
	local snap, facing = ConstructionModule.findSnap(request.construction, request.facing, aimed)
	if snap == request.cell and facing == request.facing then
		return true
	end

	for _, side in ConstructionModule.getSideOffsets(request.construction, request.facing) do
		if isPointOnCell(request.cell + side, request.point) then
			return true
		end
	end

	return false
end

local function findCellProblem(request: Request): string?
	local isSupported = false
	local ignoresBuilder = request.construction.IgnoresBuilder
	local cells = ConstructionModule.getCells(request.construction, request.cell, request.facing)
	for _, cell in cells do
		if not isWithinHeight(cell) then
			return "Too high to build"
		end

		if BlockSpaceModule.isNearSpawn(cell) then
			return "Too close to a spawn"
		end

		local tolerance = request.jumpTolerance or 0
		if BlockSpaceModule.isOccupied(cell, request.character, tolerance, ignoresBuilder) then
			return "Space is occupied"
		end

		-- Basta uma parte apoiada
		isSupported = isSupported
			or BlockSpaceModule.isSupported(cell)
			or BlockSpaceModule.touchesConstructionBelow(cell)
	end

	return if isSupported then nil else "Block needs support"
end

-- A peça sobre a linha não ocupa células: elas só dizem onde ela está
local function findLineProblem(request: Request): string?
	local construction, facing = request.construction, request.facing
	local cells = ConstructionModule.getCells(construction, request.cell, facing)
	local cframe = ConstructionModule.getCFrame(construction, request.cell, facing)
	local size = construction.Footprint * SIZE
	local isSupported = BlockSpaceModule.isLineSupported(cframe, size)

	for _, cell in cells do
		if not isWithinHeight(cell) then
			return "Too high to build"
		end

		if BlockSpaceModule.isNearSpawn(cell) then
			return "Too close to a spawn"
		end

		-- A célula do outro lado da linha
		local neighbor = cell - ConstructionModule.getForward(facing)
		if BlockSpaceModule.isBuried(cell, neighbor) then
			return "Space is occupied"
		end

		isSupported = isSupported
			or BlockSpaceModule.isSupported(cell)
			or BlockSpaceModule.isSupported(neighbor)
	end

	if BlockSpaceModule.isLineOccupied(cframe, size, construction.Thickness :: number) then
		return "Space is occupied"
	end

	return if isSupported then nil else "Block needs support"
end

-- Retorna o motivo da recusa, ou nil se der para construir
function BlockPlacementModule.findProblem(request: Request): string?
	local isInRange = (request.point - request.head.Position).Magnitude <= request.maxDistance
	local aimed = if isInRange then findAimed(request) else nil
	if not aimed or not isAimedCell(request, aimed) then
		return "Block out of reach"
	end

	if request.construction.IsOnGridLine then
		return findLineProblem(request)
	end

	return findCellProblem(request)
end

return table.freeze(BlockPlacementModule)
