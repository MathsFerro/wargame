--!strict
-- Regra de onde uma construção fica e se pode ser feita ali. O server decide com ela, e o client a
-- usa para pintar o fantasma conforme o pedido seria aceito ou não.

local BlockConfig = require(script.Parent.Parent.BlockConfig)
local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local BlockSpaceModule = require(script.Parent.BlockSpaceModule)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionModule = require(script.Parent.ConstructionModule)
local LadderSnapModule = require(script.Parent.LadderSnapModule)
local LeanSpaceModule = require(script.Parent.LeanSpaceModule)
local SceneryModule = require(script.Parent.SceneryModule)

export type Request = {
	character: Model,
	head: BasePart,
	construction: ConstructionConfig.Construction,
	point: Vector3, -- onde fica o pé da peça, ou o ponto mirado na peça em que se encaixa
	yaw: number, -- para onde se olha
	target: BasePart?, -- a construção em que se quer encaixar
	reach: ConstructionModule.SnapReach,
	maxDistance: number, -- da cabeça até o ponto
	-- Só o server usa, pelo atraso de rede
	jumpTolerance: number?,
	drift: Vector3?, -- quanto quem constrói andou há pouco, e pode estar à frente de onde é visto
}

-- Para o pé não ser medido bem na borda, onde o raio pode passar ao lado do apoio
local CORNER_INSET = 0.2
-- Folga do arredondamento na conta do desnível
local HEIGHT_TOLERANCE = 1e-3

-- Do centro do mapa até a barreira do limite. Impede construir além dela, sobre o vazio
local MAP_HALF_SIZE = BlockConfig.Mound.BlockCount * BlockConfig.BlockSize / 2

-- O fundo do chão cavável: dá para construir dentro dos buracos, até a bedrock
local FLOOR_DEPTH = BlockConfig.Floor.Layers * BlockConfig.BlockSize

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Exclude
groundParams.RespectCanCollide = true

local BlockPlacementModule = {}

-- O que há sob um ponto, sem contar personagens
local function castDown(position: Vector3, depth: number): RaycastResult?
	groundParams.FilterDescendantsInstances = {}

	while true do
		local result = workspace:Raycast(position, -Vector3.yAxis * depth, groundParams)
		if not result or not BlockSpaceModule.isCharacterPart(result.Instance) then
			return result
		end

		groundParams:AddToFilter(result.Instance.Parent :: Instance)
	end
end

local function isConstructionUnder(point: Vector3): boolean
	local reach = BlockPlacementConfig.PointTolerance
	local result = castDown(point + Vector3.yAxis * reach, reach * 2)

	return result ~= nil and ConstructionModule.isPiece(result.Instance :: BasePart)
end

-- Em terreno irregular a peça desce até o ponto mais baixo sob ela, para não flutuar, sem passar
-- do quanto pode entrar no chão. Posta em cima de outra construção, não desce. Retorna também se a
-- peça tem limite próprio e o desnível exigiria passar dele
local function findBaseHeight(
	construction: ConstructionConfig.Construction,
	point: Vector3,
	yaw: number
): (number, boolean)
	if isConstructionUnder(point) then
		return point.Y, false
	end

	local size = construction.Size
	local embed = BlockSpaceModule.getMaxEmbed(construction)
	-- A sonda usa o limite comum: com um próprio, menor, ela não veria o desnível
	local probe = BlockSpaceModule.getCommonEmbed(size) * 2
	local frame = ConstructionModule.getCFrame(point, yaw)
	local halfWidth, halfDepth = size.X / 2 - CORNER_INSET, size.Z / 2 - CORNER_INSET
	local lowest, highest = point.Y, point.Y
	local hasGap = false

	for _, x in { -halfWidth, halfWidth } do
		for _, z in { -halfDepth, halfDepth } do
			local above = frame * Vector3.new(x, 0, z) + Vector3.yAxis * probe
			local result = castDown(above, probe * 2)
			hasGap = hasGap or not result
			if result and not ConstructionModule.isPiece(result.Instance :: BasePart) then
				local height = result.Position.Y
				lowest, highest = math.min(lowest, height), math.max(highest, height)
			end
		end
	end

	local isUneven = construction.MaxEmbed ~= nil
		and (hasGap or highest - lowest > embed + HEIGHT_TOLERANCE)

	return math.min(point.Y, math.max(lowest, highest - embed, point.Y - embed)), isUneven
end

-- Sem encaixe, no ponto. Retorna também o motivo, se o chão ali não serve
local function findFreeCFrame(request: Request): (CFrame, string?)
	local size = request.construction.Size
	local point = request.point
	local base, isUneven = findBaseHeight(request.construction, point, request.yaw)
	local cframe =
		ConstructionModule.getCFrame(Vector3.new(point.X, base + size.Y / 2, point.Z), request.yaw)

	return cframe, if isUneven then "Ground is too uneven" else nil
end

