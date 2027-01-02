--!strict
-- Entrada do alerta de bandeira roubada: o texto fica enquanto um inimigo carrega a bandeira do
-- próprio time, e a sirene dispara a cada pegada.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FlagAlert = require(script.Parent.FlagAlert)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local LevelUpState = require(script.Parent.Parent.Progression.LevelUpState)
local LoadoutScreenState = require(script.Parent.Parent.Loadout.LoadoutScreenState)
local MatchState = require(script.Parent.Parent.Match.MatchState)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local player = Players.LocalPlayer
local alert = FlagAlert.new(player:WaitForChild("PlayerGui"))
local connections: { [Instance]: RBXScriptConnection } = {}

local function isOwnFlag(model: Instance): boolean
	local team = player.Team

	return team ~= nil and model:GetAttribute(FlagConfig.TeamAttribute) == team.Name
end

local function refreshPlacement()
	local placement: FlagAlert.Placement? = nil
	if not LoadoutScreenState.isOpen() then
		-- O placar some durante o "LEVEL UP!", que fica logo abaixo do lugar dele
		local aliveSlot: FlagAlert.Placement = if LevelUpState.isVisible()
			then "ScoreSlot"
			else "BelowScore"
		placement = if player:GetAttribute(TeamConfig.DeadAttribute) then "Dead" else aliveSlot
	end

	alert:setPlacement(placement)
end

local function isStolen(model: Instance): boolean
	return model:GetAttribute(FlagConfig.StateAttribute) == FlagConfig.States.Carried
		and not MatchState.isIntermission()
end

-- Põe o texto conforme o estado atual, sem a sirene: entrar no time com a bandeira já carregada
-- não é uma pegada
local function syncAlert()
	alert:stop()
	for model in connections do
		if isOwnFlag(model) and isStolen(model) then
			alert:showText()
		end
	end
end

local function watchFlag(model: Instance)
	if connections[model] then
		return
	end

	local signal = model:GetAttributeChangedSignal(FlagConfig.StateAttribute)
	connections[model] = signal:Connect(function()
		if not isOwnFlag(model) then
			return
		end

		if not isStolen(model) then
			alert:stop()
			return
		end

		alert:showText()
		alert:startAlarm()
	end)
	syncAlert()
end

local function unwatchFlag(model: Instance)
	local connection = connections[model]
	if not connection then
		return
	end

	connections[model] = nil
	connection:Disconnect()
	if isOwnFlag(model) then
		alert:stop()
	end
end

player:GetPropertyChangedSignal("Team"):Connect(syncAlert)
MatchState.onChanged(function()
	if MatchState.isIntermission() then
		alert:stop()
	end
end)
player:GetAttributeChangedSignal(TeamConfig.DeadAttribute):Connect(refreshPlacement)
LoadoutScreenState.onChanged(refreshPlacement)
LevelUpState.onChanged(refreshPlacement)
refreshPlacement()

CollectionService:GetInstanceAddedSignal(FlagConfig.Tag):Connect(watchFlag)
CollectionService:GetInstanceRemovedSignal(FlagConfig.Tag):Connect(unwatchFlag)
for _, model in CollectionService:GetTagged(FlagConfig.Tag) do
	watchFlag(model)
end
