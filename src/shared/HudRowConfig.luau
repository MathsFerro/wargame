--!strict
-- Linhas de ícone e valor do HUD (vida e terra). Medidas em pixels.

local HudRowConfig = {
	IconSize = 36,
	IconGap = 6,
	-- A mesma largura nas duas linhas; cabe "100%" e "60/60"
	TextWidth = 72,
	TextSize = 24,
}

return table.freeze(HudRowConfig)
