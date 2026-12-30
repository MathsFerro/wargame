--!strict
-- Entrada dos mapas no client: a tela de loading, e o avanço da barra, enquanto o server troca o
-- mapa.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local Cursor = require(script.Parent.Parent.Input.Cursor)
local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local MapImage = require(script.Parent.MapImage)
local MapLoadingScreen = require(script.Parent.MapLoadingScreen)
local findMap = require(script.Parent.findMap)

local config = MapConfig.Loading

local player = Players.LocalPlayer
local screen = MapLoadingScreen.new(player:WaitForChild("PlayerGui"))
local progressConnection: RBXScriptConnection? = nil

-- A terra é Persistent: chega inteira ao client
local function isMapReady(mapId: string): boolean
	local mound = workspace:FindFirstChild(BlockConfig.Mound.ModelName)

	return mound ~= nil and mound:GetAttribute(MapConfig.MapIdAttribute) == mapId
end

-- Segue o tempo do loading, mas não passa de UnreadyCap enquanto o mapa não chegou
local function findTarget(mapId: string): number
	local endsAt = workspace:GetAttribute(MapConfig.LoadingEndsAtAttribute)
	if type(endsAt) ~= "number" then
		return 0
	end

	local remaining = endsAt - workspace:GetServerTimeNow() - config.FullHold
	local target = math.clamp(1 - remaining / (MapConfig.LoadingDuration - config.FullHold), 0, 1)

	return if isMapReady(mapId) then target else math.min(target, config.UnreadyCap)
end

local function stopProgress()
	if progressConnection then
		progressConnection:Disconnect()
		progressConnection = nil
	end
end

local function startProgress(mapId: string)
	local progress = 0
	progressConnection = RunService.RenderStepped:Connect(function(deltaTime)
		local step = progress + config.FillRate * deltaTime
		progress = math.max(progress, math.min(findTarget(mapId), step))
		screen:setProgress(progress)
	end)
end

local function refresh()
	stopProgress()

	local mapId = workspace:GetAttribute(MapConfig.LoadingAttribute)
	local map = if type(mapId) == "string" then findMap(mapId) else nil
	if map then
		screen:show(map)
		startProgress(map.Id)
	else
		screen:hide()
	end

	Cursor.setVisible("MapLoading", map ~= nil)
	ActionLock.set("MapLoading", map ~= nil)
end

workspace:GetAttributeChangedSignal(MapConfig.LoadingAttribute):Connect(refresh)
refresh()
task.spawn(MapImage.preload)
