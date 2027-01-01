--!strict
-- Para onde um bot vai em uma vida: segue a faixa sorteada, parada por parada, até o meio do mapa, e
-- lá circula entre os pontos dela e das vizinhas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local GROUND = BotNavigationConfig.Ground
local MIDDLE_ROWS = BotNavigationConfig.Middle.Rows
local MAX_LEG = BotNavigationConfig.MaxLegDistance

local SIDES = table.freeze({ Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis })

type Goal = { x: number, z: number }

type State = {
	_mapId: string,
	_routes: BotNavigationConfig.MapRoutes,
	_baseSign: number, -- de que lado do centro fica a base, em Z
	_maxRise: number,
	_lane: number,
	_laneOffset: number,
	_row: number, -- a próxima parada; depois da última, o bot está no meio
	_goal: Goal, -- só no meio
	_cutRemaining: number, -- o que faltava até o ponto no melhor trecho cortado já aproveitado
	_isPartial: boolean, -- o último trecho pedido acaba antes do ponto
}

local random = Random.new()
-- Faixas já avisadas no console, para o aviso não se repetir a cada tentativa
local warned: { [string]: true } = {}

local BotRoutes = {}
BotRoutes.__index = BotRoutes

export type BotRoutes = typeof(setmetatable({} :: State, BotRoutes))

local function flatDistance(position: Vector3, x: number, z: number): number
	return Vector2.new(position.X - x, position.Z - z).Magnitude
end

local function setLane(self: BotRoutes, lane: number)
	local spread = self._routes.Lanes[lane].Spread
	self._lane = lane
	self._cutRemaining = math.huge
	self._laneOffset = random:NextNumber(-spread, spread)
end

