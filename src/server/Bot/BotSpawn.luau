--!strict
-- Onde um bot nasce: em um SpawnLocation do time no mapa atual, de preferência o menos ocupado,
-- longe dos outros personagens e olhando para o centro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local SOLE = Vector3.new(2, 0.1, 1) -- a base do R6, em studs
-- O apoio é procurado de um pouco acima do spawn até um pouco abaixo dele
local PROBE_HEIGHT = 2
local PROBE_DEPTH = 10

type SpawnCache = { map: Instance, spawnsByTeam: { [Team]: { SpawnLocation } } }

local random = Random.new()
-- Só do mapa que está no Workspace
local cache: SpawnCache? = nil

local BotSpawn = {}

local function collectSpawns(map: Instance, team: Team): { SpawnLocation }
	local spawns: { SpawnLocation } = {}
	for _, descendant in map:GetDescendants() do
		if descendant:IsA("SpawnLocation") and descendant.TeamColor == team.TeamColor then
			table.insert(spawns, descendant)
		end
	end

	return spawns
end

local function getCache(map: Instance): SpawnCache
	if cache and cache.map == map then
		return cache
	end

	local created: SpawnCache = { map = map, spawnsByTeam = {} }
	cache = created
	-- Para não segurar o mapa trocado até o próximo nascimento
	map.Destroying:Once(function()
		if cache == created then
			cache = nil
		end
	end)

	return created
end

local function findSpawns(team: Team): { SpawnLocation }
	local map = workspace:FindFirstChild(MapConfig.FolderName)
	if not map then
		return {}
	end

	local spawnsByTeam = getCache(map).spawnsByTeam
	local known = spawnsByTeam[team]
	if known then
		return known
	end

	local spawns = collectSpawns(map, team)
	-- Vazia não é guardada, para a busca se repetir no próximo nascimento
	if #spawns > 0 then
		spawnsByTeam[team] = spawns
	end

	return spawns
end

local function getLivingPositions(): { Vector3 }
	local positions: { Vector3 } = {}
	for _, character in CharacterLookupModule.findAll() do
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then
			table.insert(positions, character:GetPivot().Position)
		end
	end

	return positions
end

local function countOver(spawnLocation: SpawnLocation, positions: { Vector3 }): number
	local count = 0
	for _, position in positions do
		local offset = spawnLocation.CFrame:PointToObjectSpace(position)
		if
			math.abs(offset.X) <= spawnLocation.Size.X / 2
			and math.abs(offset.Z) <= spawnLocation.Size.Z / 2
		then
			count += 1
		end
	end

	return count
end

-- Do menos ao mais ocupado
local function sortByOccupancy(spawns: { SpawnLocation }, positions: { Vector3 }): { SpawnLocation }
	local counts: { [SpawnLocation]: number } = {}
	for _, spawnLocation in spawns do
		counts[spawnLocation] = countOver(spawnLocation, positions)
	end

	-- Uma cópia, porque a lista recebida é a guardada
	local sorted = table.clone(spawns)
	-- Para o empate não cair sempre no mesmo
	random:Shuffle(sorted)
	table.sort(sorted, function(first, second)
		return counts[first] < counts[second]
	end)

	return sorted
end

-- Há mais bots que spawns, então dois no mesmo não podem ficar no mesmo ponto
local function pickOffset(length: number): number
	local reach = math.max(length / 2 - BotConfig.SpawnEdgeMargin, 0)

	return random:NextNumber(-reach, reach)
end

local function getDirection(team: Team): Vector3
	for _, settings in TeamConfig.Teams do
		if settings.Name == team.Name then
			return settings.SpawnDirection
		end
	end

	error(`time {team.Name} sem entrada no TeamConfig`)
end

-- Um ponto sorteado no topo do SpawnLocation
local function pickSurface(spawnLocation: SpawnLocation): Vector3
	local size = spawnLocation.Size

	return spawnLocation.CFrame:PointToWorldSpace(
		Vector3.new(pickOffset(size.X), size.Y / 2, pickOffset(size.Z))
	)
end

-- Na horizontal, porque o pivô de cada personagem fica em uma altura
local function getNearestDistance(point: Vector3, positions: { Vector3 }): number
	local nearest = math.huge
	for _, position in positions do
		local offset = position - point
		nearest = math.min(nearest, Vector2.new(offset.X, offset.Z).Magnitude)
	end

	return nearest
end

-- O primeiro ponto com a distância mínima ou, sem nenhum, o mais afastado dos sorteados. nil só
-- sem spawns
local function findSurface(spawns: { SpawnLocation }): Vector3?
	local positions = getLivingPositions()
	local farthest: Vector3? = nil
	local farthestDistance = -1
	for _, spawnLocation in sortByOccupancy(spawns, positions) do
		for _ = 1, BotConfig.SpawnAttempts do
			local surface = pickSurface(spawnLocation)
			local distance = getNearestDistance(surface, positions)
			if distance >= BotConfig.SpawnMinDistance then
				return surface
			end
			if distance > farthestDistance then
				farthest, farthestDistance = surface, distance
			end
		end
	end

	return farthest
end

-- O CFrame da raiz. nil sem spawn do time no mapa
function BotSpawn.find(team: Team): CFrame?
	local surface = findSurface(findSpawns(team))
	if not surface then
		return nil
	end

	local direction = getDirection(team)
	local probe = surface + Vector3.yAxis * PROBE_HEIGHT
	local floor = SceneryModule.findSupport(probe, direction, SOLE, PROBE_DEPTH) or surface

	return CFrame.lookAlong(floor + Vector3.yAxis * BlockPlacementConfig.FeetBelowRoot, direction)
end

return table.freeze(BotSpawn)
