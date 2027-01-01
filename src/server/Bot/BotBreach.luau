--!strict
-- A construção inimiga que fecha a passagem de um bot: qual é, quantos atiram nela e quando desistir.
-- Quem o cria chama Destroy no fim da vida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)
local ShotRayModule = require(ReplicatedStorage.Shared.Modules.ShotRayModule)

local BREACH = BotCombatConfig.Breach

type Breach = {
	read piece: BasePart, -- a principal da construção
	read point: Vector3, -- onde atirar
	read deadline: number,
	lastClearAt: number, -- a última vez com a peça na linha de tiro
}

type State = {
	_character: Model,
	_head: BasePart,
	_teamName: string,
	_breach: Breach?,
	_nextSearchAt: number,
	_givenUpUntil: number, -- até quando a passagem que ele não abriu conta como fechada
}

-- Quantos bots atiram em cada peça
local counts: { [BasePart]: number } = {}

local BotBreach = {}
BotBreach.__index = BotBreach

export type BotBreach = typeof(setmetatable({} :: State, BotBreach))

function BotBreach.new(character: Model, head: BasePart, teamName: string): BotBreach
	return setmetatable({
		_character = character,
		_head = head,
		_teamName = teamName,
		_breach = nil :: Breach?,
		_nextSearchAt = 0,
		_givenUpUntil = 0,
	}, BotBreach)
end

local function release(self: BotBreach)
	local breach = self._breach
	if not breach then
		return
	end

	self._breach = nil
	local count = counts[breach.piece] - 1
	counts[breach.piece] = if count > 0 then count else nil
end

-- Só a do outro time: a do próprio e a terra nunca são alvo
local function isEnemyPiece(self: BotBreach, piece: BasePart): boolean
	local builderTeam = piece:GetAttribute(ConstructionConfig.TeamAttribute)

	return piece:HasTag(ConstructionConfig.Tag)
		and builderTeam ~= nil
		and builderTeam ~= self._teamName
end

local function tryStart(self: BotBreach, displacement: Vector3, now: number): boolean
	local hit = SceneryModule.castRay(self._head.Position, displacement)
	if not hit then
		return false
	end

	local piece = ConstructionModule.findRoot(hit.Instance :: BasePart)
	local count = counts[piece] or 0
	if not isEnemyPiece(self, piece) or count >= BREACH.MaxBotsPerPiece then
		return false
	end

	counts[piece] = count + 1
	self._breach = {
		piece = piece,
		point = hit.Position,
		deadline = now + BREACH.Duration,
		lastClearAt = now,
	}

	return true
end

-- O que tampa o caminho até target, na altura da cabeça. Os ângulos ao lado acham a peça quando o raio
-- reto passa por um vão ou bate na terra
function BotBreach.search(self: BotBreach, target: Vector3)
	local now = os.clock()
	local offset = target - self._head.Position
	local flatOffset = Vector3.new(offset.X, 0, offset.Z)
	if self._breach or now < self._nextSearchAt or flatOffset.Magnitude == 0 then
		return
	end

	self._nextSearchAt = now + BREACH.SearchInterval
	local reach = math.min(flatOffset.Magnitude, BREACH.MaxDistance)
	for _, angle in BREACH.ProbeAngles do
		local direction = CFrame.Angles(0, math.rad(angle), 0):VectorToWorldSpace(flatOffset.Unit)
		if tryStart(self, direction * reach, now) then
			return
		end
	end
end

-- Onde atirar. nil sem peça, com ela já destruída ou depois de desistir
function BotBreach.getPoint(self: BotBreach, now: number): Vector3?
	local breach = self._breach
	if not breach then
		return nil
	end

	if not breach.piece:IsDescendantOf(workspace) then
		release(self)
		return nil
	end
	if now >= breach.deadline or now - breach.lastClearAt >= BREACH.ObstructedTimeout then
		release(self)
		self._givenUpUntil = now + BREACH.GiveUpDelay
		self._nextSearchAt = self._givenUpUntil
		return nil
	end

	return breach.point
end

-- Se ele desistiu há pouco da passagem, que continua fechada
function BotBreach.hasGivenUp(self: BotBreach, now: number): boolean
	return now < self._givenUpUntil
end

-- Se um tiro agora bateria na peça, e não em um aliado ou em outra construção
function BotBreach.isClear(self: BotBreach, displacement: Vector3, now: number): boolean
	local breach = self._breach
	local result = ShotRayModule.cast(self._character, self._head.Position, displacement)
	if not breach or not result then
		return false
	end
	if ConstructionModule.findRoot(result.Instance :: BasePart) ~= breach.piece then
		return false
	end

	breach.lastClearAt = now

	return true
end

-- Com um inimigo à vista, o tempo de desistir por falta de visão não corre
function BotBreach.postpone(self: BotBreach, now: number)
	if self._breach then
		self._breach.lastClearAt = now
	end
end

function BotBreach.Destroy(self: BotBreach)
	release(self)
end

return BotBreach
