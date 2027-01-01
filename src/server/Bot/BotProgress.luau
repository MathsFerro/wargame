--!strict
-- Mede se um bot está avançando: há quanto tempo está parado no mesmo lugar e se já conta como preso.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)

local BREACH = BotCombatConfig.Breach
local STUCK = BotNavigationConfig.Stuck
local TRAPPED = BotNavigationConfig.Trapped

export type Recovery = "Detour" | "Replan" | "ChangeLane"

-- Em ordem de espera. O desvio se repete depois do novo cálculo: um só nem sempre solta o bot
local STAGES: { { delay: number, recovery: Recovery } } = {
	{ delay = STUCK.DetourDelay, recovery = "Detour" },
	{ delay = STUCK.ReplanDelay, recovery = "Replan" },
	{ delay = STUCK.ReplanDelay + STUCK.DetourDelay, recovery = "Detour" },
	{ delay = STUCK.ReplanDelay + STUCK.DetourDelay * 2, recovery = "Detour" },
	{ delay = STUCK.LaneDelay, recovery = "ChangeLane" },
}

type State = {
	_anchor: Vector3, -- de onde o próximo avanço é medido
	_minAdvance: number, -- a partir de que distância dali o bot avançou
	_stuckTime: number, -- seguindo um caminho, sem avançar
	_searchStart: number, -- desde quando está sem caminho
	_updateTime: number,
	_stage: number, -- quantas etapas já foram pedidas desde o último avanço
	_area: Vector3,
	_areaTime: number,
	_arrivalTime: number,
	_pathTime: number, -- a última vez com um caminho válido
	_laneChangeTime: number?, -- a última troca de faixa pedida desde a última chegada
}

local BotProgress = {}
BotProgress.__index = BotProgress

export type BotProgress = typeof(setmetatable({} :: State, BotProgress))

-- Pular no lugar não é avançar
local function flatDistance(first: Vector3, second: Vector3): number
	return Vector2.new(first.X - second.X, first.Z - second.Z).Magnitude
end

function BotProgress.new(position: Vector3): BotProgress
	local now = os.clock()

	return setmetatable({
		_anchor = position,
		_minAdvance = STUCK.MinAdvance,
		_stuckTime = 0,
		_searchStart = now,
		_updateTime = now,
		_stage = 0,
		_area = position,
		_areaTime = now,
		_arrivalTime = now,
		_pathTime = now,
		_laneChangeTime = nil :: number?,
	}, BotProgress)
end

local function resetAnchor(self: BotProgress, position: Vector3)
	self._anchor = position
	self._minAdvance = STUCK.MinAdvance
	self._stuckTime = 0
	self._stage = 0
end

-- Chegou a um ponto ou voltou de uma pausa: nada do que passou conta
function BotProgress.restart(self: BotProgress, position: Vector3)
	local now = os.clock()
	resetAnchor(self, position)
	self._searchStart = now
	self._updateTime = now
	self._area = position
	self._areaTime = now
	self._arrivalTime = now
	self._pathTime = now
	self._laneChangeTime = nil
end

function BotProgress.reportPath(self: BotProgress)
	self._pathTime = os.clock()
end

-- Sem caminho, a espera na fila não é travamento: só falhas repetidas levam a outra faixa, e nunca com
-- um pedido em andamento, que perderia o lugar na fila
local function updateSearch(self: BotProgress, now: number, isWaiting: boolean): Recovery?
	if isWaiting or now - self._searchStart < STUCK.LaneDelay then
		return nil
	end

	self._searchStart = now

	return "ChangeLane"
end

local function startStage(self: BotProgress, position: Vector3): Recovery
	self._stage += 1
	local recovery = STAGES[self._stage].recovery
	if recovery == "Detour" then
		-- O desvio e a volta dele não são avanço: sem isto, zerariam a contagem, e as próximas etapas
		-- nunca chegariam
		self._anchor = position
		self._minAdvance = STUCK.MinAdvance + STUCK.DetourDistance
	end
	if self._stage >= #STAGES then
		resetAnchor(self, position)
	end

	return recovery
end

-- A etapa que acabou de vencer, uma vez cada. Depois da última, a contagem recomeça. Entre um caminho
-- e outro a contagem para, sem voltar ao começo
local function findRecovery(
	self: BotProgress,
	position: Vector3,
	isFollowing: boolean,
	isWaiting: boolean
): Recovery?
	local now = os.clock()
	local elapsed = now - self._updateTime
	self._updateTime = now
	if flatDistance(position, self._area) > TRAPPED.AreaRadius then
		self._area = position
		self._areaTime = now
	end
	if flatDistance(position, self._anchor) >= self._minAdvance then
		resetAnchor(self, position)
	end
	if not isFollowing then
		return updateSearch(self, now, isWaiting)
	end

	self._searchStart = now
	self._stuckTime += elapsed
	if self._stuckTime < STAGES[self._stage + 1].delay then
		return nil
	end

	return startStage(self, position)
end

function BotProgress.update(
	self: BotProgress,
	position: Vector3,
	isFollowing: boolean,
	isWaiting: boolean
): Recovery?
	local recovery = findRecovery(self, position, isFollowing, isWaiting)
	if recovery == "ChangeLane" then
		self._laneChangeTime = os.clock()
	end

	return recovery
end

-- Há tanto tempo sem chegar a nenhum ponto, e sem caminho válido ou sem sair da área
local function isStalled(self: BotProgress, delay: number): boolean
	local limit = os.clock() - delay

	return self._arrivalTime <= limit and (self._pathTime <= limit or self._areaTime <= limit)
end

function BotProgress.isTrapped(self: BotProgress): boolean
	return isStalled(self, TRAPPED.Delay)
end

-- Se algo parece fechar a passagem: nem outra faixa resolveu
function BotProgress.isBlocked(self: BotProgress): boolean
	local laneChangeTime = self._laneChangeTime

	return laneChangeTime ~= nil
		and os.clock() - laneChangeTime >= BREACH.LaneChangeDelay
		and isStalled(self, BREACH.StalledDelay)
end

return BotProgress
