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
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local TouchInput = require(script.Parent.Parent.Input.TouchInput)

local player = Players.LocalPlayer
local hud = DirtCounterHud.new(player:WaitForChild("PlayerGui"))

local isTouchInput = false
local previousCount: number? = nil

local function isPhone(screenSize: Vector2): boolean
	return math.min(screenSize.X, screenSize.Y) <= HealthConfig.Hud.PhoneMaxAxis
end

-- No tablet por toque vai para o canto, que fica livre; no resto o canto é da vida ou do
-- analógico, e a terra fica logo acima da vida
local function applyPosition()
	local screenSize = hud:getScreenSize()
	if isTouchInput and not isPhone(screenSize) then
		-- Sem crescer, para não subir sobre o analógico
		local margin = DirtCounterConfig.CornerBottomMargin / ScreenScaleModule.getScale()
		hud:setBottomOffset(margin)
		return
	end

	local healthBottom = HealthHudLayout.computeBottomOffset(isTouchInput, screenSize)
	hud:setBottomOffset(healthBottom + HealthHudLayout.HEIGHT + DirtCounterConfig.HealthGap)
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

TouchInput.observe(function(isTouch)
	isTouchInput = isTouch
	applyPosition()
end)
hud:onScreenSizeChanged(applyPosition)

BlockPlacementServiceClient.onCountChanged(onCountChanged)
HudVisibility.observe(function(_humanoid, isVisible)
	hud:setVisible(isVisible)
	-- A tela desligada pode não ter avisado a última mudança de tamanho
	if isVisible then
		applyPosition()
	end
end)
