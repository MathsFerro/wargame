--!strict
-- Entrada do contador de terra: acompanha o estoque que o server informa. Quando ele aparece é
-- decidido pelo HudVisibility. Monta sobre ele o ícone do boost de XP.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementServiceClient =
	require(script.Parent.Parent.BlockPlacement.BlockPlacementServiceClient)
local DirtCounterConfig = require(ReplicatedStorage.Shared.DirtCounterConfig)
local DirtCounterHud = require(script.Parent.DirtCounterHud)
local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local HealthHudLayout = require(script.Parent.Parent.Health.HealthHudLayout)
local HudVisibility = require(script.Parent.Parent.Hud.HudVisibility)
local XpBoostHud = require(script.Parent.Parent.XpBoost.XpBoostHud)
local XpBoostServiceClient = require(script.Parent.Parent.XpBoost.XpBoostServiceClient)

local player = Players.LocalPlayer
local hud = DirtCounterHud.new(player:WaitForChild("PlayerGui"))
local boostHud = XpBoostHud.new(hud:getContainer())

local previousCount: number? = nil

-- Logo acima da vida, e do mesmo tamanho relativo que ela
local function applyPosition()
	local ownScale = HealthHudLayout.computeOwnScale(hud:getScreenSize())
	local bottomOffset = HealthConfig.Hud.BottomOffset
		+ HealthHudLayout.HEIGHT * ownScale
		+ DirtCounterConfig.HealthGap
	hud:place(bottomOffset, ownScale)
end

local function onCountChanged(count: number, limit: number, isReset: boolean)
	local delta = if previousCount then count - previousCount else 0
	previousCount = count
	hud:setCount(count, limit)

	if isReset then
		hud:reset()
	elseif delta > 0 then
		hud:playGain(delta)
	elseif delta < 0 then
		hud:playSpend()
	end
end

hud:onScreenSizeChanged(applyPosition)

XpBoostServiceClient.observe(function(state)
	boostHud:show(state)
	hud:setGainAside(state ~= nil)
end)
XpBoostServiceClient.observeStart(function()
	boostHud:announce()
end)
XpBoostServiceClient.observeAnnouncement(function(name, isExtra)
	boostHud:queueAnnouncement(name, isExtra)
end)

BlockPlacementServiceClient.onCountChanged(onCountChanged)
HudVisibility.observe(function(_humanoid, isVisible)
	hud:setVisible(isVisible)
	-- A tela desligada pode não ter avisado a última mudança de tamanho
	if isVisible then
		applyPosition()
	end
	boostHud:setOnScreen(isVisible)
end)
