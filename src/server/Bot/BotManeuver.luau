--!strict
-- Os passos curtos de um bot em combate, fora do caminho: de lado, para trás ou para a frente, só até
-- onde dá para andar. Usado apenas pelo BotNavigator, que manda no Humanoid.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BotClearance = require(script.Parent.BotClearance)
local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local BotTactics = require(script.Parent.BotTactics)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local MANEUVER = BotCombatConfig.Maneuver

type State = {
	_humanoid: Humanoid,
	_root: BasePart,
	_kind: BotTactics.Maneuver?,
	_goal: Vector3?,
	_goalExpiresAt: number,
	_nextGoalAt: number,
	_hasRetreated: boolean, -- recua uma vez por recarga
}

local random = Random.new()

local BotManeuver = {}
BotManeuver.__index = BotManeuver

export type BotManeuver = typeof(setmetatable({} :: State, BotManeuver))

function BotManeuver.new(humanoid: Humanoid, root: BasePart): BotManeuver
	return setmetatable({
		_humanoid = humanoid,
		_root = root,
		_kind = nil :: BotTactics.Maneuver?,
		_goal = nil :: Vector3?,
		_goalExpiresAt = 0,
		_nextGoalAt = 0,
		_hasRetreated = false,
	}, BotManeuver)
end

local function flatten(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

-- O chão a essa distância, se o corpo chega até lá andando: sem parede, sem buraco e sem degrau
local function findFooting(self: BotManeuver, offset: Vector3): Vector3?
	local position = self._root.Position
	local feet = position - Vector3.yAxis * BlockPlacementConfig.FeetBelowRoot
	local rise = Vector3.yAxis * MANEUVER.MaxStep
	local ground = SceneryModule.castRay(feet + offset + rise, -2 * rise)
	if not ground or not BotClearance.isLineClear(position, ground.Position) then
		return nil
	end

	return ground.Position
end

local function chooseSideways(self: BotManeuver, forward: Vector3): Vector3?
	local range = MANEUVER.StrafeDistance
	local side = if random:NextInteger(0, 1) == 0 then -1 else 1
	local offset = forward:Cross(Vector3.yAxis) * side * random:NextNumber(range.Min, range.Max)

	return findFooting(self, offset) or findFooting(self, -offset)
end

local function chooseBackward(self: BotManeuver, forward: Vector3): Vector3?
	if self._hasRetreated then
		return nil
	end

	self._hasRetreated = true
	local offset = -forward * MANEUVER.RetreatDistance

	return findFooting(self, offset) or findFooting(self, offset / 2)
end

local function chooseForward(self: BotManeuver, forward: Vector3, distance: number): Vector3?
	local missing = distance - MANEUVER.ApproachDistance
	if missing <= 0 then
		return nil
	end

	return findFooting(self, forward * math.min(missing, MANEUVER.ApproachStep))
end

local function chooseGoal(self: BotManeuver, focus: Vector3): Vector3?
	local toFocus = flatten(focus - self._root.Position)
	if self._kind == "Hold" or toFocus.Magnitude == 0 then
		return nil
	end

	local forward = toFocus.Unit
	if self._kind == "Strafe" then
		return chooseSideways(self, forward)
	end
	if self._kind == "Retreat" then
		return chooseBackward(self, forward)
	end

	return chooseForward(self, forward, toFocus.Magnitude)
end

local function halt(self: BotManeuver)
	self._goal = nil
	self._humanoid:MoveTo(self._root.Position)
end

local function isGoalOver(self: BotManeuver, goal: Vector3, now: number): boolean
	local distance = flatten(goal - self._root.Position).Magnitude

	return distance <= MANEUVER.ArrivalDistance or now >= self._goalExpiresAt
end

-- A cada decisão do navegador, enquanto a intenção for uma destas
function BotManeuver.update(self: BotManeuver, kind: BotTactics.Maneuver, focus: Vector3)
	local now = os.clock()
	if kind ~= self._kind then
		self._kind = kind
		self._hasRetreated = false
		self._nextGoalAt = now
		halt(self)
	end

	local goal = self._goal
	if goal then
		if isGoalOver(self, goal, now) then
			halt(self)
			local pause = MANEUVER.Pause
			self._nextGoalAt = now + random:NextNumber(pause.Min, pause.Max)
		end
		return
	end
	if now < self._nextGoalAt then
		return
	end

	goal = chooseGoal(self, focus)
	if not goal then
		self._nextGoalAt = now + MANEUVER.RetryDelay
		return
	end

	self._goal = goal
	self._goalExpiresAt = now + MANEUVER.GoalTimeout
	self._humanoid:MoveTo(goal)
end

-- A intenção deixou de ser uma manobra. O bot fica parado até o caminho novo
function BotManeuver.stop(self: BotManeuver)
	self._kind = nil
	halt(self)
end

return BotManeuver
