--!strict
-- Sensação de velocidade ao correr: campo de visão e riscos de vento. Só visual. Tempos em
-- segundos. Raios em fração da distância do centro até a borda da tela; comprimentos, até o canto.

local SprintEffectConfig = {
	FieldOfViewBoost = 8, -- graus somados ao campo de visão
	Spring = table.freeze({ Frequency = 2.5, DampingRatio = 1 }), -- rapidez com que entra e sai

	Wind = table.freeze({
		LineCount = 16, -- riscos na tela ao mesmo tempo
		Color = Color3.new(1, 1, 1),
		Thickness = 2, -- em pixels
		MinLength = 0.08,
		MaxLength = 0.2,
		-- Onde o risco nasce: longe do centro, para não atrapalhar a mira
		MinStartRadius = 0.65,
		MaxStartRadius = 0.95,
		Travel = 0.3, -- quanto o risco avança para fora durante a vida
		MinLifetime = 0.2,
		MaxLifetime = 0.4,
		MinTransparency = 0.6, -- no ponto mais visível
	}),
}

return table.freeze(SprintEffectConfig)
