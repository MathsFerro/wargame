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

local ProgressionService = {}

local function publish(player: Player)
	local xp = DataService.getXp(player.UserId)
	local level = if xp then LevelModule.fromXp(xp).level else nil

	-- O nível antes, para já estar certo quando o client reagir à XP
	player:SetAttribute(ATTRIBUTES.Level, level)
	player:SetAttribute(ATTRIBUTES.Xp, xp)
end

local function onPoints(player: Player, points: number)
	DataService.addXp(player.UserId, math.floor(points * ProgressionConfig.XpPerPoint))
	publish(player)
end

-- Boneco não pontua no placar, então a XP dele não vem por observePoints
local function onDummyKill(killer: Player, isHeadshot: boolean)
	if ProgressionConfig.DoDummiesGiveXp then
		onPoints(killer, ScoreService.getKillPoints(isHeadshot))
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
end

return table.freeze(ProgressionService)