-- Onde a peça fica: na face mirada, se ela exigir uma, encaixada na peça mirada, ao lado da vizinha
-- ou, sem encaixe pedido, no ponto. nil se o encaixe ou a face não vale. O motivo pode vir com a
-- posição
local function resolve(request: Request): (CFrame?, string?)
	local construction = request.construction
	if construction.NeedsFace then
		local mount = LadderSnapModule.find(request.head.Position, request.point, construction.Size)

		return mount, if mount then nil else "Aim at a wall or a dirt side"
	end

	local target = request.target
	if not target then
		return findFreeCFrame(request)
	end

	local aimed = ConstructionModule.findAimSnap(
		construction,
		target,
		request.point,
		request.yaw,
		request.reach
	)
	if aimed then
		return aimed, nil
	end

	local free = findFreeCFrame(request)

	local beside = ConstructionModule.findSideSnap(construction, target, free, request.reach)

	return beside, if beside then nil else "Out of reach"
end

-- Basta ver o ponto ou o alto da peça: assim ela pode ser posta do outro lado de uma cobertura baixa
local function isSeenFrom(request: Request, cframe: CFrame, from: Vector3): boolean
	local toPoint = request.point - from
	local shortened = from
		+ toPoint.Unit * math.max(toPoint.Magnitude - BlockPlacementConfig.PointTolerance, 0)

	return SceneryModule.isVisible(from, shortened)
		or SceneryModule.isVisible(
			from,
			cframe.Position + Vector3.yAxis * request.construction.Size.Y / 2
		)
end

local function isInSight(request: Request, cframe: CFrame): boolean
	local from = request.head.Position
	if isSeenFrom(request, cframe, from) then
		return true
	end

	-- Mais à frente, só se dali até aqui o caminho estiver livre, para não ver através de paredes
	local ahead = from + (request.drift or Vector3.zero)

	return SceneryModule.isVisible(from, ahead) and isSeenFrom(request, cframe, ahead)
end

-- Do ponto ao trecho entre onde a cabeça é vista e onde ela pode já estar
local function getDistance(request: Request): number
	local from = request.head.Position
	local drift = request.drift or Vector3.zero
	local length = drift:Dot(drift)
	local alpha = if length > 0
		then math.clamp((request.point - from):Dot(drift) / length, 0, 1)
		else 0

	return (request.point - (from + drift * alpha)).Magnitude
end

-- A ponta pode passar da borda o mesmo que entra em outra peça, para fechar a lateral
local function isOutsideMap(cframe: CFrame, size: Vector3): boolean
	local right, look = cframe.RightVector, cframe.LookVector
	local reachX = (math.abs(right.X) * size.X + math.abs(look.X) * size.Z) / 2
	local reachZ = (math.abs(right.Z) * size.X + math.abs(look.Z) * size.Z) / 2
	local overlap = BlockPlacementConfig.EndOverlap

	return math.abs(cframe.Position.X) + reachX > MAP_HALF_SIZE.X + overlap
		or math.abs(cframe.Position.Z) + reachZ > MAP_HALF_SIZE.Z + overlap
end

local function findSpaceProblem(request: Request, cframe: CFrame): string?
	local construction = request.construction
	local volume = { cframe = cframe, size = construction.Size }
	local bottom = cframe.Position.Y - construction.Size.Y / 2
	local top = cframe.Position.Y + construction.Size.Y / 2

	if top > BlockPlacementConfig.MaxHeight then
		return "Too high to build"
	end
	if bottom < -FLOOR_DEPTH - BlockPlacementConfig.MaxEmbed then
		return "Too deep to build"
	end
	if isOutsideMap(cframe, construction.Size) then
		return "Outside the map"
	end
	if BlockSpaceModule.isNearSpawn(volume) then
		return "Too close to a spawn"
	end
	if BlockSpaceModule.isOverFlag(volume) then
		return "Too close to a flag"
	end

	local isOccupied = BlockSpaceModule.crossesConstruction(volume, construction.IsPassable)
		or BlockSpaceModule.isOccupied(volume, construction, {
			character = request.character,
			jumpTolerance = request.jumpTolerance or 0,
			drift = request.drift or Vector3.zero,
			isIgnored = construction.IgnoresBuilder,
			step = construction.BuilderStep or 0,
		})
	if isOccupied then
		return "Space is occupied"
	end

	return if BlockSpaceModule.isSupported(volume) then nil else "Structure needs support"
end

local function findProblem(request: Request, cframe: CFrame): string?
	local isOutOfReach = getDistance(request) > request.maxDistance
		or not LeanSpaceModule.isHeadClear(request.character, request.head)
		or not isInSight(request, cframe)

	return if isOutOfReach then "Out of reach" else findSpaceProblem(request, cframe)
end

-- Onde a peça fica e o motivo da recusa; sem motivo, o pedido vale. A posição vem mesmo na recusa,
-- para o fantasma, e só falta quando o encaixe pedido ou a face não existe
function BlockPlacementModule.evaluate(request: Request): (CFrame?, string?)
	local cframe, problem = resolve(request)
	if not cframe then
		return nil, problem
	end

	return cframe, problem or findProblem(request, cframe)
end

return table.freeze(BlockPlacementModule)
