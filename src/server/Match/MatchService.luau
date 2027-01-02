--!strict
-- Regra da partida: joga até o tempo ou o limite de capturas, mostra o resultado, limpa o mapa,
-- carrega o mapa votado e começa a seguinte. Publica o estado, os tempos e o vencedor em atributos
-- do Workspace.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local BinocularsService = require(script.Parent.Parent.Binoculars.BinocularsService)
local BlockPlacementService = require(script.Parent.Parent.BlockPlacement.BlockPlacementService)
local BotService = require(script.Parent.Parent.Bot.BotService)
local DeployableBoxService = require(script.Parent.Parent.DeployableBox.DeployableBoxService)
local DirtMoundService = require(script.Parent.Parent.DestructibleBlock.DirtMoundService)
local DroppedWeaponService = require(script.Parent.Parent.DroppedWeapon.DroppedWeaponService)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagService = require(script.Parent.Parent.Flag.FlagService)
local FloorDecorService = require(script.Parent.Parent.DestructibleBlock.FloorDecorService)
local GadgetService = require(script.Parent.Parent.Gadget.GadgetService)
local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local MapService = require(script.Parent.Parent.Map.MapService)
local MapVoteService = require(script.Parent.Parent.Map.MapVoteService)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ProgressionService = require(script.Parent.Parent.Progression.ProgressionService)
local RationService = require(script.Parent.Parent.Progression.RationService)
local ScoreConfig = require(ReplicatedStorage.Shared.ScoreConfig)
local ScoreService = require(script.Parent.Parent.Scoreboard.ScoreService)
local SmokeCloudService = require(script.Parent.Parent.Throwable.SmokeCloudService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TeamService = require(script.Parent.Parent.Team.TeamService)
local ThrowableService = require(script.Parent.Parent.Throwable.ThrowableService)

local STATES = MatchConfig.States

local isPlaying = false
local timeLimitThread: thread? = nil

local MatchService = {}

local function getCaptures(team: Instance): number
	return team:GetAttribute(FlagConfig.ScoreAttribute) :: number? or 0
end

-- nil no empate
local function findWinner(): Instance?
	local first = Teams:WaitForChild(TeamConfig.Teams[1].Name)
	local second = Teams:WaitForChild(TeamConfig.Teams[2].Name)
	local difference = getCaptures(first) - getCaptures(second)
	if difference == 0 then
		return nil
	end

	return if difference > 0 then first else second
end

local function recordResults(winner: Instance?)
	for _, player in Players:GetPlayers() do
		local team = player.Team
		if not team then
			continue
		end

		local result: ProgressionService.MatchResult = "Draws"
		if winner then
			result = if team == winner then "Wins" else "Losses"
		end
		local hasEnemyPlayer = ParticipantModule.hasPlayerOnEnemyTeam(player)
		StatsService.reportMatchResult(player, result, hasEnemyPlayer)
		ProgressionService.rewardMatch(player, result)
	end
end

-- Nada aqui causa dano nem quebra: os objetos só são retirados. A ordem importa: caixas e armas
-- saem antes dos apoios, para não tentarem cair de novo
local function resetMap()
	ThrowableService.cancelFlights()
	SmokeCloudService.clear()
	BinocularsService.clearMarks()
	DeployableBoxService.removeAll()
	DroppedWeaponService.clear()
	BlockPlacementService.removeAll()
	DirtMoundService.restore()
	FloorDecorService.restore()
	GadgetService.resetCooldowns()
end

-- Trocado o mapa, o que foi montado sobre o anterior é montado de novo
local function loadMap(mapId: string)
	if not MapService.load(mapId) then
		return
	end

	DirtMoundService.load()
	FlagService.rebuild()
end

local startMatch: () -> ()

local function beginLoading()
	local mapId = MapVoteService.close() or MapService.getCurrent()
	workspace:SetAttribute(
		MapConfig.LoadingEndsAtAttribute,
		workspace:GetServerTimeNow() + MapConfig.LoadingDuration
	)
	workspace:SetAttribute(MapConfig.LoadingAttribute, mapId)
	-- Agendada antes da troca, para um erro nela não prender a partida no loading
	task.delay(MapConfig.LoadingDuration, startMatch)
	task.wait(MapConfig.SwapDelay)
	loadMap(mapId)
end

local function endMatch()
	if not isPlaying then
		return
	end
	isPlaying = false

	if timeLimitThread then
		task.cancel(timeLimitThread)
		timeLimitThread = nil
	end

	local winner = findWinner()
	workspace:SetAttribute(MatchConfig.WinnerAttribute, if winner then winner.Name else nil)
	-- Antes de recolher os personagens, para o client não tratar a remoção como morte
	workspace:SetAttribute(MatchConfig.StateAttribute, STATES.Result)
	-- Antes do sorteio seguinte: o resultado vale pelo time em que a partida acabou
	recordResults(winner)
	FlagService.lock()
	TeamService.endRound()
	BotService.endRound()
	-- Depois da XP do fim da partida, que ainda é em dobro
	RationService.endRound()
	-- Agendada antes da limpeza, para um erro nela não prender a partida no resultado
	task.delay(MatchConfig.IntermissionDuration, beginLoading)
	-- Depois de recolher os personagens, para ninguém agir sobre o mapa já limpo
	resetMap()
	workspace:SetAttribute(
		MatchConfig.NextStartsAtAttribute,
		workspace:GetServerTimeNow() + MatchConfig.IntermissionDuration
	)
	MapVoteService.open(MapService.getAvailable())
end

local function startClock()
	isPlaying = true
	workspace:SetAttribute(
		MatchConfig.EndsAtAttribute,
		workspace:GetServerTimeNow() + MatchConfig.Duration
	)
	workspace:SetAttribute(MatchConfig.StateAttribute, STATES.Playing)

	timeLimitThread = task.delay(MatchConfig.Duration, function()
		-- Liberada antes, para o fim não cancelar a própria thread
		timeLimitThread = nil
		endMatch()
	end)
end

function startMatch()
	workspace:SetAttribute(MapConfig.LoadingAttribute, nil)
	FlagService.reset()
	ScoreService.reset()
	for _, player in Players:GetPlayers() do
		StatsService.resetStreak(player)
		ProgressionService.clearMatchReward(player)
	end
	-- O estado antes dos personagens, que o client já recebe jogando
	startClock()
	TeamService.startRound()
	-- Depois de os times serem desfeitos: todas as vagas voltam a ser dos bots
	BotService.startRound()
end

-- Nada do bot é salvo
local function onCapture(participant: ParticipantModule.Participant, captures: number)
	ScoreService.rewardAgainstTeam(participant, ScoreConfig.Points.FlagCapture)
	if participant:IsA("Player") then
		local hasEnemyPlayer = ParticipantModule.hasPlayerOnEnemyTeam(participant)
		StatsService.reportFlagCaptured(participant, hasEnemyPlayer)
	end
	if captures >= MatchConfig.CaptureLimit then
		endMatch()
	end
end

local function onReturn(participant: ParticipantModule.Participant)
	ScoreService.rewardAgainstTeam(participant, ScoreConfig.Points.FlagReturn)
end

-- A primeira partida começa junto com o servidor
function MatchService.init()
	FlagService.observeCaptures(onCapture)
	FlagService.observeReturns(onReturn)
	startClock()
end

return table.freeze(MatchService)
