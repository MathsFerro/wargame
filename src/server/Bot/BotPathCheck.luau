--!strict
-- Até onde um caminho calculado cabe no pulo do bot. O PathfindingService não recebe a altura do pulo e
-- pode planejar saltos que o personagem não alcança.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local STEPS = BotNavigationConfig.Steps

local BotPathCheck = {}

-- Se, entre os dois pontos, há degraus ou uma encosta que dividem a subida em partes menores
local function hasSteps(from: Vector3, to: Vector3, maxRise: number): boolean
	local offset = to - from
	local count = math.ceil(Vector2.new(offset.X, offset.Z).Magnitude / STEPS.ProfileSpacing)
	-- De um pouco acima do ponto de chegada, para medir só o que há embaixo dele
	local top = to.Y + STEPS.SupportProbeRise
	local depth = offset.Y + STEPS.SupportProbeRise * 2
	local height = from.Y

	for index = 1, count do
		local point = from + offset * (index / count)
		local ground =
			SceneryModule.castRay(Vector3.new(point.X, top, point.Z), -Vector3.yAxis * depth)
		if not ground then
			continue
		end
		if ground.Position.Y - height > maxRise then
			return false
		end
		height = ground.Position.Y
	end

	return to.Y - height <= maxRise
end

-- O índice do último ponto antes de uma subida que o bot não vence; o do fim, se não há nenhuma. Vale
-- para todo ponto, porque um trecho planejado como andando também pode dar em um muro
function BotPathCheck.findLastReachable(waypoints: { PathWaypoint }, maxRise: number): number
	for index = 2, #waypoints do
		local from, to = waypoints[index - 1].Position, waypoints[index].Position
		if to.Y - from.Y > maxRise and not hasSteps(from, to, maxRise) then
			return index - 1
		end
	end

	return #waypoints
end

return table.freeze(BotPathCheck)
