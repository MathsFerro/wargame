--!strict
-- Tamanho da barra de itens na tela. Quem precisa caber ao lado dela usa a mesma conta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

local InventoryHudLayout = {}

-- Em tela de celular a barra encolhe com qualquer entrada, inclusive mouse e teclado
function InventoryHudLayout.getScale(): number
	return if ScreenScaleModule.isPhone()
		then InventoryConfig.PhoneScale
		else ScreenScaleModule.getScale()
end

-- Em pixels da tela
function InventoryHudLayout.getWidth(): number
	return InventoryConfig.BarWidth * InventoryHudLayout.getScale()
end

return table.freeze(InventoryHudLayout)
