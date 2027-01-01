--!strict
-- Move um bot durante uma vida: a cada decisão, coordena o caminho, a corrida, as pausas e a saída de
-- onde ele travou. Quem o cria chama Destroy no fim da vida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotPathFollower = require(script.Parent.BotPathFollower)
local BotPlanner = require(script.Parent.BotPlanner)
local BotProgress = require(script.Parent.BotProgress)
local BotRecovery = require(script.Parent.BotRecovery)
local BotRoutes = require(script.Parent.BotRoutes)
local BotSprint = require(script.Parent.BotSprint)

local MIDDLE = BotNavigationConfig.Middle

export type Options = {
	botId: number,
	teamName: string,
	mapId: string,
	direction: Vector3, -- da base para o centro
	character: Model,
	humanoid: Humanoid,
	root: BasePart,
	-- Chamado enquanto o bot está preso. Retorna se ele vai voltar à base
	tryReturnToBase: () -> boolean,
}

type State = {
	_options: Options,
	_follower: BotPathFollower.BotPathFollower,
	_progress: BotProgress.BotProgress,
	_planner: BotPlanner.BotPlanner,
	_recovery: BotRecovery.BotRecovery,
	_sprint: BotSprint.BotSprint,
	_thread: thread?,
	_pauseEnd: number,
	_isPaused: boolean,
}

local random = Random.new()

local BotNavigator = {}
BotNavigator.__index = BotNavigator

export type BotNavigator = typeof(setmetatable({} :: State, BotNavigator))

local function arrive(self: BotNavigator, position: Vector3)
	-- Um trecho cortado não é um ponto: os relógios de travamento e de preso continuam
	if self._planner:isCut() then
		return
	end

	self._progress:restart(position)
	if not self._planner:advance(position) then
		return
	end

	self._follower:stop()
	self._sprint:stop()
	self._isPaused = true
	self._pauseEnd = os.clock() + random:NextNumber(MIDDLE.MinPause, MIDDLE.MaxPause)
end

-- Retorna se ainda está em pausa. Ela não conta como travamento
local function updatePause(self: BotNavigator, position: Vector3): boolean
	if not self._isPaused then
		return false
	end
	if os.clock() < self._pauseEnd then
		return true
	end

	self._isPaused = false
	self._progress:restart(position)

	return false
end

-- Retorna se o bot continua andando nesta vida
local function step(self: BotNavigator): boolean
	local options = self._options
	if options.humanoid.Health <= 0 then
		return false
	end

	local position = options.root.Position
	if updatePause(self, position) then
		return true
	end

	local recovery =
		self._progress:update(position, self._follower:isActive(), self._planner:isWaiting())
	if self._progress:isTrapped() then
		if options.tryReturnToBase() then
			return false
		end
		self._recovery:tryEscape()
	elseif recovery then
		self._recovery:recover(recovery)
	end

	self._sprint:update(position, self._follower:isActive())
	if self._recovery:isDetouring() then
		return true
	end
	if not self._follower:isActive() then
		self._planner:request()
		return true
	end

	if not self._planner:isCut() then
		self._progress:reportPath()
	end
	if self._follower:step() then
		arrive(self, position)
	end

	return true
end

-- Com o corpo já no mundo. nil se o mapa não tem faixas
function BotNavigator.new(options: Options): BotNavigator?
	local routes = BotRoutes.new(options.mapId, options.direction, options.humanoid.JumpHeight)
	if not routes then
		return nil
	end

	local humanoid, root = options.humanoid, options.root
	local follower = BotPathFollower.new(humanoid, root)
	local progress = BotProgress.new(root.Position)
	local planner = BotPlanner.new({
		botId = options.botId,
		teamName = options.teamName,
		humanoid = humanoid,
		root = root,
		routes = routes,
		follower = follower,
		progress = progress,
	})
	local self = setmetatable({
		_options = options,
		_follower = follower,
		_progress = progress,
		_planner = planner,
		_recovery = BotRecovery.new(humanoid, root, follower, planner),
		_sprint = BotSprint.new(options.character, humanoid),
		_thread = nil :: thread?,
		_pauseEnd = 0,
		_isPaused = false,
	}, BotNavigator)

	-- Começo sorteado, para as decisões dos bots não caírem no mesmo frame
	local interval = BotNavigationConfig.DecisionInterval
	self._thread = task.delay(random:NextNumber(0, interval), function()
		while step(self) do
			task.wait(interval)
		end
		self._thread = nil
	end)

	return self
end

-- Nunca chamado pela própria thread: a volta à base é agendada em outra
function BotNavigator.Destroy(self: BotNavigator)
	if self._thread then
		task.cancel(self._thread)
		self._thread = nil
	end
	self._planner:cancel()
	self._follower:clear()
	self._sprint:stop()
end

return BotNavigator
