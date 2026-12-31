--!strict
-- Encaixes do chão: de onde ele sai em uma parede, rampa ou outro chão, e como uma parede fica em pé
-- na borda dele. Só geometria: quem chama já sabe qual peça foi mirada. O server e o fantasma fazem
-- a mesma conta.

local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local VolumeModule = require(script.Parent.VolumeModule)

type Volume = VolumeModule.Volume

export type Aim = {
	point: Vector3, -- na superfície da peça mirada
	yaw: number, -- para onde se olha
}

-- A linha de onde o chão sai, na altura do topo dele, e o sentido
type Origin = { edge: Vector3, direction: Vector3 }

local SHEET = ConstructionConfig.Sheet
local PLANK = ConstructionConfig.FloorPlank
-- O ponto na face de uma peça pode cair um pouco para dentro dela, pelo arredondamento
local FACE_MARGIN = 0.02

local FloorSnapModule = {}

local function getGaze(yaw: number): Vector3
	return CFrame.Angles(0, yaw, 0).LookVector
end

local function getSide(amount: number): number
	return if amount < 0 then -1 else 1
end

local function getAxes(cframe: CFrame): { Vector3 }
	return { cframe.LookVector, cframe.RightVector, -cframe.LookVector, -cframe.RightVector }
end

-- O lado do chão mais próximo do sentido dado
local function findNearestAxis(cframe: CFrame, direction: Vector3): Vector3
	local best, bestDot = cframe.LookVector, -math.huge
	for _, axis in getAxes(cframe) do
		local dot = axis:Dot(direction)
		if dot > bestDot then
			best, bestDot = axis, dot
		end
	end

	return best
end

local function getAngleBetween(first: Vector3, second: Vector3): number
	return math.acos(math.clamp(first:Dot(second), -1, 1))
end

local function getTop(volume: Volume): Vector3
	return volume.cframe.Position + Vector3.yAxis * volume.size.Y / 2
end

-- Do eixo da parede. Na face, para o lado de quem mira; no topo, para onde se olha
local function findLineOrigin(wall: Volume, aim: Aim): Origin
	local forward = wall.cframe.LookVector
	local offset = wall.cframe:PointToObjectSpace(aim.point)
	local gazeSide = getSide(getGaze(aim.yaw):Dot(forward))
	local sheetTop = wall.size.Y / 2 - SHEET.Inset

	-- No peitoril da janela o ponto está dentro da chapa, e o lado de quem mira é o oposto ao olhar
	local side = -gazeSide
	if offset.Y >= sheetTop - BlockPlacementConfig.WallTopTolerance then
		side = gazeSide
	elseif math.abs(offset.Z) >= SHEET.Thickness / 2 - FACE_MARGIN then
		side = getSide(-offset.Z)
	end

	return { edge = getTop(wall), direction = forward * side }
end

local function findSlopeOrigin(ramp: Volume): Origin
	local forward = ramp.cframe.LookVector

	return { edge = getTop(ramp) + forward * ramp.size.Z / 2, direction = forward }
end

local function findEdgeOrigin(floor: Volume, aim: Aim): Origin
	local direction = findNearestAxis(floor.cframe, getGaze(aim.yaw))

	return { edge = getTop(floor) + direction * floor.size.Z / 2, direction = direction }
end

local ORIGIN_FINDERS: { [ConstructionConfig.FloorAnchor]: (Volume, Aim) -> Origin } = {
	Line = findLineOrigin,
	Slope = findSlopeOrigin,
	Edges = findEdgeOrigin,
}

-- O centro de um chão que sai da peça mirada, com o topo rente ao dela
function FloorSnapModule.findFloor(
	anchor: ConstructionConfig.FloorAnchor,
	target: Volume,
	size: Vector3,
	aim: Aim
): CFrame
	local origin = ORIGIN_FINDERS[anchor](target, aim)
	local center = origin.edge + origin.direction * size.Z / 2 - Vector3.yAxis * size.Y / 2

	return CFrame.lookAlong(center, origin.direction)
end

-- O centro de uma parede em pé na borda mirada do chão, com o eixo na linha dela. O olhar escolhe o
-- alinhamento, e o ponto, uma das duas bordas que sobram. nil longe da borda, fora do ângulo ou
-- mirando por baixo
function FloorSnapModule.findEdgeWall(
	floor: Volume,
	size: Vector3,
	aim: Aim,
	maxAngle: number,
	maxDistance: number
): CFrame?
	local offset = aim.point - floor.cframe.Position
	local underside = floor.size.Y / 2 - PLANK.Inset - PLANK.Thickness
	if offset.Y <= underside + FACE_MARGIN then
		return nil
	end

	local gaze = getGaze(aim.yaw)
	local axis = findNearestAxis(floor.cframe, gaze)
	local along = offset:Dot(axis)
	local halfLength = floor.size.Z / 2
	if getAngleBetween(axis, gaze) > maxAngle or halfLength - math.abs(along) > maxDistance then
		return nil
	end

	local edge = getTop(floor) + axis * getSide(along) * halfLength

	return CFrame.lookAlong(edge + Vector3.yAxis * size.Y / 2, axis)
end

-- O centro de um chão ao lado da borda mais próxima de outro, na mesma altura, se free (onde ele
-- ficaria sem encaixe) estiver perto o bastante. Retorna também a distância
function FloorSnapModule.findBeside(
	floor: Volume,
	free: CFrame,
	maxAngle: number,
	pull: number
): (CFrame?, number)
	local aligned = findNearestAxis(floor.cframe, free.LookVector)
	if getAngleBetween(aligned, free.LookVector) > maxAngle then
		return nil, math.huge
	end

	local length = floor.size.Z
	local best: Vector3? = nil
	local bestDistance = math.huge
	for _, outward in getAxes(floor.cframe) do
		local center = floor.cframe.Position + outward * length
		local offset = free.Position - center
		-- Positivo é o vão entre os dois; negativo, um por cima do outro
		local along = offset:Dot(outward)
		local across = offset:Dot(outward:Cross(Vector3.yAxis))
		local isNear = along >= -length / 2
			and along <= pull
			and math.abs(across) <= pull
			and math.abs(offset.Y) <= BlockPlacementConfig.MaxEmbed
		if isNear and offset.Magnitude < bestDistance then
			best, bestDistance = center, offset.Magnitude
		end
	end

	return if best then CFrame.lookAlong(best, aligned) else nil, bestDistance
end

return table.freeze(FloorSnapModule)
