--!strict
-- Move um bot durante uma vida: a cada decisão, coordena o caminho, a corrida, as pausas, a saída de onde
-- ele travou e os movimentos que o combate pede. Só ele manda no Humanoid. Quem o cria chama Destroy no
-- fim da vida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotFacing = require(script.Parent.BotFacing)
local BotLookout = require(script.Parent.BotLookout)
local BotManeuver = require(script.Parent.BotManeuver)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotPathFollower = require(script.Parent.BotPathFollower)
local BotPlanner = require(script.Parent.BotPlanner)
local BotProgress = require(script.Parent.BotProgress)
local BotRecovery = require(script.Parent.BotRecovery)
local BotRoutes = require(script.Parent.BotRoutes)
local BotSprint = require(script.Parent.BotSprint)
local BotTactics = require(script.Parent.BotTactics)

local MIDDLE = BotNavigationConfig.Middle

export type Options = {
	botId: number,
	teamName: string,
	mapId: string,
	character: Model,
	humanoid: Humanoid,
	root: BasePart,
	-- Pula no meio da luta
	isAgile: boolean,
	-- Chamado enquanto o bot está preso. Retorna se ele vai voltar à base
	tryReturnToBase: () -> boolean,
	-- O que o combate quer agora
	readIntent: () -> BotTactics.Intent,
	-- Atualiza o objetivo do bot. Retorna para onde ele leva, ou nil para o meio
	updateObjective: (position: Vector3) -> BotRoutes.Destination?,
	-- Chamado enquanto algo fecha o caminho até target
	onBlocked: (target: Vector3) -> (),
	-- Chamado a cada decisão. isCalm diz se nada chama o bot, e isStopped, se ele também está parado de
	-- propósito. Retorna para onde ele olha enquanto constrói, ou nil se não constrói
	updateBuild: (isCalm: boolean, isStopped: boolean) -> Vector3?,
}

type State = {
	_options: Options,
	_follower: BotPathFollower.BotPathFollower,
	_progress: BotProgress.BotProgress,
	_planner: BotPlanner.BotPlanner,
	_recovery: BotRecovery.BotRecovery,
	_sprint: BotSprint.BotSprint,
	_maneuver: BotManeuver.BotManeuver,
	_facing: BotFacing.BotFacing,
	_lookout: BotLookout.BotLookout,
	_isManeuvering: boolean,
	_thread: thread?,
	_pauseEnd: number,
	_isPaused: boolean,
	_isAlerted: boolean, -- algo o chamou desde a última decisão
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

	local arrival = self._planner:advance(position)
	-- No fim da rota e ainda sem alcançar o que foi buscar: parado ali, ele está preso
	if arrival == "End" then
		return
	end

	self._progress:restart(position)
	if arrival ~= "Middle" then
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

local function updateDestination(self: BotNavigator, position: Vector3)
	local destination = self._options.updateObjective(position)
	if self._planner:setDestination(destination, position) then
		self._isPaused = false
		self._progress:restart(position)
	end
end

local function dropPath(self: BotNavigator)
	self._planner:cancel()
	self._follower:stop()
	self._sprint:stop()
end

-- Parado de propósito: nenhum relógio de travamento corre
local function stay(self: BotNavigator, position: Vector3)
	self._isManeuvering = false
	dropPath(self)
	self._progress:restart(position)
end

-- Em uma manobra, o caminho é largado, e o travamento não é conferido. Retorna se ela continua
local function updateManeuver(
	self: BotNavigator,
	intent: BotTactics.Intent,
	position: Vector3
): boolean
	local move, focus = intent.move, intent.focus
	if move == "Route" or move == "Advance" or move == "Run" or not focus then
		if self._isManeuvering then
			self._isManeuvering = false
			self._maneuver:stop()
			-- Sem ter aberto a passagem, o bot continua tão preso quanto antes dela
			if not intent.isPassageClosed then
				self._progress:restart(position)
			end
		end
		return false
	end

	if not self._isManeuvering then
		self._isManeuvering = true
		self._isPaused = false
		self._planner:cancel()
		self._follower:clear()
		self._sprint:stop()
	end
	self._maneuver:update(move :: BotTactics.Maneuver, focus)

	return true
end

-- Parado de propósito: esperando em um lugar ou na pausa do meio
local function isIdle(self: BotNavigator, intent: BotTactics.Intent): boolean
	return intent.move == "Stay" or (self._isPaused and intent.move == "Route")
end

-- Ele só começa a construir parado e sem nada para olhar, e larga a obra se algo o chamar. Enquanto
-- constrói, fica no lugar, virado para ela. Retorna se está construindo
local function updateBuild(
	self: BotNavigator,
	intent: BotTactics.Intent,
	position: Vector3
): boolean
	local isCalm = not self._isAlerted
		and intent.focus == nil
		and (intent.move == "Route" or intent.move == "Stay")
	self._isAlerted = false

	local focus = self._options.updateBuild(isCalm, isCalm and isIdle(self, intent))
	if not focus then
		return false
	end

	self._lookout:rest()
	self._facing:update(focus)
	stay(self, position)

	return true
end

-- O corpo vira para o que o combate quer olhar. Parado de propósito e sem nada para olhar, ele vigia o
-- lugar, em vez de ficar imóvel
local function updateFacing(self: BotNavigator, intent: BotTactics.Intent)
	if intent.focus or not isIdle(self, intent) then
		self._lookout:rest()
		self._facing:update(intent.focus)
		return
	end

	self._facing:update(self._lookout:getFocus(), true)
end

local function updateSprint(self: BotNavigator, intent: BotTactics.Intent, position: Vector3)
	if intent.move == "Advance" then
		self._sprint:stop()
		return
	end

	self._sprint:update(position, self._follower:isActive(), intent.move == "Run")
end

-- Retorna se o bot continua andando nesta vida
local function step(self: BotNavigator): boolean
	local options = self._options
	if options.humanoid.Health <= 0 then
		return false
	end

	local position = options.root.Position
	updateDestination(self, position)
	local intent = options.readIntent()
	if updateBuild(self, intent, position) then
		return true
	end
	updateFacing(self, intent)
	if intent.move == "Stay" then
		stay(self, position)
		return true
	end
	if updateManeuver(self, intent, position) then
		return true
	end
	if intent.move == "Advance" then
		self._pauseEnd = 0
	end
	if updatePause(self, position) then
		return true
	end

	local recovery =
		self._progress:update(position, self._follower:isActive(), self._planner:isWaiting())
	if self._progress:isBlocked() then
		self._planner:reportBlocked(options.onBlocked)
	end
	if self._progress:isTrapped() then
		if options.tryReturnToBase() then
			return false
		end
		self._recovery:tryEscape()
	elseif recovery then
		self._recovery:recover(recovery)
	end

	updateSprint(self, intent, position)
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
	local routes = BotRoutes.new(options.mapId, options.root.Position, options.humanoid.JumpHeight)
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
		_maneuver = BotManeuver.new(humanoid, root, options.isAgile),
		_facing = BotFacing.new(options.character, humanoid, root),
		_lookout = BotLookout.new(root),
		_isManeuvering = false,
		_thread = nil :: thread?,
		_pauseEnd = 0,
		_isPaused = false,
		_isAlerted = false,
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

-- Encerra a pausa e a obra em andamento, para o bot não ficar parado levando tiro
function BotNavigator.endPause(self: BotNavigator)
	self._pauseEnd = 0
	self._isAlerted = true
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
