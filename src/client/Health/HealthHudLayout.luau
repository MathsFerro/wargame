--!strict
-- De que tamanho a vida fica no canto, conforme a tela. A terra, empilhada sobre ela, usa a mesma
-- conta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local InventoryHudLayout = require(script.Parent.Parent.Inventory.InventoryHudLayout)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

local CONFIG = HealthConfig.Hud

local HealthHudLayout = {}

HealthHudLayout.WIDTH = CONFIG.BarWidth
HealthHudLayout.HEIGHT = CONFIG.ShieldBarHeight + CONFIG.BarGap + CONFIG.HealthBarHeight

-- Reduz o necessário para não passar por cima da barra de itens. A tela entra em pixels reais
function HealthHudLayout.computeOwnScale(screenSize: Vector2): number
	local preferred = if ScreenScaleModule.isPhone() then CONFIG.PhoneScale else 1
	local space = (screenSize.X - InventoryHudLayout.getWidth()) / 2
	local available = space / ScreenScaleModule.getScale() - CONFIG.LeftMargin - CONFIG.ObstacleGap

	return math.clamp(available / HealthHudLayout.WIDTH, CONFIG.MinScale, preferred)
end

return table.freeze(HealthHudLayout)
