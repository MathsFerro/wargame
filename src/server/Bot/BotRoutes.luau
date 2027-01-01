--!strict
-- Para onde um bot vai em uma vida: segue a faixa sorteada, parada por parada, até o destino dele ou o
-- meio do mapa, onde circula entre os pontos dela e das vizinhas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotFooting = require(script.Parent.BotFooting)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotRouteStops = require(script.Parent.BotRouteStops)

local MIDDLE_ROWS = BotNavigationConfig.Middle.Rows
local MAX_LEG = BotNavigationConfig.MaxLegDistance
local DESTINATION = BotNavigationConfig.Destination

type Goal = { x: number, z: number }

-- Um lugar fora das paradas. O id diz se ele só se moveu ou se é outro
export type Destination = {
	read id: string,
	read point: Vector3,
	read standOff: number?, -- a que distância parar; nil é a da config
	-- Vai pela faixa mais perto do ponto, e não pela sorteada: quem acompanha alguém não cruza o mapa
	read usesNearestLane: boolean?,
}

-- O que o bot alcançou: um ponto do meio, o destino ou só uma etapa até eles
export type Arrival = "Middle" | "End" | "Stop"

type State = {
	_mapId: string,
	_routes: BotNavigationConfig.MapRoutes,
	_maxRise: number,
	_lane: number,
	_laneOffset: number,
	_destination: Destination?, -- nil é o meio
	_nextShiftAt: number, -- antes disto, um destino que se move não muda a rota
	_hasArrived: boolean, -- ao lugar em que o destino estava
	_stops: { BotRouteStops.Stop }, -- na ordem da viagem; com um destino, a última é ele
	_heading: number, -- o sentido da viagem, em Z
	_stop: number, -- a próxima; sem destino, depois da última o bot está no meio
	_isRerouted: boolean, -- voltando à parada anterior, para chegar ao destino por outra faixa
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

-- A do nível mais perto da altura do ponto e, entre elas, a mais perto em X: quem está no alto de uma
-- encosta é alcançado por cima, e quem está no pé do paredão, pelo campo
local function findNearestLane(self: BotRoutes, point: Vector3): number
	local lanes = self._routes.Lanes
	local nearest, nearestRise, nearestSide = 1, math.huge, math.huge
	for index, lane in lanes do
		local rise, side = math.abs(lane.Level - point.Y), math.abs(lane.X - point.X)
		if rise < nearestRise or (rise == nearestRise and side < nearestSide) then
			nearest, nearestRise, nearestSide = index, rise, side
		end
	end

	return nearest
end

-- Só as do mesmo nível: entre o alto de uma encosta e o campo não há passagem
local function findNeighborLanes(self: BotRoutes): { number }
	local all = self._routes.Lanes
	local level = all[self._lane].Level
	local lanes: { number } = {}
	for _, lane in { self._lane - 1, self._lane + 1 } do
		if all[lane] and all[lane].Level == level then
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

-- As paradas até o destino ou, sem ele, até o meio
local function planStops(self: BotRoutes, position: Vector3)
	local destination = self._destination
	self._stops, self._heading = BotRouteStops.plan(
		self._routes.Rows,
		position.Z,
		if destination then destination.point.Z else nil
	)
	self._stop = 1
	self._isRerouted = false
	self._cutRemaining = math.huge
	if self:isInMiddle() then
		chooseMiddleGoal(self, position)
	end
end

-- nil se o mapa não tem faixas
function BotRoutes.new(mapId: string, position: Vector3, maxRise: number): BotRoutes?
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
		_maxRise = maxRise,
		_lane = 1,
		_laneOffset = 0,
		_destination = nil :: Destination?,
		_nextShiftAt = 0,
		_hasArrived = false,
		_stops = {} :: { BotRouteStops.Stop },
		_heading = 1,
		_stop = 1,
		_isRerouted = false,
		_goal = { x = 0, z = 0 },
		_cutRemaining = math.huge,
		_isPartial = false,
	}, BotRoutes)
	setLane(self, random:NextInteger(1, #routes.Lanes))
	planStops(self, position)

	return self
end

function BotRoutes.isInMiddle(self: BotRoutes): boolean
	return self._stop > #self._stops
end

local function isFinalStop(self: BotRoutes): boolean
	return self._destination ~= nil and self._stop == #self._stops
end

-- Se o caminho até o próximo ponto deve ser tentado antes sem pulos
function BotRoutes.avoidsJumps(self: BotRoutes): boolean
	local stop = self._stops[self._stop]

	return stop ~= nil and stop.avoidsJumps
end

-- A que distância do fim do trecho atual o bot conta como chegado
function BotRoutes.getArrivalDistance(self: BotRoutes): number
	return if isFinalStop(self) and not self._isPartial
		then DESTINATION.ArrivalDistance
		else BotNavigationConfig.ArrivalDistance
end

local function enterNextStop(self: BotRoutes, position: Vector3)
	self._stop += 1
	self._cutRemaining = math.huge
	self._isRerouted = false
	if self:isInMiddle() then
		chooseMiddleGoal(self, position)
	end
end

-- Quem já passou de uma parada não volta até ela
local function skipPassedStops(self: BotRoutes, position: Vector3)
	while not self:isInMiddle() and not isFinalStop(self) and not self._isRerouted do
		local ahead = (self._stops[self._stop].z - position.Z) * self._heading
		if ahead > 0 then
			return
		end
		enterNextStop(self, position)
	end
end

-- Um pouco antes do destino, do lado de onde o bot vem
local function getDestinationGoal(destination: Destination, position: Vector3): Goal
	local point = destination.point
	local standOff = destination.standOff or DESTINATION.StandOff
	local offset = Vector3.new(position.X - point.X, 0, position.Z - point.Z)
	if offset.Magnitude > standOff then
		offset = offset.Unit * standOff
	end

	return { x = point.X + offset.X, z = point.Z + offset.Z }
end

local function getGoal(self: BotRoutes, position: Vector3): Goal
	if self:isInMiddle() then
		return self._goal
	end

	local destination = self._destination
	if destination and isFinalStop(self) then
		return getDestinationGoal(destination, position)
	end

	return {
		x = self._routes.Lanes[self._lane].X + self._laneOffset,
		z = self._stops[self._stop].z,
	}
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

local function findFooting(self: BotRoutes, goal: Vector3): Vector3?
	local destination = self._destination
	if not destination or not isFinalStop(self) or self._isPartial then
		return BotFooting.findNear(goal, self._maxRise)
	end

	local point = destination.point

	return BotFooting.findBeside(
		point,
		Vector3.new(goal.X - point.X, 0, goal.Z - point.Z),
		self._maxRise
	)
end

-- Onde acaba o próximo trecho, no chão. nil se não há lugar ali
function BotRoutes.findTarget(self: BotRoutes, position: Vector3): Vector3?
	skipPassedStops(self, position)

	local goal = getGoal(self, position)
	local offset = Vector3.new(goal.x - position.X, 0, goal.z - position.Z)
	-- Com folga para o ponto alternativo ainda caber no limite
	local reach = MAX_LEG - BotNavigationConfig.Ground.AlternativeDistance
	self._isPartial = offset.Magnitude > MAX_LEG
	if self._isPartial then
		offset = offset.Unit * reach
	end

	local target = findFooting(self, position + offset)
	-- No meio de um trecho, o ponto pode cair em um laguinho: a faixa não tem culpa
	if not target and not self._isPartial and not isFinalStop(self) then
		warnBlockedLane(self)
	end

	return target
end

-- Aproveita um caminho cortado, se do corte até o ponto falta bem menos que em todos os anteriores.
-- Como o que falta só diminui, o bot não fica indo e voltando entre cortes
function BotRoutes.claimCut(self: BotRoutes, pathEnd: Vector3, pathRemaining: number): boolean
	local goal = getGoal(self, pathEnd)
	local remaining = pathRemaining + flatDistance(pathEnd, goal.x, goal.z)
	if remaining > self._cutRemaining - BotNavigationConfig.Paths.MinCutGain then
		return false
	end

	self._cutRemaining = remaining

	return true
end

-- O bot chegou ao fim do trecho
function BotRoutes.advance(self: BotRoutes, position: Vector3): Arrival
	if self._isPartial then
		return "Stop"
	end
	if isFinalStop(self) then
		self._hasArrived = true
		return "End"
	end
	if self:isInMiddle() then
		chooseMiddleGoal(self, position)
		return "Middle"
	end

	enterNextStop(self, position)

	return if self:isInMiddle() then "Middle" else "Stop"
end

local function isSmallShift(self: BotRoutes, current: Destination, point: Vector3): boolean
	-- Quem já chegou e continua longe dele não espera que ele ande tanto
	local minShift = if self._hasArrived then DESTINATION.ArrivalDistance else DESTINATION.MinShift

	return (point - current.point).Magnitude < minShift or os.clock() < self._nextShiftAt
end

-- Um destino que andou, longe dali, não muda o trecho em andamento. Retorna se ele continua valendo
local function replanStops(self: BotRoutes, position: Vector3): boolean
	local current = self._stops[self._stop]
	local wasFinal, cutRemaining = isFinalStop(self), self._cutRemaining
	planStops(self, position)

	local next = self._stops[self._stop]
	local isSameLeg = not wasFinal
		and not isFinalStop(self)
		and current ~= nil
		and next ~= nil
		and current.z == next.z
	if isSameLeg then
		self._cutRemaining = cutRemaining
	end

	return isSameLeg
end

-- Retorna se a rota mudou, e se é porque o destino é outro ou só porque ele andou. nil sem mudança no
-- trecho atual
function BotRoutes.setDestination(
	self: BotRoutes,
	destination: Destination?,
	position: Vector3
): ("New" | "Moved")?
	local current = self._destination
	local isSame = if current and destination
		then current.id == destination.id
		else current == destination
	if
		isSame
		and (not current or not destination or isSmallShift(self, current, destination.point))
	then
		return nil
	end

	self._destination = destination
	self._hasArrived = false
	self._nextShiftAt = os.clock() + DESTINATION.Interval
	if not isSame then
		planStops(self, position)
	elseif replanStops(self, position) then
		return nil
	end
	if destination and destination.usesNearestLane then
		setLane(self, findNearestLane(self, destination.point))
	end

	return if isSame then "Moved" else "New"
end

-- Para uma vizinha. No meio, para outro ponto qualquer, e no último trecho até o destino, de volta à
-- parada anterior, para tentar por outro lado
function BotRoutes.changeLane(self: BotRoutes, position: Vector3)
	if self:isInMiddle() then
		chooseMiddleGoal(self, position)
		return
	end

	if isFinalStop(self) and self._stop > 1 then
		self._stop -= 1
		self._isRerouted = true
	end

	-- Quem saiu do nível da faixa, como ao cair de uma encosta, segue pela de onde está
	local here = findNearestLane(self, position)
	if self._routes.Lanes[here].Level ~= self._routes.Lanes[self._lane].Level then
		setLane(self, here)
		return
	end

	-- Sem vizinha, a mesma faixa com outro desvio
	local lanes = findNeighborLanes(self)
	setLane(self, if #lanes > 0 then lanes[random:NextInteger(1, #lanes)] else self._lane)
end

return BotRoutes
