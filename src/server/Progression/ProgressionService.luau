--!strict
-- Converte os pontos da partida em XP salva e publica XP e nível em atributos do Player. Sem
-- sessão de dados não há atributos. Não há Remote: os clients só leem.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ScoreService = require(script.Parent.Parent.Scoreboard.ScoreService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

local ATTRIBUTES = ProgressionConfig.Attributes

export type SupportSource = "Heal" | "Shield"
type SupportObserver = (player: Player, source: SupportSource, xp: number) -> ()

local supportObserver: SupportObserver? = nil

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

-- XP do dono de uma caixa por ajudar um aliado. Não passa pelo placar e não pausa a thread
function ProgressionService.rewardSupport(owner: Player, ally: Player, source: SupportSource)
	if owner == ally then
		return
	end

	local xp = ProgressionConfig.SupportXp[source]
	addXp(owner, xp)
	if supportObserver then
		supportObserver(owner, source, xp)
	end
end

-- Avisa cada XP de apoio dada
function ProgressionService.observeSupport(observer: SupportObserver)
	supportObserver = observer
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
end

return table.freeze(ProgressionService)
