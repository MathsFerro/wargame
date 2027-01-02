--!strict
-- Entrada dos times no client: tela de escolha, contorno dos aliados e botão de troca.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local AllyHighlights = require(script.Parent.AllyHighlights)
local Cursor = require(script.Parent.Parent.Input.Cursor)
local MatchScoreState = require(script.Parent.Parent.Match.MatchScoreState)
local OverviewCamera = require(script.Parent.OverviewCamera)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TeamRulesModule = require(ReplicatedStorage.Shared.Modules.TeamRulesModule)
local TeamSelectScreen = require(script.Parent.TeamSelectScreen)
local TeamServiceClient = require(script.Parent.TeamServiceClient)
local TeamSwitchButton = require(script.Parent.TeamSwitchButton)

AllyHighlights.new()
OverviewCamera.observe()

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local selectScreen = TeamSelectScreen.new(playerGui)
local teams: { Team } = {}
local isChoosing = false

local function showCaptures()
	for _, team in teams do
		selectScreen:setCaptures(team.Name, MatchScoreState.getCaptures(team.Name))
	end
end

-- Só para exibição: quem decide a entrada é o server. As contagens são só de jogadores
local function refreshSelectScreen()
	local isShown = player.Team == nil
	selectScreen:setVisible(isShown)
	Cursor.setVisible("TeamSelect", isShown)
	ActionLock.set("TeamSelect", isShown)

	for index, team in teams do
		local otherTeam = teams[if index == 1 then 2 else 1]
		local playerCount = #team:GetPlayers()
		selectScreen:setPlayerCount(team.Name, playerCount)
		selectScreen:setAvailable(
			team.Name,
			TeamRulesModule.canJoin(playerCount, #otherTeam:GetPlayers())
		)
	end
end

for _, settings in TeamConfig.Teams do
	table.insert(teams, Teams:WaitForChild(settings.Name) :: Team)
end
for _, team in teams do
	team.PlayerAdded:Connect(refreshSelectScreen)
	team.PlayerRemoved:Connect(refreshSelectScreen)
end
player:GetPropertyChangedSignal("Team"):Connect(refreshSelectScreen)
MatchScoreState.onCapturesChanged(showCaptures)
selectScreen:onChosen(function(teamName)
	if isChoosing then
		return
	end

	isChoosing = true
	local response = TeamServiceClient.chooseTeam(teamName)
	isChoosing = false
	selectScreen:setMessage(if response.Success then "" else response.Message)
end)
showCaptures()
refreshSelectScreen()

local button = TeamSwitchButton.new(playerGui)
button:onPressed(function()
	local response = TeamServiceClient.switchTeam()
	if not response.Success then
		button:showMessage(response.Message)
	end
end)
