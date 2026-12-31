--!strict
-- Onde um bot nasce: no SpawnLocation menos ocupado do time, no mapa atual, olhando para o centro.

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

local random = Random.new()

local BotSpawn = {}

local function findSpawns(team: Team): { SpawnLocation }
	local spawns: { SpawnLocation } = {}
	local map = workspace:FindFirstChild(MapConfig.FolderName)
	for _, descendant in if map then map:GetDescendants() else {} do
		if descendant:IsA("SpawnLocation") and descendant.TeamColor == team.TeamColor then
			table.insert(spawns, descendant)
		end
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

local function findLeastOccupied(team: Team): SpawnLocation?
	local spawns = findSpawns(team)
	-- Para o empate não cair sempre no mesmo
	random:Shuffle(spawns)

	local positions = getLivingPositions()
	local best: SpawnLocation? = nil
	local bestCount = math.huge
	for _, spawnLocation in spawns do
		local count = countOver(spawnLocation, positions)
		if count < bestCount then
			best, bestCount = spawnLocation, count
		end
	end

	return best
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

-- O CFrame da raiz. nil sem spawn do time no mapa
function BotSpawn.find(team: Team): CFrame?
	local spawnLocation = findLeastOccupied(team)
	if not spawnLocation then
		return nil
	end

	local direction = getDirection(team)
	local size = spawnLocation.Size
	local surface = spawnLocation.CFrame:PointToWorldSpace(
		Vector3.new(pickOffset(size.X), size.Y / 2, pickOffset(size.Z))
	)
	local probe = surface + Vector3.yAxis * PROBE_HEIGHT
	local floor = SceneryModule.findSupport(probe, direction, SOLE, PROBE_DEPTH) or surface

	return CFrame.lookAlong(floor + Vector3.yAxis * BlockPlacementConfig.FeetBelowRoot, direction)
end

return table.freeze(BotSpawn)
