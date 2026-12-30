--!strict
-- Geometria das construções: o volume de cada peça, com qualquer ângulo, e onde uma se encaixa na
-- outra. O server e o fantasma fazem a mesma conta.

local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local VolumeModule = require(script.Parent.VolumeModule)

local ConstructionModule = {}

-- Quanto o olhar e a distância podem se afastar para ainda encaixar
export type SnapReach = {
	pull: number,
	angle: number,
}

-- A entrada do catálogo de uma peça construída; nil para o que não é construção
function ConstructionModule.find(part: Instance): ConstructionConfig.Construction?
	local id = part:GetAttribute(ConstructionConfig.IdAttribute)

	return if id then ConstructionConfig.Catalog[id :: string] else nil
end

function ConstructionModule.isPassable(part: Instance): boolean
	local construction = ConstructionModule.find(part)

	return construction ~= nil and construction.IsPassable == true
end

-- O volume de uma peça já construída
function ConstructionModule.findVolume(part: Instance): VolumeModule.Volume?
	local construction = ConstructionModule.find(part)
	local cframe = part:GetAttribute(ConstructionConfig.VolumeAttribute) :: CFrame?
	if not construction or not cframe then
		return nil
	end

	return { cframe = cframe, size = construction.Size }
end

-- yaw é o giro em volta do eixo vertical; com 0, a peça fica virada para -Z
function ConstructionModule.getCFrame(position: Vector3, yaw: number): CFrame
	return CFrame.new(position) * CFrame.Angles(0, yaw, 0)
end

local function getYaw(cframe: CFrame): number
	local _, yaw = cframe:ToEulerAnglesYXZ()

	return yaw
end

local function getAngleBetween(first: number, second: number): number
	return math.abs((first - second + math.pi) % (2 * math.pi) - math.pi)
end

-- Mirar no chão junto ao pé da peça não é mirar nela
local function isAimedAt(target: VolumeModule.Volume, point: Vector3): boolean
	local tolerance = BlockPlacementConfig.PointTolerance
	local offset = target.cframe:PointToObjectSpace(point)
	local limit = target.size / 2 + Vector3.one * tolerance

	return math.abs(offset.X) <= limit.X
		and offset.Y > tolerance - target.size.Y / 2
		and offset.Y <= limit.Y
		and math.abs(offset.Z) <= limit.Z
end

-- O giro com que construction se alinha à peça em target; nil se o olhar foge demais dela
local function findAlignedYaw(
	construction: ConstructionConfig.Construction,
	target: CFrame,
	yaw: number,
	angle: number
): number?
	local targetYaw = getYaw(target)
	-- Sem frente, a peça vizinha vista pelo outro lado está no mesmo alinhamento
	if not construction.HasFront and getAngleBetween(yaw, targetYaw) > math.pi / 2 then
		targetYaw += math.pi
	end

	return if getAngleBetween(yaw, targetYaw) <= angle then targetYaw else nil
end

-- O centro de uma peça encostada em uma das pontas (side -1 ou 1) de target, na mesma base
local function getBesideCenter(target: VolumeModule.Volume, size: Vector3, side: number): Vector3
	local outward = target.cframe.RightVector * side
	local rise = Vector3.yAxis * (size.Y - target.size.Y) / 2

	return target.cframe.Position + outward * (target.size.X + size.X) / 2 + rise
end

-- A ponta mirada (-1 ou 1); nil mirando o meio ou o topo
local function findAimedEnd(target: VolumeModule.Volume, point: Vector3): number?
	local offset = target.cframe:PointToObjectSpace(point)
	-- Limitada pela largura, para numa peça estreita não engolir o meio
	local band = math.min(
		BlockPlacementConfig.EndAimBand,
		target.size.X * BlockPlacementConfig.EndAimMaxRatio
	)
	local isOnTop = offset.Y > target.size.Y / 2 - BlockPlacementConfig.PointTolerance
	if isOnTop or math.abs(offset.X) < target.size.X / 2 - band then
		return nil
	end

	return if offset.X < 0 then -1 else 1
end

-- Onde a mira em uma peça igual põe a nova: ao lado da ponta mirada, em cima ou no próximo lance
-- da subida. nil se a mira não está nela ou se as duas não se encaixam assim
function ConstructionModule.findAimSnap(
	construction: ConstructionConfig.Construction,
	target: BasePart,
	point: Vector3,
	yaw: number,
	reach: SnapReach
): CFrame?
	local volume = ConstructionModule.findVolume(target)
	local isSame = ConstructionModule.find(target) == construction
	if not volume or not isSame or not isAimedAt(volume, point) then
		return nil
	end

	if construction.UpwardSnap == "Stack" then
		local side = findAimedEnd(volume, point)
		if not side then
			return volume.cframe * CFrame.new(0, construction.Size.Y, 0)
		end

		local aligned = findAlignedYaw(construction, volume.cframe, yaw, reach.angle)
		if not aligned then
			return nil
		end

		local center = getBesideCenter(volume, construction.Size, side)

		return ConstructionModule.getCFrame(center, aligned)
	end

	local isClimbing = construction.UpwardSnap == "Climb"
		and getAngleBetween(yaw, getYaw(volume.cframe)) <= reach.angle
	if not isClimbing then
		return nil
	end

	return volume.cframe * CFrame.new(0, construction.Size.Y, -construction.Size.Z)
end

-- Uma peça ao lado de uma das pontas de target, no mesmo ângulo e na mesma base, se free (onde ela
-- ficaria sem encaixe) estiver perto o bastante. Retorna também a distância, para escolher entre
-- duas vizinhas
function ConstructionModule.findSideSnap(
	construction: ConstructionConfig.Construction,
	target: BasePart,
	free: CFrame,
	reach: SnapReach
): (CFrame?, number)
	local volume = ConstructionModule.findVolume(target)
	local neighbor = ConstructionModule.find(target)
	if not volume or not neighbor or neighbor.SideGroup ~= construction.SideGroup then
		return nil, math.huge
	end

	local aligned = findAlignedYaw(construction, volume.cframe, getYaw(free), reach.angle)
	if not aligned then
		return nil, math.huge
	end

	local size = construction.Size
	for _, side in { -1, 1 } do
		local outward = volume.cframe.RightVector * side
		local center = getBesideCenter(volume, size, side)
		local offset = free.Position - center
		-- Positivo é o vão entre as duas; negativo, a peça por cima da vizinha
		local along = offset:Dot(outward)
		if
			along >= -size.X / 2
			and along <= reach.pull
			and math.abs(offset:Dot(volume.cframe.LookVector)) <= reach.pull
			and math.abs(offset.Y) <= BlockPlacementConfig.MaxEmbed
		then
			return ConstructionModule.getCFrame(center, aligned), offset.Magnitude
		end
	end

	return nil, math.huge
end

return table.freeze(ConstructionModule)
