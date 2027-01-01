--!strict
-- Em quem um bot está de olho: escolhe o alvo, confere se ele continua à vista e lembra por um tempo
-- onde o perdeu. Quem o cria chama Destroy no fim da vida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotClaims = require(script.Parent.BotClaims)
local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local BotEnemies = require(script.Parent.BotEnemies)
local BotSight = require(script.Parent.BotSight)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

local SIGHT = BotCombatConfig.Sight
local TARGET = BotCombatConfig.Target

export type Options = {
	identity: ParticipantModule.Participant,
	teamName: string,
	head: BasePart,
	root: BasePart,
	weaponRange: number,
	reaction: BotCombatConfig.Range,
	-- Ferido por alguém que ele não vê
	onUnseenAttack: () -> (),
	-- Quem carrega a bandeira do time dele, que vem antes de qualquer outro alvo à vista
	findEnemyCarrier: () -> Model?,
}

export type Target = {
	read character: Model,
	read seenAt: number,
	read readyAt: number, -- antes disto, o bot ainda está reagindo
	part: BasePart, -- a que está à vista
	player: Player?, -- nil em um bot
	claim: BotClaims.Claim, -- a vez de atirar no jogador
	blockedSince: number?, -- desde quando a linha de tiro está tampada
}

type Memory = { point: Vector3, expiresAt: number }

-- O jogador em quem o bot não conseguia atirar
type Obstruction = { player: Player, expiresAt: number }

type State = {
	_options: Options,
	_target: Target?,
	_memory: Memory?,
	_obstruction: Obstruction?,
	_look: BotSight.Look?, -- a procura em andamento
	_nextLookAt: number,
}

local random = Random.new()

local BotTargeting = {}
BotTargeting.__index = BotTargeting

export type BotTargeting = typeof(setmetatable({} :: State, BotTargeting))

-- nil em um bot
local function findPlayer(character: Model): Player?
	local participant = ParticipantModule.fromCharacter(character)

	return if participant and participant:IsA("Player") then participant else nil
end

local function releaseTarget(self: BotTargeting)
	local target = self._target
	if not target then
		return
	end

	self._target = nil
	if target.player then
		BotClaims.release(target.player, target.claim)
	end
end

local function getDistance(self: BotTargeting, position: Vector3): number
	return (position - self._options.head.Position).Magnitude
end

local function findAttacker(self: BotTargeting): Model?
	local attacker = StatsService.findRecentAttacker(self._options.identity, TARGET.AttackerMemory)

	return if attacker then ParticipantModule.getCharacter(attacker) else nil
end

local function isObstructed(self: BotTargeting, player: Player): boolean
	local obstruction = self._obstruction

	return obstruction ~= nil
		and obstruction.player == player
		and os.clock() < obstruction.expiresAt
end

-- Se o bot pode ficar com o alvo. Só quem o alcança com a arma ocupa uma das vezes de atirar nele
local function updateClaim(self: BotTargeting, target: Target): boolean
	local player, claim = target.player, target.claim
	if not player then
		return true
	end

	claim.distance = getDistance(self, target.part.Position)
	claim.isBlocked = isObstructed(self, player)
	if claim.distance > self._options.weaponRange then
		BotClaims.release(player, claim)
		return true
	end

	return BotClaims.tryClaim(player, claim)
end

local function setTarget(self: BotTargeting, character: Model, part: BasePart)
	releaseTarget(self)
	self._memory = nil

	local now = os.clock()
	local reaction = self._options.reaction
	local target = {
		character = character,
		part = part,
		player = findPlayer(character),
		claim = {
			distance = 0,
			isProvoked = findAttacker(self) == character,
			isBlocked = false,
		},
		seenAt = now,
		readyAt = now + random:NextNumber(reaction.Min, reaction.Max),
	}
	-- Outro bot pode ter tomado a vez enquanto a procura esperava
	if updateClaim(self, target) then
		self._target = target
	end
end

-- Tampado ou longe demais: fica na memória só o lugar em que ele sumiu
local function loseTarget(self: BotTargeting)
	local target = self._target
	if target then
		self._memory = {
			point = target.part.Position,
			expiresAt = os.clock() + TARGET.MemoryDuration,
		}
		releaseTarget(self)
	end
end

local function onSeen(self: BotTargeting, character: Model, part: BasePart)
	local target = self._target
	if target and target.character == character then
		target.part = part
		return
	end

	if BotEnemies.isTargetable(character) then
		setTarget(self, character, part)
	end
end

local function look(self: BotTargeting, candidates: { Model }, onNobody: () -> ())
	local request: BotSight.Look
	request = {
		head = self._options.head,
		candidates = candidates,
		-- Quem já luta não pode esperar as buscas dos outros
		isUrgent = self._target ~= nil,
		onDone = function(character: Model?, part: BasePart?)
			self._look = nil
			if character and part then
				onSeen(self, character, part)
				return
			end
			onNobody()
		end,
	}
	self._look = request
	BotSight.request(request)
end

