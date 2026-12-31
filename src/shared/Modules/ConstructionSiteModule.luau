--!strict
-- Consultas às obras do mapa e a geometria delas. As buscas do Roblox não as acham (CanQuery
-- desligado), então a lista vem da tag e a conta é feita com o volume.

local CollectionService = game:GetService("CollectionService")

local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionSiteConfig = require(script.Parent.Parent.ConstructionSiteConfig)
local VolumeModule = require(script.Parent.VolumeModule)

type Volume = VolumeModule.Volume

local AXES = { "X", "Y", "Z" }

local ConstructionSiteModule = {}

-- Lida na hora, e não por sinal: um segundo pedido no mesmo frame já precisa ver a obra do primeiro
function ConstructionSiteModule.getAll(): { BasePart }
	return CollectionService:GetTagged(ConstructionSiteConfig.Tag) :: { any }
end

function ConstructionSiteModule.isSite(instance: Instance): boolean
	return instance:IsA("BasePart")
		and instance:HasTag(ConstructionSiteConfig.Tag)
		and instance:IsDescendantOf(workspace)
end

function ConstructionSiteModule.find(site: BasePart): ConstructionConfig.Construction?
	local id = site:GetAttribute(ConstructionSiteConfig.IdAttribute)

	return if id then ConstructionConfig.Catalog[id :: string] else nil
end

-- A Part da obra tem o tamanho e a posição do volume da peça
ConstructionSiteModule.getVolume = VolumeModule.fromPart

function ConstructionSiteModule.isOfTeam(site: BasePart, team: Team?): boolean
	return team ~= nil and site:GetAttribute(ConstructionSiteConfig.TeamAttribute) == team.Name
end

function ConstructionSiteModule.getReach(site: BasePart): number
	return site:GetAttribute(ConstructionSiteConfig.ReachAttribute) :: number?
		or ConstructionSiteConfig.Range
end

function ConstructionSiteModule.countOwned(userId: number): number
	local count = 0
	for _, site in ConstructionSiteModule.getAll() do
		if site:GetAttribute(ConstructionSiteConfig.OwnerAttribute) == userId then
			count += 1
		end
	end

	return count
end

-- O próprio ponto, se ele está dentro
function ConstructionSiteModule.findClosestPoint(volume: Volume, point: Vector3): Vector3
	local halfSize = volume.size / 2
	local offset = volume.cframe:PointToObjectSpace(point)

	return volume.cframe * offset:Max(-halfSize):Min(halfSize)
end

-- Até onde o raio entra no volume; nil se não entra. De dentro dele, só conta olhando para o meio:
-- senão, quem está na obra nunca conseguiria desviar a mira
function ConstructionSiteModule.castRay(volume: Volume, from: Vector3, direction: Vector3): number?
	local origin = volume.cframe:PointToObjectSpace(from) :: any
	local heading = volume.cframe:VectorToObjectSpace(direction) :: any
	local halfSize = volume.size / 2 :: any

	local entry, exit = -math.huge, math.huge
	for _, axis in AXES do
		if heading[axis] == 0 then
			if math.abs(origin[axis]) > halfSize[axis] then
				return nil
			end
			continue
		end

		local first = (-halfSize[axis] - origin[axis]) / heading[axis]
		local second = (halfSize[axis] - origin[axis]) / heading[axis]
		entry = math.max(entry, math.min(first, second))
		exit = math.min(exit, math.max(first, second))
	end
	if exit < math.max(entry, 0) then
		return nil
	end

	if entry < 0 then
		return if direction:Dot(volume.cframe.Position - from) > 0 then 0 else nil
	end

	return entry
end

return table.freeze(ConstructionSiteModule)
