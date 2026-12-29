--!strict
-- Placar da partida, só em memória: os números ficam em atributos do Player, que o server escreve e
-- todos os clients leem. Nada é salvo nem sobra depois que o jogador sai.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ScoreConfig = require(ReplicatedStorage.Shared.ScoreConfig)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

local ATTRIBUTES = ScoreConfig.Attributes
local POINTS = ScoreConfig.Points

type PointsObserver = (player: Player, points: number) -> ()

local pointsObservers: { PointsObserver } = {}

local ScoreService = {}

local function add(player: Player, attribute: string, amount: number)
	local current = player:GetAttribute(attribute) :: number? or 0
	player:SetAttribute(attribute, current + amount)
end

-- Toda fonte de pontos passa por aqui, para os observadores receberem cada uma
local function awardPoints(player: Player, points: number)
	add(player, ATTRIBUTES.Score, points)
	for _, observer in pointsObservers do
		task.spawn(observer, player, points)
	end
end

function ScoreService.getKillPoints(isHeadshot: boolean): number
	return POINTS.Kill + (if isHeadshot then POINTS.HeadshotBonus else 0)
end

local function onKill(killer: Player, _victim: Player, isHeadshot: boolean)
	add(killer, ATTRIBUTES.Kills, 1)
	awardPoints(killer, ScoreService.getKillPoints(isHeadshot))
end

local function onAssist(assister: Player, _victim: Player)
	add(assister, ATTRIBUTES.Assists, 1)
	awardPoints(assister, POINTS.Assist)
end

local function onDeath(player: Player)
	add(player, ATTRIBUTES.Deaths, 1)
end

local function addPlayer(player: Player)
	for _, attribute in ATTRIBUTES do
		add(player, attribute, 0)
	end
end

-- Pontos de uma ação que não é kill nem assistência, como marcar um inimigo ou capturar
function ScoreService.reward(player: Player, points: number)
	awardPoints(player, points)
end

-- Zera o placar para uma partida nova. A XP já ganha não muda
function ScoreService.reset()
	for _, player in Players:GetPlayers() do
		for _, attribute in ATTRIBUTES do
			player:SetAttribute(attribute, 0)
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
