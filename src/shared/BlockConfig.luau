--!strict
-- Blocos destrutíveis: vida, reação ao dano, quebra e monte de terra.

export type BrokenBlock = {
	cframe: CFrame,
	size: Vector3,
	color: Color3,
	material: Enum.Material,
	isDug: boolean, -- quebrado pela pá
}

local BlockConfig = {
	Tag = "DestructibleBlock",
	HealthAttribute = "Health",
	MaxHealth = 75, -- 3 tiros ou 1 golpe de pá
	BlockSize = 4, -- aresta do cubo, em studs

	-- Duração da reação. Na quebra não há espera: o bloco some na hora
	HitDuration = 0.5,

	-- Quanto o client espera o server confirmar o dano que previu no próprio tiro, em segundos
	PredictionLifetime = 1,

	-- A cor do bloco avança até DamageColor conforme perde vida. MaxTint é o quanto chega no fim
	DamageColor = Color3.fromRGB(230, 50, 50),
	MaxTint = 0.55,

	-- A mola vai de 0 (bloco original) a 1 (encolhido) e balança até parar. Só o client a usa
	HitSpring = table.freeze({
		Frequency = 3.5,
		DampingRatio = 0.45,
		Impulse = 38,
		-- Quanto o bloco encolhe com a mola em 1; negativa, ele passa um pouco do tamanho original
		Shrink = 0.25,
		-- Limites do tamanho em relação ao original
		MinScale = 0.75,
		MaxScale = 1.04,
	}),

	-- Efeito de quebra, só no client. Durações em segundos, distâncias em studs
	Pop = table.freeze({
		ShrinkDuration = 0.25,
		ShrinkSpring = table.freeze({
			Frequency = 4,
			DampingRatio = 1,
		}),
		DebrisCount = 6,
		DebrisSize = 0.7,
		DebrisDuration = 0.6,
		DebrisSpeed = 14, -- horizontal, em studs por segundo
		DebrisLift = 22, -- para cima, em studs por segundo
		-- Cada pedacinho sorteia entre esta fração e o total de DebrisSpeed e DebrisLift
		DebrisMinSpeedRatio = 0.5,
		-- Distância máxima do centro em que nasce, como fração do tamanho do bloco em cada eixo
		DebrisSpreadRatio = 0.25,
		DebrisGravity = 90, -- em studs por segundo ao quadrado
		PoolSize = 50, -- objetos criados antes da primeira quebra
	}),

	-- Som da quebra com a pá, sorteado entre os de ReplicatedStorage.Sounds.<FolderName>. Distâncias em studs
	DigSound = table.freeze({
		FolderName = "Dirt",
		MinDistance = 10, -- até aqui, volume cheio
		MaxDistance = 60, -- daqui em diante, silêncio
	}),

	-- Monte de blocos de terra apoiado no chão
	Mound = table.freeze({
		BaseCenter = Vector3.zero, -- centro da face de baixo
		BlockCount = Vector3.new(6, 3, 4), -- largura, altura e profundidade, em blocos
		Color = Color3.fromRGB(134, 94, 62),
		Material = Enum.Material.Ground,
	}),
}

return table.freeze(BlockConfig)
