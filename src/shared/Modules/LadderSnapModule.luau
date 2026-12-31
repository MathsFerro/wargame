--!strict
-- Onde a escada se encosta: na face vertical mirada, de uma construção, da terra ou do cenário, ou em
-- cima de outra escada. A face é procurada aqui, e não recebida: o server e o fantasma fazem a mesma
-- conta.

local BlockConfig = require(script.Parent.Parent.BlockConfig)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionModule = require(script.Parent.ConstructionModule)
local LadderConfig = require(script.Parent.Parent.LadderConfig)
local SceneryModule = require(script.Parent.SceneryModule)
local VolumeModule = require(script.Parent.VolumeModule)

type Volume = VolumeModule.Volume

type Face = {
	part: BasePart,
	point: Vector3,
	normal: Vector3, -- na horizontal
}

-- O raio começa pouco antes do ponto e passa outro tanto dele
local RAY_LEAD = 0.5
-- Da ponta de uma parede até a chapa, que fica para dentro do volume
local END_MARGIN = 0.3
-- Folgas para reconhecer uma escada na mesma face
local COLUMN_DEPTH_TOLERANCE = 0.2
local COLUMN_MIN_ALIGNMENT = 0.99
local CLEARANCE_TOLERANCE = 0.01
-- A área jogável vai do centro do mapa até os muros do limite
local MAP_HALF_SIZE = BlockConfig.Mound.BlockCount * BlockConfig.BlockSize / 2

local LadderSnapModule = {}

local function getSide(amount: number): number
	return if amount < 0 then -1 else 1
end

local function findFace(from: Vector3, point: Vector3): Face?
	local toPoint = point - from
	if toPoint.Magnitude <= RAY_LEAD then
		return nil
	end

	local lead = toPoint.Unit * RAY_LEAD
	local result = SceneryModule.castRay(point - lead, lead * 2)
	if not result or math.abs(result.Normal.Y) > LadderConfig.MaxFaceTilt then
		return nil
	end

	return {
		part = result.Instance :: BasePart,
		point = result.Position,
		normal = Vector3.new(result.Normal.X, 0, result.Normal.Z).Unit,
	}
end

-- Encostada em uma face do volume, com o +Z da escada para fora. outward é um dos eixos horizontais
-- do volume, along desliza na largura da face e height é a altura do centro
local function attach(
	volume: Volume,
	size: Vector3,
	outward: Vector3,
	along: number,
	height: number
): CFrame
	local reach = math.abs(outward:Dot(volume.size)) / 2 + size.Z / 2
	local tangent = if outward.X ~= 0 then Vector3.zAxis else Vector3.xAxis
	local center = outward * reach + tangent * along + Vector3.yAxis * height

	return CFrame.lookAlong(volume.cframe * center, -volume.cframe:VectorToWorldSpace(outward))
end

-- Do meio da face ao centro da escada, sem passar das pontas
local function slide(length: number, size: Vector3, offset: number): number
	local limit = (length - size.X) / 2

	return math.clamp(offset, -limit, limit)
end

-- Na frente ou atrás de uma parede, na mesma base. O lado é o de quem mira: a borda interna de um vão
-- não vira a escada
local function mountOnSide(
	volume: Volume,
	clearance: number,
	face: Face,
	from: Vector3,
	size: Vector3
): CFrame?
	local offset = volume.cframe:PointToObjectSpace(face.point)
	local normal = volume.cframe:VectorToObjectSpace(face.normal)
	local isFacingEnd = math.abs(normal.X) > math.abs(normal.Z)
	if isFacingEnd and math.abs(offset.X) > volume.size.X / 2 - END_MARGIN then
		return nil
	end

	local along = slide(volume.size.X, size, offset.X)
	if math.abs(along) < clearance then
		along = getSide(along) * clearance
	end
	local outward = Vector3.zAxis * getSide(volume.cframe:PointToObjectSpace(from).Z)

	return attach(volume, size, outward, along, (size.Y - volume.size.Y) / 2)
end

