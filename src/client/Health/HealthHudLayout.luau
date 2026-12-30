--!strict
-- A que altura a vida fica, conforme a entrada e o tamanho da tela. Quem se empilha sobre ela usa
-- a mesma conta. A tela entra em pixels reais; a altura sai na unidade do contêiner escalado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

local CONFIG = HealthConfig.Hud

local HealthHudLayout = {}

HealthHudLayout.WIDTH = CONFIG.BarWidth
HealthHudLayout.HEIGHT = CONFIG.ShieldBarHeight + CONFIG.BarGap + CONFIG.HealthBarHeight

-- No toque sobe, para não cobrir o analógico
local function computeTouch(screenSize: Vector2): number
	local isPhone = math.min(screenSize.X, screenSize.Y) <= CONFIG.PhoneMaxAxis

	local offset = if isPhone then CONFIG.PhoneBottomOffset else CONFIG.BigTouchBottomOffset

	-- O analógico não cresce com a tela
	return offset / ScreenScaleModule.getScale()
end

-- Com mouse e teclado fica ao lado da barra de itens; sem espaço para isso, acima dela
local function computeKeyboard(screenSize: Vector2): number
	local space = (screenSize.X / ScreenScaleModule.getScale() - InventoryConfig.BarWidth) / 2
	local needed = CONFIG.LeftMargin + HealthHudLayout.WIDTH + CONFIG.ObstacleGap

	return if space >= needed then CONFIG.BottomOffset else CONFIG.RaisedBottomOffset
end

function HealthHudLayout.computeBottomOffset(isTouch: boolean, screenSize: Vector2): number
	return if isTouch then computeTouch(screenSize) else computeKeyboard(screenSize)
end

return table.freeze(HealthHudLayout)
