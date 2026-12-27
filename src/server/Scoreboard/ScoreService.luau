--!strict
-- Placar da partida, só em memória: os números ficam em atributos do Player, que o server escreve e
-- todos os clients leem. Nada é salvo nem sobra depois que o jogador sai.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ScoreConfig = require(ReplicatedStorage.Shared.ScoreConfig)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

local ATTRIBUTES = ScoreConfig.Attributes
local POINTS = ScoreConfig.Points

local ScoreService = {}

local function add(player: Player, attribute: string, amount: number)
	local current = player:GetAttribute(attribute) :: number? or 0
	player:SetAttribute(attribute, current + amount)
end

local function onKill(killer: Player, _victim: Player, isHeadshot: boolean)
	local bonus = if isHeadshot then POINTS.HeadshotBonus else 0
	add(killer, ATTRIBUTES.Kills, 1)
	add(killer, ATTRIBUTES.Score, POINTS.Kill + bonus)
end

local function onAssist(assister: Player, _victim: Player)
	add(assister, ATTRIBUTES.Assists, 1)
	add(assister, ATTRIBUTES.Score, POINTS.Assist)
end

local function onDeath(player: Player)
	add(player, ATTRIBUTES.Deaths, 1)
end

local function addPlayer(player: Player)
	for _, attribute in ATTRIBUTES do
		add(player, attribute, 0)
	end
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