-- Na borda de um chão, com o topo rente ao dele
local function mountOnEdge(volume: Volume, face: Face, size: Vector3): CFrame
	local offset = volume.cframe:PointToObjectSpace(face.point)
	local normal = volume.cframe:VectorToObjectSpace(face.normal)
	local height = (volume.size.Y - size.Y) / 2
	if math.abs(normal.X) > math.abs(normal.Z) then
		local along = slide(volume.size.Z, size, offset.Z)

		return attach(volume, size, Vector3.xAxis * getSide(normal.X), along, height)
	end

	local along = slide(volume.size.X, size, offset.X)

	return attach(volume, size, Vector3.zAxis * getSide(normal.Z), along, height)
end

-- Não há outra forma de reconhecer os muros: o que está junto do limite não aceita escada
local function isAtMapLimit(point: Vector3): boolean
	local margin = LadderConfig.MapLimitMargin

	return math.abs(point.X) >= MAP_HALF_SIZE.X - margin
		or math.abs(point.Z) >= MAP_HALF_SIZE.Z - margin
end

-- Na terra e no cenário: com o pé no chão ou, se ele estiver longe, na altura mirada
local function mountOnScenery(face: Face, size: Vector3): CFrame?
	if isAtMapLimit(face.point) then
		return nil
	end

	local foot = face.point + face.normal * size.Z / 2
	local ground = SceneryModule.castRay(foot, -Vector3.yAxis * size.Y)
	local base = if ground then ground.Position else foot

	return CFrame.lookAlong(base + Vector3.yAxis * size.Y / 2, -face.normal)
end

-- Uma escada na mesma face, na altura do ponto ou logo abaixo dele: a nova continua dela. Necessário
-- também porque a mira passa entre os degraus e acerta a parede atrás
local function findColumn(mount: CFrame, point: Vector3, size: Vector3): CFrame?
	local center = Vector3.new(mount.X, point.Y - size.Y / 2, mount.Z)
	local search = Vector3.new(size.X, size.Y, size.Z) * 2

	local best: Volume? = nil
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(center) * mount.Rotation, search) do
		local root = ConstructionModule.findRoot(part)
		local construction = ConstructionModule.find(root)
		local volume = ConstructionModule.findVolume(root)
		if not construction or not construction.NeedsFace or not volume then
			continue
		end

		local offset = volume.cframe:PointToObjectSpace(mount.Position)
		local isSameFace = volume.cframe.LookVector:Dot(mount.LookVector) >= COLUMN_MIN_ALIGNMENT
			and math.abs(offset.Z) <= COLUMN_DEPTH_TOLERANCE
			and math.abs(offset.X) < size.X
		local rise = point.Y - volume.cframe.Y
		local isBelow = rise >= -volume.size.Y / 2 and rise < volume.size.Y / 2 + size.Y
		if isSameFace and isBelow and (not best or volume.cframe.Y > best.cframe.Y) then
			best = volume
		end
	end

	return if best then best.cframe * CFrame.new(0, size.Y, 0) else nil
end

local function mountOnConstruction(
	root: BasePart,
	construction: ConstructionConfig.Construction,
	face: Face,
	from: Vector3,
	size: Vector3
): CFrame?
	local volume = ConstructionModule.findVolume(root)
	if not volume then
		return nil
	end
	if construction.NeedsFace then
		return volume.cframe * CFrame.new(0, size.Y, 0)
	end

	local clearance = construction.LadderClearance or 0
	local mount: CFrame? = nil
	if construction.LadderMount == "Sides" then
		mount = mountOnSide(volume, clearance, face, from, size)
	elseif construction.LadderMount == "Edges" then
		mount = mountOnEdge(volume, face, size)
	end
	if not mount then
		return nil
	end

	local column = findColumn(mount, face.point, size)
	local isClear = column ~= nil
		and math.abs(volume.cframe:PointToObjectSpace(column.Position).X)
			>= clearance - CLEARANCE_TOLERANCE

	-- Continuar a de baixo não pode tapar o vão
	return if isClear then column else mount
end

-- O centro da escada de tamanho size para quem mira point a partir de from (a cabeça). nil sem uma
-- face que a aceite
function LadderSnapModule.find(from: Vector3, point: Vector3, size: Vector3): CFrame?
	local face = findFace(from, point)
	if not face then
		return nil
	end

	local root = ConstructionModule.findRoot(face.part)
	local construction = ConstructionModule.find(root)
	if construction then
		return mountOnConstruction(root, construction, face, from, size)
	end

	local mount = mountOnScenery(face, size)

	return if mount then findColumn(mount, face.point, size) or mount else nil
end

return table.freeze(LadderSnapModule)
