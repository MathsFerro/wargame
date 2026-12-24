--!strict
-- Regra de onde um bloco pode ser colocado. O server decide com ela, e o client a usa para
-- mostrar o fantasma só onde o pedido seria aceito.

local BlockConfig = require(script.Parent.Parent.BlockConfig)
local BlockGridModule = require(script.Parent.BlockGridModule)
local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local BlockSpaceModule = require(script.Parent.BlockSpaceModule)

local SIZE = BlockConfig.BlockSize

export type Request = {
	character: Model,
	head: BasePart,
	cell: Vector3, -- inteira
	point: Vector3, -- ponto mirado, na face ou no chão em que o bloco encosta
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

-- O raio precisa parar no próprio ponto: nada na frente e nada mirado no ar
local function canSee(request: Request): boolean
	raycastParams.FilterDescendantsInstances = { request.character }
	local from = request.head.Position
	local toPoint = request.point - from
	local direction = toPoint + toPoint.Unit * BlockPlacementConfig.AimRayOvershoot
	local result = workspace:Raycast(from, direction, raycastParams)

	return result ~= nil
		and (result.Position - request.point).Magnitude <= BlockPlacementConfig.PointTolerance
		and not BlockSpaceModule.isCharacterPart(result.Instance)
end

-- Retorna o motivo da recusa, ou nil se o bloco puder ser colocado
function BlockPlacementModule.findProblem(request: Request): string?
	local cell = request.cell
	if not isWithinHeight(cell) then
		return "Too high to build"
	end

	if BlockSpaceModule.isNearSpawn(cell) then
		return "Too close to a spawn"
	end

	local isInRange = (request.point - request.head.Position).Magnitude <= request.maxDistance
	if not isInRange or not isPointOnCell(cell, request.point) or not canSee(request) then
		return "Block out of reach"
	end

	if BlockSpaceModule.isOccupied(cell, request.character, request.jumpTolerance or 0) then
		return "Space is occupied"
	end

	if not BlockSpaceModule.isSupported(cell) then
		return "Block needs support"
	end

	return nil
end

return table.freeze(BlockPlacementModule)
