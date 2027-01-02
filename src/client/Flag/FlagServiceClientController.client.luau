--!strict
-- Entrada da bandeira no client: o que cada uma mostra, o placar de capturas e o cronômetro.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local FlagHud = require(script.Parent.FlagHud)
local FlagView = require(script.Parent.FlagView)
local LevelUpState = require(script.Parent.Parent.Progression.LevelUpState)
local LoadoutScreenState = require(script.Parent.Parent.Loadout.LoadoutScreenState)
local MatchScoreState = require(script.Parent.Parent.Match.MatchScoreState)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local hud = FlagHud.new(playerGui)
local views: { [Instance]: FlagView.FlagView } = {}

local function addFlag(model: Instance)
	if not model:IsA("Model") or views[model] then
		return
	end

	local root = model:WaitForChild("Root") :: BasePart
	-- Pode ter saído do mapa, ou já ter sido criada, durante a espera
	if model:IsDescendantOf(workspace) and not views[model] then
		views[model] = FlagView.new(model, root, playerGui)
	end
end

local function removeFlag(model: Instance)
	local view = views[model]
	if view then
		views[model] = nil
		view:Destroy()
	end
end

local function refreshHud()
	for _, settings in TeamConfig.Teams do
		hud:setCaptures(settings.Name, MatchScoreState.getCaptures(settings.Name))
	end
	hud:setOwnTeam(if player.Team then player.Team.Name else nil)
	-- O aviso de subida de nível ocupa o mesmo lugar
	hud:setVisible(not LoadoutScreenState.isOpen() and not LevelUpState.isVisible())
end

MatchScoreState.onCapturesChanged(refreshHud)
player:GetPropertyChangedSignal("Team"):Connect(refreshHud)
LoadoutScreenState.onChanged(refreshHud)
LevelUpState.onChanged(refreshHud)
refreshHud()

CollectionService:GetInstanceAddedSignal(FlagConfig.Tag):Connect(addFlag)
CollectionService:GetInstanceRemovedSignal(FlagConfig.Tag):Connect(removeFlag)
for _, model in CollectionService:GetTagged(FlagConfig.Tag) do
	task.spawn(addFlag, model)
end

local shownSeconds: number? = nil

local function updateTimer(now: number)
	local seconds = MatchScoreState.getRemainingSeconds(now)
	if seconds ~= shownSeconds then
		shownSeconds = seconds
		hud:setTime(seconds)
	end
end

RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	updateTimer(now)
	for _, view in views do
		view:update(now)
	end
end)
