--!strict
-- Regra da partida: joga até o tempo ou o limite de capturas, mostra o resultado, limpa o mapa e
-- começa a seguinte. Publica o estado, o fim do tempo e o vencedor em atributos do Workspace.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local BinocularsService = require(script.Parent.Parent.Binoculars.BinocularsService)
local BlockPlacementService = require(script.Parent.Parent.BlockPlacement.BlockPlacementService)
local DeployableBoxService = require(script.Parent.Parent.DeployableBox.DeployableBoxService)
local DirtMoundService = require(script.Parent.Parent.DestructibleBlock.DirtMoundService)
local DroppedWeaponService = require(script.Parent.Parent.DroppedWeapon.DroppedWeaponService)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagService = require(script.Parent.Parent.Flag.FlagService)
local GadgetService = require(script.Parent.Parent.Gadget.GadgetService)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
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

		if not winner then
			StatsService.reportMatchResult(player, "Draws")
		else
			StatsService.reportMatchResult(player, if team == winner then "Wins" else "Losses")
		end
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
	GadgetService.resetCooldowns()
end

local startMatch: () -> ()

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
	-- Agendada antes da limpeza, para um erro nela não prender a partida no resultado
	task.delay(MatchConfig.ResultDuration, startMatch)
	-- Depois de recolher os personagens, para ninguém agir sobre o mapa já limpo
	resetMap()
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
	FlagService.reset()
	ScoreService.reset()
	for _, player in Players:GetPlayers() do
		StatsService.resetStreak(player)
	end
	-- O estado antes dos personagens, que o client já recebe jogando
	startClock()
	TeamService.startRound()
end

local function onCapture(player: Player, captures: number)
	ScoreService.reward(player, ScoreConfig.Points.FlagCapture)
	StatsService.reportFlagCaptured(player)
	if captures >= MatchConfig.CaptureLimit then
		endMatch()
	end
end

local function onReturn(player: Player)
	ScoreService.reward(player, ScoreConfig.Points.FlagReturn)
end

-- A primeira partida começa junto com o servidor
function MatchService.init()
	FlagService.observeCaptures(onCapture)
	FlagService.observeReturns(onReturn)
	startClock()
end

return table.freeze(MatchService)
