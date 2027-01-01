--!strict
-- O que cada bot de um time faz pela partida: o papel com que nasce e, acima dele, a tarefa que uma
-- bandeira fora da base pede. Só informa: quem age é o BotFlagAction.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local BotFlagConfig = require(ReplicatedStorage.Shared.BotFlagConfig)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagHolds = require(script.Parent.Parent.Flag.FlagHolds)
local FlagService = require(script.Parent.Parent.Flag.FlagService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local STATES = FlagConfig.States
local ROLES = BotFlagConfig.Roles
local ERRANDS = BotFlagConfig.Errands
local LIMITS = BotFlagConfig.TakeLimits

type Participant = ParticipantModule.Participant

export type Role = "Attack" | "Defend" | "Middle"
export type Errand = "Return" | "Chase" | "Retake" | "Escort"
export type Job = Role | Errand

-- Um bot vivo
type Member = { read identity: Participant, read role: Role, errand: Errand? }

-- Uma tarefa que o time precisa cumprir agora, e com quantos bots
type Demand = {
	read errand: Errand,
	read count: number,
	read point: Vector3,
	read maxDistance: number,
}

type State = {
	_teamName: string,
	_enemyTeamName: string,
	_size: number, -- quantos bots o time tem, vivos ou não
	_members: { [Participant]: Member },
	_roundStartedAt: number,
	_lastCaptureAt: number, -- feita por um bot do time
	_awaySince: number?, -- desde quando a própria bandeira está fora da base
}

local BotObjective = {}
BotObjective.__index = BotObjective

export type BotObjective = typeof(setmetatable({} :: State, BotObjective))

local function findEnemyTeamName(teamName: string): string
	for _, settings in TeamConfig.Teams do
		if settings.Name ~= teamName then
			return settings.Name
		end
	end

	error(`[Bot] o time {teamName} não tem adversário`)
end

function BotObjective.new(teamName: string): BotObjective
	return setmetatable({
		_teamName = teamName,
		_enemyTeamName = findEnemyTeamName(teamName),
		_size = 0,
		_members = {} :: { [Participant]: Member },
		_roundStartedAt = os.clock(),
		_lastCaptureAt = -math.huge,
		_awaySince = nil :: number?,
	}, BotObjective)
end

function BotObjective.getEnemyTeamName(self: BotObjective): string
	return self._enemyTeamName
end

-- Os papéis são repartidos por este total, e não só pelos vivos
function BotObjective.setSize(self: BotObjective, size: number)
	self._size = size
end

-- Nada da partida anterior vale para a nova
function BotObjective.startRound(self: BotObjective)
	table.clear(self._members)
	self._roundStartedAt = os.clock()
	self._lastCaptureAt = -math.huge
	self._awaySince = nil
end

function BotObjective.reportCapture(self: BotObjective)
	self._lastCaptureAt = os.clock()
end

-- Há sempre alguém no ataque e, com dois bots ou mais, na defesa
local function countWanted(size: number): { [Role]: number }
	local attack = math.max(math.round(size * ROLES.Attack), 1)
	local defend = if size >= 2 then math.max(math.round(size * ROLES.Defend), 1) else 0

	return { Attack = attack, Defend = defend, Middle = size - attack - defend }
end

-- O papel que mais falta entre os vivos
local function pickRole(self: BotObjective): Role
	local missing = countWanted(self._size)
	for _, member in self._members do
		missing[member.role] -= 1
	end

	local picked: Role = "Attack"
	for role, count in missing do
		if count > missing[picked] then
			picked = role
		end
	end

	return picked
end

-- Um bot nasceu. Quem o chama também chama dismiss no fim da vida dele
function BotObjective.enlist(self: BotObjective, identity: Participant)
	self._members[identity] = { identity = identity, role = pickRole(self), errand = nil }
end

function BotObjective.dismiss(self: BotObjective, identity: Participant)
	self._members[identity] = nil
end

local function isLeaving(identity: Participant): boolean
	return identity:GetAttribute(BotConfig.Attributes.Leaving) == true
end

-- Quem está dando a vaga a um jogador não começa nada com as bandeiras
function BotObjective.getJob(self: BotObjective, identity: Participant): Job
	local member = self._members[identity]
	if not member or isLeaving(identity) then
		return "Middle"
	end

	return member.errand or member.role
end

local function isAnyPlayerPlaying(): boolean
	for _, settings in TeamConfig.Teams do
		local team = Teams:FindFirstChild(settings.Name)
		if team and team:IsA("Team") and #team:GetPlayers() > 0 then
			return true
		end
	end

	return false
end

-- Se um bot do time pode pegar a bandeira inimiga agora. Sem ninguém jogando, a partida não anda; e, na
-- base, os tempos impedem que os bots a decidam sozinhos cedo demais
function BotObjective.canTake(self: BotObjective, flagState: string): boolean
	if not isAnyPlayerPlaying() then
		return false
	end
	if flagState ~= STATES.Base then
		return flagState == STATES.Dropped
	end

	local now = os.clock()

	return now - self._roundStartedAt >= LIMITS.MatchStartDelay
		and now - self._lastCaptureAt >= LIMITS.CaptureCooldown
end

local function countChasers(self: BotObjective): number
	local awaySince = self._awaySince
	local isImpasse = awaySince ~= nil and os.clock() - awaySince >= ERRANDS.ImpasseDelay

	return if isImpasse then ERRANDS.ImpasseChasers else ERRANDS.Chasers
end

-- Em ordem de prioridade
local function listDemands(
	self: BotObjective,
	ownFlag: FlagService.Status,
	enemyFlag: FlagService.Status
): { Demand }
	local demands: { Demand } = {}
	local function add(errand: Errand, count: number, point: Vector3, maxDistance: number?)
		table.insert(demands, {
			errand = errand,
			count = count,
			point = point,
			maxDistance = maxDistance or math.huge,
		})
	end

	if ownFlag.state == STATES.Dropped then
		add("Return", ERRANDS.Returners, ownFlag.position)
	elseif ownFlag.state == STATES.Carried then
		add("Chase", countChasers(self), ownFlag.position)
	end

	local carrier = enemyFlag.carrier
	if enemyFlag.state == STATES.Dropped and self:canTake(enemyFlag.state) then
		add("Retake", ERRANDS.Retakers, enemyFlag.position)
	elseif carrier and not ParticipantModule.isBot(carrier) then
		add("Escort", ERRANDS.Escorts, enemyFlag.position, ERRANDS.EscortRange)
	end

	return demands
end

-- math.huge para quem está sem corpo
local function getDistance(identity: Participant, point: Vector3): number
	local _, head = CharacterModule.findAlive(identity)

	return if head then (head.Position - point).Magnitude else math.huge
end

-- Quem carrega ou já toca uma bandeira não é chamado para outra coisa
local function isAvailable(member: Member, enemyFlag: FlagService.Status): boolean
	local identity = member.identity

	return not member.errand
		and identity ~= enemyFlag.carrier
		and not isLeaving(identity)
		and not FlagHolds.isHolding(identity)
end

local function findNearest(
	self: BotObjective,
	demand: Demand,
	enemyFlag: FlagService.Status
): Member?
	local nearest: Member? = nil
	local nearestDistance = math.huge
	for identity, member in self._members do
		if not isAvailable(member, enemyFlag) then
			continue
		end

		local distance = getDistance(identity, demand.point)
		if distance <= demand.maxDistance and distance < nearestDistance then
			nearest, nearestDistance = member, distance
		end
	end

	return nearest
end

-- Retorna quantos bots continuam em cada tarefa. Cada um fica com a sua até ela acabar ou ele ficar longe
-- demais dela
local function releaseFinished(
	self: BotObjective,
	demands: { Demand },
	enemyFlag: FlagService.Status
): { [Errand]: number }
	local counts: { [Errand]: number } = {}
	local demandOf: { [Errand]: Demand } = {}
	for _, demand in demands do
		counts[demand.errand] = 0
		demandOf[demand.errand] = demand
	end

	for identity, member in self._members do
		local errand = member.errand
		if not errand then
			continue
		end
		local demand = demandOf[errand]
		if
			not demand
			or identity == enemyFlag.carrier
			or isLeaving(identity)
			or getDistance(identity, demand.point) > demand.maxDistance
		then
			member.errand = nil
			continue
		end
		counts[errand] += 1
	end

	return counts
end

local function updateAway(self: BotObjective, ownFlag: FlagService.Status)
	if ownFlag.state == STATES.Base then
		self._awaySince = nil
	elseif not self._awaySince then
		self._awaySince = os.clock()
	end
end

-- Encerra as tarefas cumpridas e chama os bots mais perto para as novas
function BotObjective.update(self: BotObjective)
	local ownFlag = FlagService.getStatus(self._teamName)
	local enemyFlag = FlagService.getStatus(self._enemyTeamName)
	if not ownFlag or not enemyFlag then
		return
	end

	updateAway(self, ownFlag)
	local demands = listDemands(self, ownFlag, enemyFlag)
	local counts = releaseFinished(self, demands, enemyFlag)
	for _, demand in demands do
		for _ = counts[demand.errand] + 1, demand.count do
			local member = findNearest(self, demand, enemyFlag)
			if not member then
				break
			end
			member.errand = demand.errand
		end
	end
end

return BotObjective
