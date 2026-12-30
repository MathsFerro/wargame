--!strict
-- Escala do HUD em telas grandes. Só visual.

local ScreenScaleConfig = {
	-- Até este tamanho de tela o HUD usa as medidas em pixels como são; acima, cresce junto
	ReferenceSize = Vector2.new(1280, 720),
}

return table.freeze(ScreenScaleConfig)
