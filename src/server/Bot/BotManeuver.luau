--!strict
-- Os passos curtos de um bot em combate, fora do caminho: de lado, para trás ou para a frente, só até
-- onde dá para andar, e um emendado no outro. Atirando, ele fica onde está. Usado apenas pelo
-- BotNavigator, que manda no Humanoid.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BotClearance = require(script.Parent.BotClearance)
local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotTactics = require(script.Parent.BotTactics)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local MANEUVER = BotCombatConfig.Maneuver
-- Sem espaço para o passo inteiro, como em uma trincheira, tenta-se um menor
local STEP_SCALES = table.freeze({ 1, 0.5 })

type State = {
	_humanoid: Humanoid,
	_root: BasePart,
	_isAgile: boolean,
	_kind: BotTactics.Maneuver?,
	_goal: Vector3?,
	_goalExpiresAt: number,
	_nextGoalAt: number,
	_side: number, -- do último passo de lado: 1 é a direita de quem olha o alvo
	_hasStepped: boolean, -- o recuo e o passinho de quem atira são um só por manobra
}

local random = Random.new()

local BotManeuver = {}
BotManeuver.__index = BotManeuver

export type BotManeuver = typeof(setmetatable({} :: State, BotManeuver))

-- forward aponta para o alvo, na horizontal, e distance é quanto falta até ele
type Chooser = (self: BotManeuver, forward: Vector3, distance: number) -> Vector3?

function BotManeuver.new(humanoid: Humanoid, root: BasePart, isAgile: boolean): BotManeuver
	return setmetatable({
		_humanoid = humanoid,
		_root = root,
		_isAgile = isAgile,
		_kind = nil :: BotTactics.Maneuver?,
		_goal = nil :: Vector3?,
		_goalExpiresAt = 0,
		_nextGoalAt = 0,
		_side = if random:NextInteger(0, 1) == 0 then -1 else 1,
		_hasStepped = false,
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

-- Quase sempre o lado oposto ao do último passo, para o vaivém não ter ritmo certo
local function pickSide(self: BotManeuver): number
	local keepsSide = random:NextNumber() < MANEUVER.KeepSideChance

	return if keepsSide then self._side else -self._side
end

-- De lado e um pouco para a frente ou para trás. Perto demais do alvo, sempre para trás
local function pickStrafe(forward: Vector3, distance: number): (Vector3, Vector3)
	local range = MANEUVER.StrafeDistance
	local length = random:NextNumber(range.Min, range.Max)
	local depth = random:NextNumber(-MANEUVER.StrafeDepth, MANEUVER.StrafeDepth)
	if distance < MANEUVER.CrowdedDistance then
		depth = -math.abs(depth)
	end

	return forward:Cross(Vector3.yAxis) * length, forward * depth * length
end

local function chooseSideways(self: BotManeuver, forward: Vector3, distance: number): Vector3?
	local sideways, inward = pickStrafe(forward, distance)
	local firstSide = pickSide(self)
	for _, scale in STEP_SCALES do
		for _, side in { firstSide, -firstSide } do
			local footing = findFooting(self, (sideways * side + inward) * scale)
			if footing then
				self._side = side
				return footing
			end
		end
	end

	return nil
end

-- Atirando, ele fica onde está. Às vezes, antes, um passinho de lado
local function chooseShuffle(self: BotManeuver, forward: Vector3, _distance: number): Vector3?
	if self._hasStepped then
		return nil
	end

	self._hasStepped = true
	if random:NextNumber() >= MANEUVER.ShuffleChance then
		return nil
	end

	local range = MANEUVER.ShuffleDistance
	local length = random:NextNumber(range.Min, range.Max)

	return findFooting(self, forward:Cross(Vector3.yAxis) * pickSide(self) * length)
end

-- Depois do recuo, ou sem lugar atrás, a recarga continua andando de lado
local function chooseBackward(self: BotManeuver, forward: Vector3, distance: number): Vector3?
	if self._hasStepped then
		return chooseSideways(self, forward, distance)
	end

	self._hasStepped = true
	local offset = -forward * MANEUVER.RetreatDistance

	return findFooting(self, offset)
		or findFooting(self, offset / 2)
		or chooseSideways(self, forward, distance)
end

local function chooseForward(self: BotManeuver, forward: Vector3, distance: number): Vector3?
	local missing = distance - MANEUVER.ApproachDistance
	if missing <= 0 then
		return nil
	end

	return findFooting(self, forward * math.min(missing, MANEUVER.ApproachStep))
end

local CHOOSERS: { [BotTactics.Maneuver]: Chooser } =
	table.freeze({
		Plant = chooseShuffle,
		Strafe = chooseSideways,
		Retreat = chooseBackward,
		Approach = chooseForward,
	} :: { [BotTactics.Maneuver]: Chooser })

local function chooseGoal(self: BotManeuver, kind: BotTactics.Maneuver, focus: Vector3): Vector3?
	local toFocus = flatten(focus - self._root.Position)
	if toFocus.Magnitude == 0 then
		return nil
	end

	return CHOOSERS[kind](self, toFocus.Unit, toFocus.Magnitude)
end

-- Um pouco antes do ponto, pelo que ele anda até a próxima decisão: o MoveTo pararia nele, e o passo
-- seguinte só sairia depois
local function isGoalOver(self: BotManeuver, goal: Vector3, now: number): boolean
	local distance = flatten(goal - self._root.Position).Magnitude
	local stride = self._humanoid.WalkSpeed * BotNavigationConfig.DecisionInterval

	return distance <= MANEUVER.ArrivalDistance + stride or now >= self._goalExpiresAt
end

-- Um pulo de vez em quando, andando de lado, como quem tenta escapar dos tiros
local function tryJump(self: BotManeuver, kind: BotTactics.Maneuver)
	local isGrounded = self._humanoid.FloorMaterial ~= Enum.Material.Air
	local canJump = self._isAgile and kind == "Strafe" and isGrounded
	if canJump and random:NextNumber() < MANEUVER.JumpChance then
		self._humanoid.Jump = true
	end
end

local function startStep(self: BotManeuver, kind: BotTactics.Maneuver, focus: Vector3, now: number)
	local goal = chooseGoal(self, kind, focus)
	if not goal then
		-- Atirando, ou sem lugar para onde andar, ele fica parado
		self._humanoid:MoveTo(self._root.Position)
		self._nextGoalAt = now + MANEUVER.RetryDelay
		return
	end

	self._goal = goal
	self._goalExpiresAt = now + MANEUVER.GoalTimeout
	self._humanoid:MoveTo(goal)
	tryJump(self, kind)
end

-- A cada decisão do navegador, enquanto a intenção for uma destas
function BotManeuver.update(self: BotManeuver, kind: BotTactics.Maneuver, focus: Vector3)
	local now = os.clock()
	if kind ~= self._kind then
		-- Quem começa a atirar no meio de um passo o termina antes de parar, e ele já vale pelo passinho
		local isFinishingStep = kind == "Plant" and self._goal ~= nil
		self._kind = kind
		self._hasStepped = isFinishingStep
		if not isFinishingStep then
			self._goal = nil
		end
		self._nextGoalAt = now
	end

	local goal = self._goal
	if goal and not isGoalOver(self, goal, now) then
		return
	end

	self._goal = nil
	if now >= self._nextGoalAt then
		startStep(self, kind, focus, now)
	end
end

-- A intenção deixou de ser uma manobra. O passo em andamento termina sozinho: parar aqui deixaria o bot
-- imóvel até o caminho novo chegar
function BotManeuver.stop(self: BotManeuver)
	self._kind = nil
	self._goal = nil
end

return BotManeuver
