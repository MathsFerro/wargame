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

-- Da borda de baixo ao alto do nome do item equipado, em pixels da tela
function InventoryHudLayout.getTop(): number
	local name = InventoryConfig.Name
	local height = InventoryConfig.MarginBottom
		+ InventoryConfig.EquippedSize
		+ name.Gap
		+ name.Height

	return height * InventoryHudLayout.getScale()
end

return table.freeze(InventoryHudLayout)
