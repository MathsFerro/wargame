--!strict
-- Se quem tem o martelo alcança e vê uma obra ou uma construção pronta. O server decide com ele, e o
-- client o usa para não bater à toa.

local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local ConstructionModule = require(script.Parent.ConstructionModule)
local ConstructionSiteConfig = require(script.Parent.Parent.ConstructionSiteConfig)
local ConstructionSiteModule = require(script.Parent.ConstructionSiteModule)
local LeanSpaceModule = require(script.Parent.LeanSpaceModule)
local SceneryModule = require(script.Parent.SceneryModule)
local VolumeModule = require(script.Parent.VolumeModule)

type Volume = VolumeModule.Volume

export type Hammerer = {
	character: Model,
	head: BasePart,
	tolerance: number?, -- só o server usa: folga a mais no alcance
	drift: Vector3?, -- só o server usa: quanto ele andou há pouco, e pode estar à frente
}

type Target = {
	volume: Volume,
	point: Vector3?, -- mais um lugar que basta ver
	piece: BasePart?, -- a construção pronta, que não tampa a visão de si mesma
}

local ConstructionSiteReachModule = {}

-- As peças só giram em torno de Y: o ponto mais próximo é o mais perto no chão e na altura
local function isNear(volume: Volume, from: Vector3, tolerance: number): boolean
	local offset = ConstructionSiteModule.findClosestPoint(volume, from) - from

	return Vector2.new(offset.X, offset.Z).Magnitude <= ConstructionSiteConfig.Range + tolerance
		and math.abs(offset.Y) <= ConstructionSiteConfig.HeightRange + tolerance
end

-- A folga é a da colocação: o ponto pode estar rente a uma superfície
local function canSee(from: Vector3, point: Vector3, piece: BasePart?): boolean
	local offset = point - from
	local length = offset.Magnitude - BlockPlacementConfig.PointTolerance
	if length <= 0 then
		return true
	end

	local blocker = SceneryModule.castRay(from, offset.Unit * length)
	if not blocker then
		return true
	end

	return piece ~= nil and ConstructionModule.findRoot(blocker.Instance :: BasePart) == piece
end

-- Basta ver o ponto mais próximo, o meio, o alto ou o ponto do pedido. A colocação aceita ver só o
-- alto ou o ponto, que pelo encaixe pode ficar na peça vizinha: sem os dois, quem posicionou poderia
-- não conseguir bater. O alcance é sempre o da obra, e não o do ponto
local function canReachFrom(target: Target, from: Vector3, tolerance: number): boolean
	local volume, point, piece = target.volume, target.point, target.piece
	if not isNear(volume, from, tolerance) then
		return false
	end

	local center = volume.cframe.Position

	return canSee(from, ConstructionSiteModule.findClosestPoint(volume, from), piece)
		or canSee(from, center, piece)
		or canSee(from, center + Vector3.yAxis * volume.size.Y / 2, piece)
		or (point ~= nil and canSee(from, point, piece))
end

local function canReachTarget(hammerer: Hammerer, target: Target): boolean
	if not LeanSpaceModule.isHeadClear(hammerer.character, hammerer.head) then
		return false
	end

	local from = hammerer.head.Position
	local tolerance = hammerer.tolerance or 0
	if canReachFrom(target, from, tolerance) then
		return true
	end

	local drift = hammerer.drift
	if not drift or drift == Vector3.zero then
		return false
	end

	-- Mais à frente, só se o caminho até lá estiver livre, para não alcançar através de paredes
	return SceneryModule.isVisible(from, from + drift)
		and canReachFrom(target, from + drift, tolerance)
end

function ConstructionSiteReachModule.canReach(hammerer: Hammerer, site: BasePart): boolean
	return canReachTarget(hammerer, {
		volume = ConstructionSiteModule.getVolume(site),
		point = ConstructionSiteModule.findPoint(site),
	})
end

-- construction é a peça principal de uma construção pronta
function ConstructionSiteReachModule.canReachConstruction(
	hammerer: Hammerer,
	construction: BasePart
): boolean
	local volume = ConstructionModule.findVolume(construction)

	return volume ~= nil and canReachTarget(hammerer, { volume = volume, piece = construction })
end

return table.freeze(ConstructionSiteReachModule)
