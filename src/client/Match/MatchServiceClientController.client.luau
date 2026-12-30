--!strict
-- Entrada da partida no client: a tela de resultado, com a votação, durante o intervalo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local Cursor = require(script.Parent.Parent.Input.Cursor)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local MapVotePanel = require(script.Parent.Parent.Map.MapVotePanel)
local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)
local MatchResultScreen = require(script.Parent.MatchResultScreen)
local MatchState = require(script.Parent.MatchState)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local player = Players.LocalPlayer
local screen = MatchResultScreen.new(player:WaitForChild("PlayerGui"))
MapVotePanel.new(screen:getFooter())

local function readCaptures(): { [string]: number }
	local captures: { [string]: number } = {}
	for _, settings in TeamConfig.Teams do
		local team = Teams:WaitForChild(settings.Name)
		captures[settings.Name] = team:GetAttribute(FlagConfig.ScoreAttribute) :: number? or 0
	end

	return captures
end

local function findOutcome(teamName: string): MatchResultScreen.Outcome
	local winner = workspace:GetAttribute(MatchConfig.WinnerAttribute)
	if winner == nil then
		return "Draw"
	end

	return if winner == teamName then "Victory" else "Defeat"
end

-- Sem time, como quem ainda está entrando, não há resultado a mostrar
local function refresh()
	local team = player.Team
	local isShown = MatchState.isIntermission() and team ~= nil
	if isShown and team then
		screen:show(findOutcome(team.Name), readCaptures(), team.Name)
	else
		screen:hide()
	end

	Cursor.setVisible("MatchResult", isShown)
	ActionLock.set("MatchResult", isShown)
end

-- Pode chegar depois do estado da partida
local function refreshReward()
	screen:setReward(player:GetAttribute(MatchConfig.XpRewardAttribute) :: number?)
end

player:GetAttributeChangedSignal(MatchConfig.XpRewardAttribute):Connect(refreshReward)
refreshReward()
MatchState.onChanged(refresh)
player:GetPropertyChangedSignal("Team"):Connect(refresh)
refresh()
