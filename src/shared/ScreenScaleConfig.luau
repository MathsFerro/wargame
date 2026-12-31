--!strict
-- Escala do HUD em telas grandes e no celular. Só visual.

local TouchButtonConfig = require(script.Parent.TouchButtonConfig)

local ScreenScaleConfig = {
	-- Até este tamanho de tela o HUD usa as medidas em pixels como são; acima, cresce junto
	ReferenceSize = Vector2.new(1280, 720),

	-- No celular por toque o HUD encolhe com a altura da tela: altura / referência, até o mínimo
	PhoneReferenceHeight = 500,
	PhoneMinScale = 0.7,
	-- Mesmo limite do menor lado da tela que o analógico e o pulo do Roblox usam
	PhoneMaxAxis = TouchButtonConfig.PhoneMaxAxis,
	MinTouchSize = 44, -- nenhum alvo de toque encolhe além disto
}

return table.freeze(ScreenScaleConfig)