-- direction é a do nascimento, da base para o centro. nil se o mapa não tem faixas
function BotRoutes.new(mapId: string, direction: Vector3, maxRise: number): BotRoutes?
	local routes = BotNavigationConfig.Routes[mapId]
	if not routes then
		if not warned[mapId] then
			warned[mapId] = true
			warn(`[Bot] o mapa {mapId} não tem faixas no BotNavigationConfig: os bots não andam`)
		end
		return nil
	end

	local self = setmetatable({
		_mapId = mapId,
		_routes = routes,
		_baseSign = -math.sign(direction.Z),
		_maxRise = maxRise,
		_lane = 1,
		_laneOffset = 0,
		_row = 1,
		_goal = { x = 0, z = 0 },
		_cutRemaining = math.huge,
		_isPartial = false,
	}, BotRoutes)
	setLane(self, random:NextInteger(1, #routes.Lanes))

	return self
end

function BotRoutes.isInMiddle(self: BotRoutes): boolean
	return self._row > #self._routes.Rows
end

-- Se o caminho até o próximo ponto deve ser tentado antes sem pulos
function BotRoutes.avoidsJumps(self: BotRoutes): boolean
	local row = self._routes.Rows[self._row]

	return row ~= nil and row.AvoidsJumps == true
end

local function findNeighborLanes(self: BotRoutes): { number }
	local lanes: { number } = {}
	for _, lane in { self._lane - 1, self._lane + 1 } do
		if self._routes.Lanes[lane] then
			table.insert(lanes, lane)
		end
	end

	return lanes
end

-- Outro ponto do meio, na faixa atual ou em uma vizinha, que caiba em um trecho
local function chooseMiddleGoal(self: BotRoutes, position: Vector3)
	local lanes = findNeighborLanes(self)
	table.insert(lanes, self._lane)

	local options: { { lane: number, z: number } } = {}
	for _, lane in lanes do
		for _, z in MIDDLE_ROWS do
			local distance = flatDistance(position, self._routes.Lanes[lane].X, z)
			-- O ponto em que ele já está fica a menos que o desvio da faixa
			local isHere = distance
				<= self._routes.Lanes[lane].Spread + BotNavigationConfig.ArrivalDistance
			if not isHere and distance <= MAX_LEG then
				table.insert(options, { lane = lane, z = z })
			end
		end
	end

	local option = if #options > 0
		then options[random:NextInteger(1, #options)]
		else { lane = self._lane, z = 0 }
	setLane(self, option.lane)
	self._goal = { x = self._routes.Lanes[option.lane].X + self._laneOffset, z = option.z }
end

local function enterNextRow(self: BotRoutes, position: Vector3)
	self._row += 1
	self._cutRemaining = math.huge
	if self:isInMiddle() then
		chooseMiddleGoal(self, position)
	end
end

-- Quem já passou de uma parada não volta até ela
local function skipPassedRows(self: BotRoutes, position: Vector3)
	local distance = position.Z * self._baseSign
	while not self:isInMiddle() and distance <= self._routes.Rows[self._row].Distance do
		enterNextRow(self, position)
	end
end

local function getGoal(self: BotRoutes): Goal
	local row = self._routes.Rows[self._row]
	if not row then
		return self._goal
	end

	return {
		x = self._routes.Lanes[self._lane].X + self._laneOffset,
		z = row.Distance * self._baseSign,
	}
end

local function findGround(position: Vector3): Vector3?
	local result = SceneryModule.castRay(
		Vector3.new(position.X, GROUND.ProbeHeight, position.Z),
		-Vector3.yAxis * (GROUND.ProbeHeight + 1)
	)

	return if result then result.Position else nil
end

-- O alto de um tronco ou de uma parede não serve: em volta dele, o chão está bem mais baixo
local function findStanding(self: BotRoutes, position: Vector3): Vector3?
	local ground = findGround(position)
	if not ground then
		return nil
	end

	for _, side in SIDES do
		local around = findGround(position + side * GROUND.BodyRadius)
		if not around or math.abs(around.Y - ground.Y) > self._maxRise then
			return nil
		end
	end

	return ground
end

-- O ponto ou, com ele ocupado, um ao lado
local function findStandingNear(self: BotRoutes, position: Vector3): Vector3?
	local standing = findStanding(self, position)
	if standing then
		return standing
	end

	for _, side in SIDES do
		standing = findStanding(self, position + side * GROUND.AlternativeDistance)
		if standing then
			return standing
		end
	end

	return nil
end

local function warnBlockedLane(self: BotRoutes)
	local lane = self._routes.Lanes[self._lane].X
	local key = `{self._mapId}:{lane}`
	if warned[key] then
		return
	end

	warned[key] = true
	warn(`[Bot] a faixa X = {lane} do mapa {self._mapId} tem um ponto sem lugar para ficar em pé`)
end

-- Onde acaba o próximo trecho, no chão. nil se não há lugar ali
function BotRoutes.findTarget(self: BotRoutes, position: Vector3): Vector3?
	skipPassedRows(self, position)

	local goal = getGoal(self)
	local offset = Vector3.new(goal.x - position.X, 0, goal.z - position.Z)
	-- Com folga para o ponto alternativo ainda caber no limite
	local reach = MAX_LEG - GROUND.AlternativeDistance
	self._isPartial = offset.Magnitude > MAX_LEG
	if self._isPartial then
		offset = offset.Unit * reach
	end

	local target = findStandingNear(self, position + offset)
	if not target then
		warnBlockedLane(self)
	end

	return target
end

-- Aproveita um caminho cortado, se do corte até o ponto falta bem menos que em todos os anteriores.
-- Como o que falta só diminui, o bot não fica indo e voltando entre cortes
function BotRoutes.claimCut(self: BotRoutes, pathEnd: Vector3, pathRemaining: number): boolean
	local goal = getGoal(self)
	local remaining = pathRemaining + flatDistance(pathEnd, goal.x, goal.z)
	if remaining > self._cutRemaining - BotNavigationConfig.Paths.MinCutGain then
		return false
	end

	self._cutRemaining = remaining

	return true
end

-- O bot chegou ao fim do trecho. Retorna se ali era um ponto do meio
function BotRoutes.advance(self: BotRoutes, position: Vector3): boolean
	if self._isPartial then
		return false
	end

	if self:isInMiddle() then
		chooseMiddleGoal(self, position)
		return true
	end

	enterNextRow(self, position)

	return self:isInMiddle()
end

-- Para uma vizinha. No meio, para outro ponto qualquer
function BotRoutes.changeLane(self: BotRoutes, position: Vector3)
	if self:isInMiddle() then
		chooseMiddleGoal(self, position)
		return
	end

	local lanes = findNeighborLanes(self)
	if #lanes > 0 then
		setLane(self, lanes[random:NextInteger(1, #lanes)])
	end
end

return BotRoutes
