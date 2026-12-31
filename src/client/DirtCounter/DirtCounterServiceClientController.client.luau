--!strict
-- Entrada do contador de terra: acompanha o estoque que o server informa. Quando ele aparece é
-- decidido pelo HudVisibility.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementServiceClient =
	require(script.Parent.Parent.BlockPlacement.BlockPlacementServiceClient)
local DirtCounterConfig = require(ReplicatedStorage.Shared.DirtCounterConfig)
local DirtCounterHud = require(script.Parent.DirtCounterHud)
local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local HealthHudLayout = require(script.Parent.Parent.Health.HealthHudLayout)
local HudVisibility = require(script.Parent.Parent.Hud.HudVisibility)

local player = Players.LocalPlayer
local hud = DirtCounterHud.new(player:WaitForChild("PlayerGui"))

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

BlockPlacementServiceClient.onCountChanged(onCountChanged)
HudVisibility.observe(function(_humanoid, isVisible)
	hud:setVisible(isVisible)
	-- A tela desligada pode não ter avisado a última mudança de tamanho
	if isVisible then
		applyPosition()
	end
end)
