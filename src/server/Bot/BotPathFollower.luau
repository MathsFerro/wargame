--!strict
-- Leva um bot pelos pontos de um caminho já calculado, pulando onde ele pede.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BotClearance = require(script.Parent.BotClearance)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local STEPS = BotNavigationConfig.Steps

type Route = {
	path: Path,
	waypoints: { PathWaypoint },
	index: number, -- o próximo ponto
	arrivalDistance: number, -- do último ponto
	blockedConnection: RBXScriptConnection,
}

type State = {
	_humanoid: Humanoid,
	_root: BasePart,
	_route: Route?,
}

local BotPathFollower = {}
BotPathFollower.__index = BotPathFollower

export type BotPathFollower = typeof(setmetatable({} :: State, BotPathFollower))

function BotPathFollower.new(humanoid: Humanoid, root: BasePart): BotPathFollower
	return setmetatable(
		{ _humanoid = humanoid, _root = root, _route = nil :: Route? },
		BotPathFollower
	)
end

local function getFlatDistance(self: BotPathFollower, point: Vector3): number
	local offset = point - self._root.Position

	return Vector2.new(offset.X, offset.Z).Magnitude
end

function BotPathFollower.isGrounded(self: BotPathFollower): boolean
	return self._humanoid.FloorMaterial ~= Enum.Material.Air
end

function BotPathFollower.isActive(self: BotPathFollower): boolean
	return self._route ~= nil
end

-- Larga o caminho, mas não para o bot
function BotPathFollower.clear(self: BotPathFollower)
	local route = self._route
	if not route then
		return
	end

	self._route = nil
	route.blockedConnection:Disconnect()
	route.path:Destroy()
end

function BotPathFollower.stop(self: BotPathFollower)
	self:clear()
	self._humanoid:MoveTo(self._root.Position)
end

-- O Path passa a ser daqui, e waypoints pode ser só o começo dele. Bloqueado mais à frente, ele é
-- largado, e quem chama pede outro
function BotPathFollower.start(
	self: BotPathFollower,
	path: Path,
	waypoints: { PathWaypoint },
	arrivalDistance: number
)
	self:clear()
	local route: Route
	route = {
		path = path,
		waypoints = waypoints,
		index = 1,
		arrivalDistance = arrivalDistance,
		blockedConnection = path.Blocked:Connect(function(blockedIndex)
			-- O ponto anterior ao próximo também conta: é onde começa o trecho que o bot percorre
			local isAhead = blockedIndex >= route.index - 1
			if self._route == route and isAhead and blockedIndex <= #route.waypoints then
				self:stop()
			end
		end),
	}
	self._route = route
end

-- Se ainda falta subir até o ponto. Junto ao pé de uma rampa, o cálculo põe pontos alguns studs acima do
-- chão plano: vale o apoio de verdade, senão o bot esperaria embaixo deles
local function isAbove(self: BotPathFollower, target: Vector3): boolean
	local limit = self._root.Position.Y - BlockPlacementConfig.FeetBelowRoot + STEPS.ClimbTolerance
	if target.Y <= limit then
		return false
	end

	local from = target + Vector3.yAxis * STEPS.SupportProbeRise

	return SceneryModule.castRay(from, -Vector3.yAxis * (from.Y - limit)) ~= nil
end

-- Um pouco antes do ponto, pelo que ele anda até a próxima decisão, para não parar em cada um, mas só
-- se já dá para ir direto ao seguinte: com uma parede ou o batente de uma porta no meio, o bot bateria
-- neles. Em um ponto mais alto, só depois de subir. O primeiro ponto é de onde o cálculo partiu: quem
-- continuou andando enquanto esperava por ele não volta até lá
local function isReached(self: BotPathFollower, route: Route): boolean
	local target = route.waypoints[route.index].Position
	local distance = getFlatDistance(self, target)
	local following = route.waypoints[route.index + 1]
	if not following then
		return distance <= route.arrivalDistance and not isAbove(self, target)
	end
	local stride = self._humanoid.WalkSpeed * BotNavigationConfig.DecisionInterval
	local isOrigin = route.index == 1
	if not isOrigin and distance > stride + BotNavigationConfig.Clearance.ReachMargin then
		return false
	end
	if isAbove(self, target) then
		return false
	end

	return distance <= BotNavigationConfig.Clearance.CloseReach
		or BotClearance.isLineClear(self._root.Position, following.Position)
end

-- Retorna se o caminho acabou de ser concluído
function BotPathFollower.step(self: BotPathFollower): boolean
	local route = self._route
	if not route then
		return false
	end

	while isReached(self, route) do
		if route.index == #route.waypoints then
			self:clear()
			return true
		end
		route.index += 1
	end

	local waypoint = route.waypoints[route.index]
	-- Repetido a cada decisão, porque o MoveTo desiste depois de 8 s
	self._humanoid:MoveTo(waypoint.Position)
	if
		waypoint.Action == Enum.PathWaypointAction.Jump
		and self:isGrounded()
		and getFlatDistance(self, waypoint.Position) <= STEPS.JumpDistance
	then
		self._humanoid.Jump = true
	end

	return false
end

return BotPathFollower
