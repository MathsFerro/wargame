--!strict
-- Como um bot quer se mover por causa do combate. É só uma intenção: quem manda no Humanoid é o
-- BotNavigator.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local BotFlagConfig = require(ReplicatedStorage.Shared.BotFlagConfig)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)

local DECISION_INTERVAL = BotNavigationConfig.DecisionInterval
local STANDOFF = BotCombatConfig.Standoff
local PRESS = BotFlagConfig.Press

-- Largam o caminho. Plant fica onde está, atirando, e Approach vai em linha reta até a distância de
-- abrir uma passagem
export type Maneuver = "Plant" | "Strafe" | "Retreat" | "Approach"

-- Route é a rota de sempre; Advance, a rota sem correr, e Run, correndo em qualquer lugar. Em Stay ele
-- fica parado de propósito, o que não conta como travamento
export type Move = "Route" | "Advance" | "Run" | "Stay" | Maneuver

-- O que a bandeira exige do bot. Touch segura o toque, sem atirar; Run e Walk não param por nada, só
-- Walk atirando; Wait espera parado, atirando; Press para pouco em cada luta; Pause fica onde está
-- enquanto não há luta
export type Duty = "None" | "Touch" | "Run" | "Walk" | "Wait" | "Press" | "Pause"

export type Intent = {
	read move: Move,
	read focus: Vector3?, -- para onde o corpo fica virado
	read isPassageClosed: boolean?, -- ele desistiu de abrir a passagem, que continua fechada
}

export type Situation = {
	duty: Duty,
	position: Vector3,
	targetPoint: Vector3?,
	isInRange: boolean, -- se a arma alcança o alvo
	isFiring: boolean, -- no meio de uma rajada
	isReloading: boolean,
	memoryPoint: Vector3?, -- onde o último alvo sumiu
	breachPoint: Vector3?, -- da construção que fecha a passagem
	hasGivenUpBreach: boolean,
}

type State = {
	_isAgile: boolean,
	_fruitlessSince: number, -- desde quando atira no alvo sem causar dano
	_heldPoint: Vector3?, -- em volta de onde ele luta
	_heldTime: number, -- somado ali, só em luta
	_lastHeldAt: number,
	_routeUntil: number,
	_stoppedTime: number, -- somado na luta atual
	_lastFightAt: number,
}

local ROUTE: Intent = table.freeze({ move = "Route" :: Move })
local STAY: Intent = table.freeze({ move = "Stay" :: Move })
local CLOSED_ROUTE: Intent = table.freeze({ move = "Route" :: Move, isPassageClosed = true })

-- Aqui ele nunca para nem recua por causa de um inimigo
local DUTY_MOVES: { [Duty]: Move } = table.freeze({
	Touch = "Stay",
	Run = "Run",
	Walk = "Advance",
	Wait = "Stay",
} :: { [Duty]: Move })

local BotTactics = {}
BotTactics.__index = BotTactics

export type BotTactics = typeof(setmetatable({} :: State, BotTactics))

function BotTactics.new(isAgile: boolean): BotTactics
	return setmetatable({
		_isAgile = isAgile,
		_fruitlessSince = math.huge,
		_heldPoint = nil :: Vector3?,
		_heldTime = 0,
		_lastHeldAt = 0,
		_routeUntil = 0,
		_stoppedTime = 0,
		_lastFightAt = 0,
	}, BotTactics)
end

-- Um alvo novo, em que ele pode atirar a partir de readyAt, ou um acerto no atual
function BotTactics.restartStandoff(self: BotTactics, readyAt: number)
	self._fruitlessSince = readyAt
end

-- A cada decisão em luta. O intervalo entre duas lutas no mesmo lugar não conta
local function updateHeldTime(self: BotTactics, position: Vector3, now: number)
	local heldPoint = self._heldPoint
	local elapsed = now - self._lastHeldAt
	self._lastHeldAt = now
	if not heldPoint or (position - heldPoint).Magnitude > STANDOFF.Radius then
		self._heldPoint = position
		self._heldTime = 0
	elseif elapsed < 2 * DECISION_INTERVAL then
		self._heldTime += elapsed
	end
end

-- Há muito tempo atirando sem resultado ou no mesmo lugar, ele volta à rota por um tempo, para dois bots
-- não ficarem travados um no outro
local function isLeavingStandoff(self: BotTactics, now: number): boolean
	local isFruitless = now - self._fruitlessSince >= STANDOFF.Delay
	if isFruitless or self._heldTime >= STANDOFF.Delay then
		self._routeUntil = now + STANDOFF.RouteDuration
		self._fruitlessSince = math.max(self._fruitlessSince, self._routeUntil)
		self._heldTime = 0
	end

	return now < self._routeUntil
end

-- Quem alcança o alvo para para atirar e anda de lado entre uma rajada e outra; quem não alcança segue
-- a rota
local function chooseMove(self: BotTactics, situation: Situation): Move
	if not situation.isInRange then
		return "Advance"
	end
	if situation.isFiring then
		return "Plant"
	end

	return if self._isAgile and situation.isReloading then "Retreat" else "Strafe"
end

-- Uma construção inimiga no caminho ainda precisa ser aberta. Correndo, ele olha para onde vai
local function decideDuty(situation: Situation, move: Move): Intent
	if situation.breachPoint and move ~= "Stay" then
		return { move = "Approach", focus = situation.breachPoint }
	end

	return {
		move = move,
		focus = if move == "Run" then nil else situation.targetPoint,
		isPassageClosed = situation.hasGivenUpBreach,
	}
end

-- Perdido o alvo, ele segue a rota de olho em onde o viu. Quem espera em um lugar continua nele
local function watch(situation: Situation): Intent?
	local memoryPoint = situation.memoryPoint
	if not memoryPoint then
		return nil
	end

	return { move = if situation.duty == "Pause" then "Stay" else "Advance", focus = memoryPoint }
end

local function decideFight(self: BotTactics, situation: Situation, now: number): Intent?
	local targetPoint = situation.targetPoint
	if not targetPoint then
		return watch(situation)
	end

	updateHeldTime(self, situation.position, now)
	if isLeavingStandoff(self, now) then
		return { move = "Advance", focus = targetPoint }
	end

	return { move = chooseMove(self, situation), focus = targetPoint }
end

-- Parou o bastante nesta luta: avança pela rota, atirando em quem vê. Até lá, luta sem recuar
local function press(self: BotTactics, fight: Intent, now: number): Intent
	local elapsed = now - self._lastFightAt
	self._lastFightAt = now
	if elapsed >= PRESS.CalmDelay then
		self._stoppedTime = 0
	elseif fight.move ~= "Advance" then
		self._stoppedTime += elapsed
	end

	if self._stoppedTime >= PRESS.MaxStop then
		return { move = "Advance", focus = fight.focus }
	end

	return if fight.move == "Retreat" then { move = "Strafe", focus = fight.focus } else fight
end

function BotTactics.decide(self: BotTactics, situation: Situation, now: number): Intent
	local duty = situation.duty
	local dutyMove = DUTY_MOVES[duty]
	if dutyMove then
		return decideDuty(situation, dutyMove)
	end

	local fight = decideFight(self, situation, now)
	if fight then
		return if duty == "Press" then press(self, fight, now) else fight
	end
	if duty == "Pause" then
		return STAY
	end
	if situation.breachPoint then
		return { move = "Approach", focus = situation.breachPoint }
	end

	return if situation.hasGivenUpBreach then CLOSED_ROUTE else ROUTE
end

return BotTactics
