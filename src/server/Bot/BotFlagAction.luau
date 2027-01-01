--!strict
-- O que um bot faz com as bandeiras durante uma vida, conforme a tarefa dada pelo BotObjective: busca ou
-- devolve uma, leva a inimiga, persegue, escolta ou guarda a própria. Só decide para onde ir e como agir:
-- quem anda é o BotNavigator, e quem atira, o BotCombat. Quem o cria chama Destroy no fim da vida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotEnemies = require(script.Parent.BotEnemies)
local BotFlagConfig = require(ReplicatedStorage.Shared.BotFlagConfig)
local BotGuardPost = require(script.Parent.BotGuardPost)
local BotObjective = require(script.Parent.BotObjective)
local BotProximity = require(script.Parent.BotProximity)
local BotRoutes = require(script.Parent.BotRoutes)
local BotTactics = require(script.Parent.BotTactics)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagHolds = require(script.Parent.Parent.Flag.FlagHolds)
local FlagService = require(script.Parent.Parent.Flag.FlagService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ReachModule = require(script.Parent.Parent.Modules.ReachModule)

local STATES = FlagConfig.States
local ESCORT = BotFlagConfig.Escort
local PLAYER_TURN = BotFlagConfig.PlayerTurn
local ZONE_HALF_SIZE = FlagConfig.Capture.HalfSize - BotFlagConfig.ZoneMargin

export type Options = {
	identity: ParticipantModule.Participant,
	character: Model,
	teamName: string,
	objective: BotObjective.BotObjective,
}

type State = {
	_options: Options,
	_duty: BotTactics.Duty,
	_guardPost: BotGuardPost.BotGuardPost?,
	_playerTurnSince: number?, -- desde quando ele dá a vez a um jogador
}

-- As bandeiras e o bot em uma decisão
type Situation = {
	read position: Vector3,
	read ownFlag: FlagService.Status,
	read enemyFlag: FlagService.Status,
}

local BotFlagAction = {}
BotFlagAction.__index = BotFlagAction

export type BotFlagAction = typeof(setmetatable({} :: State, BotFlagAction))

type Handler = (self: BotFlagAction, situation: Situation) -> BotRoutes.Destination?

function BotFlagAction.new(options: Options): BotFlagAction
	options.objective:enlist(options.identity)

	return setmetatable({
		_options = options,
		_duty = "None" :: BotTactics.Duty,
		_guardPost = nil :: BotGuardPost.BotGuardPost?,
		_playerTurnSince = nil :: number?,
	}, BotFlagAction)
end

local function isInZone(position: Vector3, home: Vector3): boolean
	local offset = position - home

	return math.abs(offset.X) <= ZONE_HALF_SIZE and math.abs(offset.Z) <= ZONE_HALF_SIZE
end

-- Sem parar por causa de ninguém
local function chooseSteadyPace(self: BotFlagAction, position: Vector3): BotTactics.Duty
	local isThreatened =
		BotEnemies.isAnyNear(position, self._options.teamName, BotFlagConfig.CarrierWalkDistance)

	return if isThreatened then "Walk" else "Run"
end

local function carry(self: BotFlagAction, situation: Situation): BotRoutes.Destination
	local position, home = situation.position, situation.ownFlag.home
	-- Na zona, se a própria bandeira estivesse na base, ele já teria pontuado
	self._duty = if isInZone(position, home) then "Wait" else chooseSteadyPace(self, position)

	return { id = "Home", point = home }
end

-- A regra dos bots, além da que vale para todos: conferida ao começar e ao completar o toque
local function canTouch(self: BotFlagAction, flagTeamName: string): boolean
	local options = self._options
	local job = options.objective:getJob(options.identity)
	if flagTeamName == options.teamName then
		return job == "Return"
	end

	local flag = FlagService.getStatus(flagTeamName)

	return (job == "Attack" or job == "Retake")
		and flag ~= nil
		and options.objective:canTake(flag.state)
end

-- Sem ver a bandeira, o toque não começa, e o bot continua chegando perto
local function isTouching(self: BotFlagAction, flagTeamName: string): boolean
	local identity = self._options.identity

	return FlagHolds.isHolding(identity)
		or FlagHolds.start(identity, flagTeamName, function()
			return canTouch(self, flagTeamName)
		end)
end

-- Um jogador do time perto da bandeira inimiga tem a preferência por um tempo
local function isPlayerTurn(self: BotFlagAction, flag: FlagService.Status): boolean
	local teamName = self._options.teamName
	if
		flag.teamName == teamName
		or not BotProximity.isPlayerNear(flag.position, teamName, PLAYER_TURN.Distance)
	then
		self._playerTurnSince = nil
		return false
	end

	local now = os.clock()
	local since = self._playerTurnSince or now
	self._playerTurnSince = since

	return now - since < PLAYER_TURN.Duration
end

-- Vai até uma bandeira parada e a toca
local function visit(
	self: BotFlagAction,
	flag: FlagService.Status,
	position: Vector3
): BotRoutes.Destination
	local touchPoint = flag.position + Vector3.yAxis * FlagConfig.Prompt.Height
	local isAtFlag =
		ReachModule.isNear(self._options.character, touchPoint, BotFlagConfig.TouchDistance)
	-- A cada visita, a vez do jogador recomeça
	if not isAtFlag then
		self._playerTurnSince = nil
	end
	if isAtFlag and isPlayerTurn(self, flag) then
		self._duty = "Wait"
	elseif isAtFlag and isTouching(self, flag.teamName) then
		self._duty = "Touch"
	elseif (flag.position - position).Magnitude <= BotFlagConfig.RushDistance then
		self._duty = chooseSteadyPace(self, position)
	else
		self._duty = "Press"
	end

	return { id = `Flag{flag.teamName}`, point = flag.position }
end

local function attack(self: BotFlagAction, situation: Situation): BotRoutes.Destination?
	local flag = situation.enemyFlag
	-- A caída fica para os chamados a buscá-la
	if flag.state ~= STATES.Base or not self._options.objective:canTake(flag.state) then
		self._duty = "None"
		return nil
	end

	return visit(self, flag, situation.position)
end

local function retake(self: BotFlagAction, situation: Situation): BotRoutes.Destination?
	return visit(self, situation.enemyFlag, situation.position)
end

local function returnOwn(self: BotFlagAction, situation: Situation): BotRoutes.Destination?
	return visit(self, situation.ownFlag, situation.position)
end

-- Até onde o portador está, mesmo sem o ver: o marcador já o mostra a todos. Atirar exige vê-lo
local function chase(self: BotFlagAction, situation: Situation): BotRoutes.Destination?
	self._duty = "Press"

	return { id = "Carrier", point = situation.ownFlag.position }
end

local function escort(self: BotFlagAction, situation: Situation): BotRoutes.Destination?
	local point = situation.enemyFlag.position
	local offset = situation.position - point
	local limit = if self._duty == "Pause" then ESCORT.ResumeDistance else ESCORT.StopDistance
	local isBeside = Vector2.new(offset.X, offset.Z).Magnitude <= limit
	if isBeside then
		self._duty = "Pause"
	elseif chooseSteadyPace(self, situation.position) == "Run" then
		-- Para trás, ele só alcança quem anda correndo
		self._duty = "Run"
	else
		self._duty = "Press"
	end

	return { id = "Ally", point = point, standOff = ESCORT.Distance, usesNearestLane = true }
end

local function defend(self: BotFlagAction, situation: Situation): BotRoutes.Destination?
	local guardPost = self._guardPost or BotGuardPost.new(situation.ownFlag.home)
	self._guardPost = guardPost
	local destination, isPaused = guardPost:update(situation.position)
	self._duty = if isPaused then "Pause" else "None"

	return destination
end

local function stayInMiddle(self: BotFlagAction): BotRoutes.Destination?
	self._duty = "None"

	return nil
end

local HANDLERS: { [BotObjective.Job]: Handler } = table.freeze({
	Return = returnOwn,
	Chase = chase,
	Retake = retake,
	Escort = escort,
	Attack = attack,
	Defend = defend,
	Middle = stayInMiddle,
} :: { [BotObjective.Job]: Handler })

local function decide(self: BotFlagAction, situation: Situation): BotRoutes.Destination?
	local options = self._options
	if situation.enemyFlag.carrier == options.identity then
		return carry(self, situation)
	end

	return HANDLERS[options.objective:getJob(options.identity)](self, situation)
end

-- A cada decisão. Retorna para onde a tarefa leva o bot, ou nil se ele segue para o meio
function BotFlagAction.update(self: BotFlagAction, position: Vector3): BotRoutes.Destination?
	local options = self._options
	local ownFlag = FlagService.getStatus(options.teamName)
	local enemyFlag = FlagService.getStatus(options.objective:getEnemyTeamName())
	local destination = if ownFlag and enemyFlag
		then decide(self, { position = position, ownFlag = ownFlag, enemyFlag = enemyFlag })
		else stayInMiddle(self)
	-- A tarefa mudou no meio do toque
	if self._duty ~= "Touch" then
		FlagHolds.forget(options.identity)
	end

	return destination
end

-- Como a tarefa muda o combate e o movimento agora
function BotFlagAction.getDuty(self: BotFlagAction): BotTactics.Duty
	return self._duty
end

-- O corpo de quem carrega a própria bandeira
function BotFlagAction.findEnemyCarrier(self: BotFlagAction): Model?
	local ownFlag = FlagService.getStatus(self._options.teamName)
	local carrier = if ownFlag then ownFlag.carrier else nil

	return if carrier then ParticipantModule.getCharacter(carrier) else nil
end

function BotFlagAction.Destroy(self: BotFlagAction)
	local options = self._options
	self._duty = "None"
	FlagHolds.forget(options.identity)
	options.objective:dismiss(options.identity)
end

return BotFlagAction
