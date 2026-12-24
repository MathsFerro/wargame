--!strict
-- Blocos destrutíveis: vida e reação ao golpe.
local BlockConfig = {
	Tag = "DestructibleBlock",
	HealthAttribute = "Health",
	MaxHealth = 100,

	-- Duração da reação. No golpe final, o bloco é destruído ao fim dela
	HitDuration = 0.3,
	HitColor = Color3.fromRGB(230, 50, 50),

	-- A mola vai de 0 (bloco original) a 1 (golpe cheio) e volta. Só o client a usa
	HitSpring = table.freeze({
		Frequency = 5,
		DampingRatio = 0.35,
		Impulse = 50,
		-- Quanto o bloco encolhe com a mola em 1
		Squash = 0.12,
		-- Limites do tamanho em relação ao original
		MinScale = 0.85,
		MaxScale = 1.15,
	}),
}

return table.freeze(BlockConfig)
