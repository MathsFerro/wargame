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
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ScoreService = require(script.Parent.Parent.Scoreboard.ScoreService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)
local VipService = require(script.Parent.Parent.Vip.VipService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local XpBoostService = require(script.Parent.XpBoostService)

local ATTRIBUTES = ProgressionConfig.Attributes

export type SupportSource = "Heal" | "Shield"
export type MatchResult = "Wins" | "Losses" | "Draws"
-- O que aparece na lista de recompensas do client, além das eliminações
export type RewardSource = SupportSource | "TimePlayed"
type SupportObserver = (player: Player, source: RewardSource, xp: number) -> ()

local supportObservers: { SupportObserver } = {}
-- Centésimos de XP que ainda não fecharam 1, por userId. Fica ao sair, para quem voltar ao servidor
local xpRemainders: { [number]: number } = {}

local ProgressionService = {}

local function publish(player: Player)
	local xp = DataService.getXp(player.UserId)
	local level = if xp then LevelModule.fromXp(xp).level else nil

	-- O nível antes, para já estar certo quando o client reagir à XP
	player:SetAttribute(ATTRIBUTES.Level, level)
	player:SetAttribute(ATTRIBUTES.Xp, xp)
end

-- Único crédito de XP do jogador, e por isso onde o boost e o VIP se aplicam. Devolve a XP
-- creditada, sempre inteira. A conta é em centésimos para o bônus não se perder nos ganhos pequenos
local function addXp(player: Player, xp: number): number
	local percent = XpBoostService.getMultiplier(player) * 100
	if VipService.isVip(player) then
		percent += VipConfig.XpBonusPercent
	end

	local total = xp * percent + (xpRemainders[player.UserId] or 0)
	xpRemainders[player.UserId] = total % 100
	local creditedXp = total // 100
	DataService.addXp(player.UserId, creditedXp)
	publish(player)

	return creditedXp
end

local function onPoints(player: Player, points: number, xpScale: number)
	addXp(player, math.floor(points * ProgressionConfig.XpPerPoint * xpScale))
end

local function addListedXp(player: Player, source: RewardSource, xp: number)
	local creditedXp = addXp(player, xp)
	for _, observer in supportObservers do
		observer(player, source, creditedXp)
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
		onPoints(player, points, 1)
	end
end

-- XP da arma do tiro final, só salva: nada é publicado ao client. Pá, granada e arame farpado não
-- estão no catálogo de armas de fogo. Só conta a eliminação entre jogadores
local function onKill(
	killer: ParticipantModule.Participant,
	victim: ParticipantModule.Participant,
	isHeadshot: boolean,
	weaponId: string
)
	if not killer:IsA("Player") or ParticipantModule.isBot(victim) then
		return
	end
	if not WeaponConfig.Weapons[weaponId] then
		return
	end

	local points = ScoreService.getKillPoints(isHeadshot)
	DataService.addWeaponXp(
		killer.UserId,
		weaponId,
		math.floor(points * ProgressionConfig.WeaponXpPerPoint)
	)
end

local function onDummyKill(killer: Player, isHeadshot: boolean)
	ProgressionService.rewardDummy(killer, ScoreService.getKillPoints(isHeadshot))
end

-- XP do fim da partida. O atributo é o que a tela de resultado mostra
function ProgressionService.rewardMatch(player: Player, result: MatchResult)
	local creditedXp = addXp(player, ProgressionConfig.MatchXp[result])
	-- Sem sessão de dados a XP pode não ser salva, e não é anunciada
	if DataService.getXp(player.UserId) then
		player:SetAttribute(MatchConfig.XpRewardAttribute, creditedXp)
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
	StatsService.observeKills(onKill)
	StatsService.observeDummyKills(onDummyKill)
	DataService.observeSession(onSessionChanged)
	DestructibleBlockService.observeDestroyed(onBlockDestroyed)
end

return table.freeze(ProgressionService)
