--!strict
-- Decide e pede o próximo caminho de um bot durante uma vida: para onde, com ou sem pulos, e o que
-- aproveitar do resultado. Quem o cria chama cancel no fim da vida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotClearance = require(script.Parent.BotClearance)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotPathCheck = require(script.Parent.BotPathCheck)
local BotPathFollower = require(script.Parent.BotPathFollower)
local BotPathQueue = require(script.Parent.BotPathQueue)
local BotPathSeals = require(script.Parent.BotPathSeals)
local BotProgress = require(script.Parent.BotProgress)
local BotRoutes = require(script.Parent.BotRoutes)

local PATHS = BotNavigationConfig.Paths

export type Options = {
	botId: number,
	teamName: string,
	humanoid: Humanoid,
	root: BasePart,
	routes: BotRoutes.BotRoutes,
	follower: BotPathFollower.BotPathFollower,
	progress: BotProgress.BotProgress,
}

type State = {
	_options: Options,
	_ticket: BotPathQueue.Ticket?,
	_target: Vector3?, -- até onde ia o último caminho pedido
	-- Trocado a cada falha até o próximo ponto; nil deixa a escolha com a parada
	_canJump: boolean?,
	_nextRequestTime: number,
	_isCut: boolean, -- o caminho atual acaba antes de um pulo alto demais
}

local BotPlanner = {}
BotPlanner.__index = BotPlanner

export type BotPlanner = typeof(setmetatable({} :: State, BotPlanner))

function BotPlanner.new(options: Options): BotPlanner
	return setmetatable({
		_options = options,
		_ticket = nil :: BotPathQueue.Ticket?,
		_target = nil :: Vector3?,
		_canJump = nil :: boolean?,
		_nextRequestTime = 0,
		_isCut = false,
	}, BotPlanner)
end

function BotPlanner.isWaiting(self: BotPlanner): boolean
	return self._ticket ~= nil
end

function BotPlanner.isCut(self: BotPlanner): boolean
	return self._isCut
end

function BotPlanner.cancel(self: BotPlanner)
	if self._ticket then
		BotPathQueue.cancel(self._ticket)
		self._ticket = nil
	end
end

local function canJumpNow(self: BotPlanner): boolean
	if self._canJump ~= nil then
		return self._canJump
	end

	return not self._options.routes:avoidsJumps()
end

-- O outro modo é tentado em seguida: com pulos, o caminho pode dar em um muro alto demais; sem eles,
-- falta como subir um degrau
local function onPathFailed(self: BotPlanner)
	self._canJump = not canJumpNow(self)
	if self._options.progress:isTrapped() then
		self._nextRequestTime = os.clock() + BotNavigationConfig.Trapped.RetryInterval
	end
end

-- Se o trecho até lastIndex leva o bot para mais perto do ponto do que qualquer outro já aproveitado
local function isCutWorthwhile(
	self: BotPlanner,
	waypoints: { PathWaypoint },
	lastIndex: number
): boolean
	local cutEnd = waypoints[lastIndex].Position
	local offset = cutEnd - self._options.root.Position
	if Vector2.new(offset.X, offset.Z).Magnitude < PATHS.MinCutGain then
		return false
	end

	local remaining = 0
	for index = lastIndex + 1, #waypoints do
		remaining += (waypoints[index].Position - waypoints[index - 1].Position).Magnitude
	end

	return self._options.routes:claimCut(waypoints[#waypoints].Position, remaining)
end

local function onPathComputed(self: BotPlanner, path: Path?)
	self._ticket = nil
	if not path then
		onPathFailed(self)
		return
	end

	local waypoints = path:GetWaypoints()
	-- O caminho atravessava uma parede que o cálculo não viu. Agora ele a vê, e o próximo pedido é igual
	if BotPathSeals.seal(waypoints) then
		path:Destroy()
		return
	end

	local lastIndex = BotPathCheck.findLastReachable(waypoints, self._options.humanoid.JumpHeight)
	local isCut = lastIndex < #waypoints
	if #waypoints == 0 or (isCut and not isCutWorthwhile(self, waypoints, lastIndex)) then
		path:Destroy()
		onPathFailed(self)
		return
	end

	self._isCut = isCut
	local arrivalDistance = if isCut
		then BotNavigationConfig.ArrivalDistance
		else self._options.routes:getArrivalDistance()
	self._options.follower:start(path, table.move(waypoints, 1, lastIndex, 1, {}), arrivalDistance)
end

function BotPlanner.changeLane(self: BotPlanner)
	self:cancel()
	self._options.follower:stop()
	self._options.routes:changeLane(self._options.root.Position)
	self._canJump = nil
end

-- Tenta outra faixa já, mantendo o modo de pulo, para as tentativas alternarem entre os dois
function BotPlanner.retry(self: BotPlanner)
	local canJump = self._canJump
	self:changeLane()
	self._canJump = canJump
	self._nextRequestTime = 0
end

function BotPlanner.request(self: BotPlanner)
	local options = self._options
	-- No ar, o cálculo partiria de um ponto qualquer
	local isEarly = os.clock() < self._nextRequestTime
	if self._ticket or isEarly or not options.follower:isGrounded() then
		return
	end

	local target = options.routes:findTarget(options.root.Position)
	if not target then
		self:changeLane()
		self._nextRequestTime = os.clock() + PATHS.BotInterval
		return
	end

	self._target = target
	self._ticket = BotPathQueue.request({
		botId = options.botId,
		teamName = options.teamName,
		from = BotClearance.findPathStart(options.root.Position),
		to = target,
		canJump = canJumpNow(self),
	}, function(path)
		onPathComputed(self, path)
	end)
end

-- Algo fecha o caminho: avisa até onde ele ia
function BotPlanner.reportBlocked(self: BotPlanner, onBlocked: (target: Vector3) -> ())
	if self._target then
		onBlocked(self._target)
	end
end

-- nil é o meio do mapa. Retorna se o bot passou a ir para outro lugar
function BotPlanner.setDestination(
	self: BotPlanner,
	destination: BotRoutes.Destination?,
	position: Vector3
): boolean
	local change = self._options.routes:setDestination(destination, position)
	if not change then
		return false
	end

	self:cancel()
	self._options.follower:stop()
	self._canJump = nil
	self._isCut = false
	self._nextRequestTime = 0

	return change == "New"
end

-- O bot chegou ao fim do trecho
function BotPlanner.advance(self: BotPlanner, position: Vector3): BotRoutes.Arrival
	self._canJump = nil

	return self._options.routes:advance(position)
end

return BotPlanner
