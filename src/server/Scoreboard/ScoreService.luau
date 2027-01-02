--!strict
-- Placar da partida, só em memória: os números ficam em atributos do Player ou do bot, que o server
-- escreve e todos os clients leem. Nada é salvo nem sobra depois que o participante sai.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ScoreConfig = require(ReplicatedStorage.Shared.ScoreConfig)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local ATTRIBUTES = ScoreConfig.Attributes
local POINTS = ScoreConfig.Points

type Participant = ParticipantModule.Participant
-- xpScale é a fração da XP que os pontos valem
type PointsObserver = (player: Player, points: number, xpScale: number) -> ()

local pointsObservers: { PointsObserver } = {}

local ScoreService = {}

local function add(participant: Participant, attribute: string, amount: number)
	local current = participant:GetAttribute(attribute) :: number? or 0
	participant:SetAttribute(attribute, current + amount)
end

local function getXpScale(target: Participant?): number
	return if target and ParticipantModule.isBot(target) then ProgressionConfig.BotXpScale else 1
end

-- Uma ação contra um time só de bots vale parte da XP. Contra um time vazio, vale inteira
local function getTeamXpScale(participant: Participant): number
	if ParticipantModule.hasPlayerOnEnemyTeam(participant) then
		return 1
	end

	local ownTeam = ParticipantModule.getTeam(participant)
	for _, settings in TeamConfig.Teams do
		local isOwnTeam = ownTeam ~= nil and ownTeam.Name == settings.Name
		if not isOwnTeam and ParticipantModule.hasBotOnTeam(settings.Name) then
			return ProgressionConfig.BotXpScale
		end
	end

	return 1
end

-- Toda fonte de pontos passa por aqui, para os observadores receberem cada uma. Os pontos de um bot só
-- contam no placar
local function awardPoints(participant: Participant, points: number, xpScale: number)
	add(participant, ATTRIBUTES.Score, points)
	if not participant:IsA("Player") then
		return
	end

	for _, observer in pointsObservers do
		task.spawn(observer, participant, points, xpScale)
	end
end

function ScoreService.getKillPoints(isHeadshot: boolean): number
	return POINTS.Kill + (if isHeadshot then POINTS.HeadshotBonus else 0)
end

function ScoreService.getAssistPoints(damageShare: number): number
	return math.round(POINTS.Assist * damageShare)
end

local function onKill(killer: Participant, victim: Participant, isHeadshot: boolean)
	add(killer, ATTRIBUTES.Kills, 1)
	awardPoints(killer, ScoreService.getKillPoints(isHeadshot), getXpScale(victim))
end

local function onAssist(assister: Participant, victim: Participant, damageShare: number)
	add(assister, ATTRIBUTES.Assists, 1)
	awardPoints(assister, ScoreService.getAssistPoints(damageShare), getXpScale(victim))
end

local function onDeath(victim: Participant)
	add(victim, ATTRIBUTES.Deaths, 1)
end

local function addPlayer(player: Player)
	for _, attribute in ATTRIBUTES do
		add(player, attribute, 0)
	end
end

-- Pontos de uma ação contra alguém que não é kill nem assistência, como marcar um inimigo
function ScoreService.reward(player: Player, points: number, target: Participant?)
	awardPoints(player, points, getXpScale(target))
end

-- Pontos de uma ação contra o time inimigo, como capturar a bandeira
function ScoreService.rewardAgainstTeam(participant: Participant, points: number)
	awardPoints(participant, points, getTeamXpScale(participant))
end

-- Zera o placar para uma partida nova. A XP já ganha não muda
function ScoreService.reset()
	for _, participant in ParticipantModule.findAll() do
		for _, attribute in ATTRIBUTES do
			participant:SetAttribute(attribute, 0)
		end
	end
end

function ScoreService.observePoints(observer: PointsObserver)
	table.insert(pointsObservers, observer)
end

function ScoreService.init()
	StatsService.observeKills(onKill)
	StatsService.observeAssists(onAssist)
	StatsService.observeDeaths(onDeath)
	Players.PlayerAdded:Connect(addPlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(ScoreService)
