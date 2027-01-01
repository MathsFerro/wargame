--!strict
-- O espaço que o corpo de um bot precisa entre as peças: de onde um caminho pode partir e se ele passa
-- em linha reta até um ponto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local CLEARANCE = BotNavigationConfig.Clearance
-- Acima dos pés, para um degrau ou o pé de uma rampa não contarem como obstáculo
local LOW_HEIGHT = BotNavigationConfig.Steps.ClimbTolerance
-- A altura da cabeça vê a face alta de uma rampa, que é vazada por baixo
local PROBE_HEIGHTS = table.freeze({ LOW_HEIGHT, CLEARANCE.HeadHeight })

type Obstacle = {
	distance: number,
	away: Vector3, -- para longe dele, na horizontal
}

local BotClearance = {}

local function flatten(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

local function findNearestObstacle(feet: Vector3): Obstacle?
	local nearest: Obstacle? = nil
	for index = 1, CLEARANCE.ProbeCount do
		local angle = index / CLEARANCE.ProbeCount * 2 * math.pi
		local direction = Vector3.new(math.cos(angle), 0, math.sin(angle))
		for _, height in PROBE_HEIGHTS do
			local reach = if nearest then nearest.distance else CLEARANCE.StartDistance
			local result = SceneryModule.castRay(feet + Vector3.yAxis * height, direction * reach)
			if not result then
				continue
			end

			local normal = flatten(result.Normal)
			nearest = {
				distance = result.Distance,
				away = if normal.Magnitude > 0 then normal.Unit else -direction,
			}
		end
	end

	return nearest
end

-- Se há chão na mesma altura destes pés. Na beira de um degrau, o recuo pode cair fora dele
local function hasSupport(feet: Vector3): boolean
	local rise = Vector3.yAxis * BotNavigationConfig.Steps.SupportProbeRise

	return SceneryModule.castRay(feet + rise, -2 * rise) ~= nil
end

local function findClearStart(position: Vector3): Vector3
	local feet = position - Vector3.yAxis * BlockPlacementConfig.FeetBelowRoot
	local obstacle = findNearestObstacle(feet)
	if not obstacle then
		return position
	end

	local gap = CLEARANCE.StartDistance - obstacle.distance
	local behind = SceneryModule.castRay(
		feet + Vector3.yAxis * LOW_HEIGHT,
		obstacle.away * (CLEARANCE.StartDistance + gap)
	)
	-- Entre duas peças, como no vão de uma porta, no meio delas
	local room = if behind then (behind.Distance - obstacle.distance) / 2 else gap

	local retreat = obstacle.away * math.clamp(room, 0, gap)

	return if hasSupport(feet + retreat) then position + retreat else position
end

-- De onde calcular o caminho de quem está em position. Encostado em uma peça, o cálculo partiria do
-- alto dela, e o bot ficaria embaixo, empurrando-a: o começo é afastado, e ele recua até lá
function BotClearance.findPathStart(position: Vector3): Vector3
	debug.profilebegin("BotClearance.findPathStart")
	local start = findClearStart(position)
	debug.profileend()

	return start
end

local function isBodyPathClear(position: Vector3, point: Vector3): boolean
	local feet = position - Vector3.yAxis * BlockPlacementConfig.FeetBelowRoot
	local displacement = point - feet
	local direction = flatten(displacement)
	if direction.Magnitude == 0 then
		return true
	end

	local from = feet + Vector3.yAxis * LOW_HEIGHT
	local side = direction.Unit:Cross(Vector3.yAxis) * CLEARANCE.BodyHalfWidth
	for _, offset in { Vector3.zero, side, -side } do
		if SceneryModule.castRay(from + offset, displacement) then
			return false
		end
	end

	return true
end

-- Se o corpo de quem está em position passa, na largura, em linha reta até o ponto do chão
function BotClearance.isLineClear(position: Vector3, point: Vector3): boolean
	debug.profilebegin("BotClearance.isLineClear")
	local isClear = isBodyPathClear(position, point)
	debug.profileend()

	return isClear
end

return table.freeze(BotClearance)
