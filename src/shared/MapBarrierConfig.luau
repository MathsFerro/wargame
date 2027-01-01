--!strict
-- O campo de força que mostra a barreira do limite do mapa a quem chega perto dela. Só visual: quem
-- segura o jogador é a barreira invisível de Map.Barriers. Valores iniciais, distâncias em studs.

local MapBarrierConfig = {
	-- Do jogador até a barreira: onde o campo começa a aparecer e onde está todo visível
	VisibleDistance = 24,
	FullDistance = 7,
	Radius = 13, -- da região que aparece em volta do jogador; some aos poucos até a borda dela
	Inset = 0.15, -- para dentro do mapa, para não disputar a face com a borda da terra
	Color = Color3.fromRGB(90, 225, 255),

	-- Os hexágonos ficam parados no mundo; só a região visível acompanha o jogador
	Hexagon = table.freeze({
		Side = 2,
		LineThickness = 0.14,
		LineDepth = 0.05,
		Transparency = 0.1, -- no centro da região, com o campo todo visível
	}),

	-- Ondas que saem do centro da região
	Wave = table.freeze({
		Speed = 3, -- radianos por segundo
		Spacing = 0.7, -- radianos por stud
		Strength = 0.45, -- quanto a linha apaga entre duas ondas, de 0 a 1
	}),

	-- Brilho atrás dos hexágonos, em círculos sobrepostos
	Glow = table.freeze({
		Layers = 6,
		LayerOpacity = 0.06,
		PixelsPerStud = 12,
	}),
}

return table.freeze(MapBarrierConfig)
