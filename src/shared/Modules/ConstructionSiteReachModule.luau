--!strict
-- Se quem tem o martelo alcança e vê uma obra. O server decide com ele, e o client o usa para não
-- bater à toa.

local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local ConstructionSiteModule = require(script.Parent.ConstructionSiteModule)
local LeanSpaceModule = require(script.Parent.LeanSpaceModule)
local SceneryModule = require(script.Parent.SceneryModule)
local VolumeModule = require(script.Parent.VolumeModule)

type Volume = VolumeModule.Volume

export type Hammerer = {
	character: Model,
	head: BasePart,
	maxDistance: number, -- da cabeça até o ponto mais próximo do volume
	drift: Vector3?, -- só o server usa: quanto ele andou há pouco, e pode estar à frente
}

local ConstructionSiteReachModule = {}

function ConstructionSiteReachModule.getDistance(volume: Volume, from: Vector3): number
	return (ConstructionSiteModule.findClosestPoint(volume, from) - from).Magnitude
end

-- A folga é a da colocação: o ponto pode estar rente a uma superfície
local function canSee(from: Vector3, point: Vector3): boolean
	local offset = point - from
	local length = offset.Magnitude - BlockPlacementConfig.PointTolerance

	return length <= 0 or SceneryModule.isVisible(from, from + offset.Unit * length)
end

-- Basta ver o ponto mais próximo, o meio ou o alto: quem posicionou via um deles
local function canReachFrom(volume: Volume, from: Vector3, maxDistance: number): boolean
	if ConstructionSiteReachModule.getDistance(volume, from) > maxDistance then
		return false
	end

	local center = volume.cframe.Position

	return canSee(from, ConstructionSiteModule.findClosestPoint(volume, from))
		or canSee(from, center)
		or canSee(from, center + Vector3.yAxis * volume.size.Y / 2)
end

function ConstructionSiteReachModule.canReach(hammerer: Hammerer, volume: Volume): boolean
	if not LeanSpaceModule.isHeadClear(hammerer.character, hammerer.head) then
		return false
	end

	local from = hammerer.head.Position
	if canReachFrom(volume, from, hammerer.maxDistance) then
		return true
	end

	local drift = hammerer.drift
	if not drift or drift == Vector3.zero then
		return false
	end

	-- Mais à frente, só se o caminho até lá estiver livre, para não alcançar através de paredes
	return SceneryModule.isVisible(from, from + drift)
		and canReachFrom(volume, from + drift, hammerer.maxDistance)
end

return table.freeze(ConstructionSiteReachModule)
