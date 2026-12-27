--!strict
-- A que altura a vida fica, conforme a entrada e o tamanho da tela. Quem se empilha sobre ela usa
-- a mesma conta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)

local CONFIG = HealthConfig.Hud

local HealthHudLayout = {}

HealthHudLayout.WIDTH = CONFIG.BarWidth + CONFIG.NumberGap + CONFIG.NumberWidth
HealthHudLayout.HEIGHT = CONFIG.ShieldBarHeight + CONFIG.BarGap + CONFIG.HealthBarHeight

-- No toque sobe, para não cobrir o analógico
local function computeTouch(screenSize: Vector2): number
	local isPhone = math.min(screenSize.X, screenSize.Y) <= CONFIG.PhoneMaxAxis

	return if isPhone then CONFIG.PhoneBottomOffset else CONFIG.BigTouchBottomOffset
end

-- Com mouse e teclado fica ao lado da barra de itens; sem espaço para isso, acima dela
local function computeKeyboard(screenSize: Vector2): number
	local space = (screenSize.X - InventoryConfig.BarWidth) / 2
	local needed = CONFIG.LeftMargin + HealthHudLayout.WIDTH + CONFIG.ObstacleGap

	return if space >= needed then CONFIG.BottomOffset else CONFIG.RaisedBottomOffset
end

function HealthHudLayout.computeBottomOffset(isTouch: boolean, screenSize: Vector2): number
	return if isTouch then computeTouch(screenSize) else computeKeyboard(screenSize)
end

return table.freeze(HealthHudLayout)
