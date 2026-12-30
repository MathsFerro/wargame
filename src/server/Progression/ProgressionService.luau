--!strict
-- Converte os pontos da partida em XP salva e publica XP e nível em atributos do Player. Sem
-- sessão de dados não há atributos. Não há Remote: os clients só leem.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local DataService = require(script.Parent.Parent.Data.DataService)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ScoreService = require(script.Parent.Parent.Scoreboard.ScoreService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

local ATTRIBUTES = ProgressionConfig.Attributes

export type SupportSource = "Heal" | "Shield"
export type MatchResult = "Wins" | "Losses" | "Draws"
-- O que aparece na lista de recompensas do client, além das eliminações
export type RewardSource = SupportSource | "TimePlayed"
type SupportObserver = (player: Player, source: RewardSource, xp: number) -> ()

local supportObservers: { SupportObserver } = {}

local ProgressionService = {}

local function publish(player: Player)
	local xp = DataService.getXp(player.UserId)
	local level = if xp then LevelModule.fromXp(xp).level else nil

	-- O nível antes, para já estar certo quando o client reagir à XP
	player:SetAttribute(ATTRIBUTES.Level, level)
	player:SetAttribute(ATTRIBUTES.Xp, xp)
end

local function addXp(player: Player, xp: number)
	DataService.addXp(player.UserId, xp)
	publish(player)
end

local function onPoints(player: Player, points: number)
	addXp(player, math.floor(points * ProgressionConfig.XpPerPoint))
end

local function addListedXp(player: Player, source: RewardSource, xp: number)
	addXp(player, xp)
	for _, observer in supportObservers do
		observer(player, source, xp)
	end
end

-- XP do dono de uma caixa por ajudar um aliado. Não passa pelo placar e não pausa a thread
function ProgressionService.rewardSupport(owner: Player, ally: Player, source: SupportSource)
	if owner == ally then
		return
	end

	addListedXp(owner, source, ProgressionConfig.SupportXp[source])
end

-- XP por tempo jogado. Quem chama decide se o jogador a mereceu
function ProgressionService.rewardPlayTime(player: Player)
	addListedXp(player, "TimePlayed", ProgressionConfig.PlayTime.Xp)
end

-- Avisa cada XP de apoio ou de tempo jogado
function ProgressionService.observeSupport(observer: SupportObserver)
	table.insert(supportObservers, observer)
end

-- Boneco não pontua no placar, então a XP das ações contra ele não vem por observePoints
function ProgressionService.rewardDummy(player: Player, points: number)
	if ProgressionConfig.DoDummiesGiveXp then
		onPoints(player, points)
	end
end

local function onDummyKill(killer: Player, isHeadshot: boolean)
	ProgressionService.rewardDummy(killer, ScoreService.getKillPoints(isHeadshot))
end

-- XP do fim da partida. O atributo é o que a tela de resultado mostra
function ProgressionService.rewardMatch(player: Player, result: MatchResult)
	local xp = ProgressionConfig.MatchXp[result]
	addXp(player, xp)
	-- Sem sessão de dados a XP pode não ser salva, e não é anunciada
	if DataService.getXp(player.UserId) then
		player:SetAttribute(MatchConfig.XpRewardAttribute, xp)
	end
end

function ProgressionService.clearMatchReward(player: Player)
	player:SetAttribute(MatchConfig.XpRewardAttribute, nil)
end

-- Bloco de terra não tem time. A própria construção não conta, mesmo depois de trocar de time
local function onBlockDestroyed(block: BasePart, attacker: Player?)
	local teamName = block:GetAttribute(ConstructionConfig.TeamAttribute)
	if not teamName or not attacker or not attacker.Team or attacker.Team.Name == teamName then
		return
	end

	if block:GetAttribute(ConstructionConfig.OwnerAttribute) ~= attacker.UserId then
		addXp(attacker, ProgressionConfig.EnemyConstructionXp)
	end
end

local function onSessionChanged(userId: number)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		publish(player)
	end
end

function ProgressionService.init()
	ScoreService.observePoints(onPoints)
	StatsService.observeDummyKills(onDummyKill)
	DataService.observeSession(onSessionChanged)
	DestructibleBlockService.observeDestroyed(onBlockDestroyed)
end

return table.freeze(ProgressionService)