-- O alvo, o lugar em que ele sumiu ou, sem nenhum dos dois, para onde o corpo está virado
local function findDirection(self: BotTargeting, now: number): Vector3
	local origin = self._options.head.Position
	local target = self._target
	if target then
		return target.part.Position - origin
	end
	local memoryPoint = self:getMemoryPoint(now)
	if memoryPoint then
		return memoryPoint - origin
	end

	return self._options.root.CFrame.LookVector
end

-- Com um alvo, só interessa quem viria antes dele
local function keepUntilTarget(candidates: { Model }, target: Target): { Model }
	local index = table.find(candidates, target.character)
	if not index then
		-- Ficou fora da lista por haver outros mais perto: confere-se também ele
		table.insert(candidates, target.character)
		return candidates
	end

	return table.move(candidates, 1, index, 1, {})
end

-- Se o bot poderia ter o personagem como alvo, sem passar do limite de bots por jogador
local function accepts(
	self: BotTargeting,
	candidate: BotEnemies.Candidate,
	attacker: Model?
): boolean
	local target = self._target
	if target and target.character == candidate.character then
		return true
	end

	local player = findPlayer(candidate.character)
	if not player or candidate.distance > self._options.weaponRange then
		return true
	end

	return BotClaims.canClaim(player, {
		distance = candidate.distance,
		isProvoked = attacker == candidate.character,
		isBlocked = isObstructed(self, player),
	})
end

local function search(self: BotTargeting, now: number)
	local options = self._options
	local attacker = findAttacker(self)
	local candidates = BotEnemies.find({
		position = options.head.Position,
		direction = findDirection(self, now),
		teamName = options.teamName,
		priority = options.findEnemyCarrier(),
		attacker = attacker,
		accepts = function(candidate)
			return accepts(self, candidate, attacker)
		end,
	})
	local target = self._target
	if target then
		target.claim.isProvoked = attacker == target.character
		candidates = keepUntilTarget(candidates, target)
	end

	look(self, candidates, function()
		loseTarget(self)
		if attacker then
			options.onUnseenAttack()
		end
	end)
end

local function checkTarget(self: BotTargeting, target: Target)
	look(self, { target.character }, function()
		loseTarget(self)
	end)
end

function BotTargeting.new(options: Options): BotTargeting
	return setmetatable({
		_options = options,
		_target = nil :: Target?,
		_memory = nil :: Memory?,
		_obstruction = nil :: Obstruction?,
		_look = nil :: BotSight.Look?,
		-- Começo sorteado, para as procuras dos bots não caírem no mesmo frame
		_nextLookAt = os.clock() + random:NextNumber(0, SIGHT.SearchInterval),
	}, BotTargeting)
end

local function dropLostTarget(self: BotTargeting)
	local target = self._target
	if not target then
		return
	end

	-- Morto, não há o que vigiar. Sem a vez de atirar, ele procura outro
	if not BotEnemies.isTargetable(target.character) or not updateClaim(self, target) then
		releaseTarget(self)
		return
	end
	if getDistance(self, target.part.Position) > SIGHT.Range then
		loseTarget(self)
	end
end

-- A cada frame. Uma procura por vez: com a fila cheia, as decisões só ficam mais espaçadas
function BotTargeting.update(self: BotTargeting, now: number)
	dropLostTarget(self)
	local target = self._target
	if self._look or now < self._nextLookAt then
		return
	end

	self._nextLookAt = now + (if target then SIGHT.CheckInterval else SIGHT.SearchInterval)
	if target and now - target.seenAt < TARGET.MinHoldTime then
		checkTarget(self, target)
		return
	end

	search(self, now)
end

-- A linha de tiro está livre: o bot volta a disputar a vez de igual para igual
function BotTargeting.reportClearLine(self: BotTargeting, target: Target)
	target.blockedSince = nil
	self._obstruction = nil
end

-- Algo tampa a linha de tiro até o alvo. Chamado a cada tentativa
function BotTargeting.reportBlockedLine(self: BotTargeting, target: Target, now: number)
	local blockedSince = target.blockedSince or now
	target.blockedSince = blockedSince
	if target.player and now - blockedSince >= TARGET.ClaimBlockedDelay then
		self._obstruction = {
			player = target.player,
			expiresAt = now + TARGET.ClaimBlockedCooldown,
		}
	end
end

function BotTargeting.getTarget(self: BotTargeting): Target?
	return self._target
end

-- Onde o último alvo sumiu, enquanto o bot ainda vigia o lugar
function BotTargeting.getMemoryPoint(self: BotTargeting, now: number): Vector3?
	local memory = self._memory

	return if memory and now < memory.expiresAt then memory.point else nil
end

-- Sem atirar, ele não fica de olho em ninguém nem ocupa a vez de outro bot
function BotTargeting.suspend(self: BotTargeting)
	if self._look then
		BotSight.cancel(self._look)
		self._look = nil
	end
	self._memory = nil
	releaseTarget(self)
end

function BotTargeting.Destroy(self: BotTargeting)
	self:suspend()
end

return BotTargeting
