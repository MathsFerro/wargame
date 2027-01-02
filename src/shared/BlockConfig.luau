--!strict
-- Blocos destrutíveis: vida, reação ao dano, quebra e monte de terra.

export type BrokenBlock = {
	cframe: CFrame,
	size: Vector3,
	color: Color3,
	material: Enum.Material,
	isDug: boolean, -- quebrado pela pá
	isHollow: boolean?, -- sem corpo visível, como o arame: só os pedacinhos aparecem
}

local BlockConfig = {
	Tag = "DestructibleBlock",
	HealthAttribute = "Health",
	MaxHealth = 75, -- 5 tiros ou 1 golpe de pá
	BlockSize = 3, -- aresta do cubo, em studs

	-- Duração da reação. Na quebra não há espera: o bloco some na hora
	HitDuration = 0.5,

	-- Quanto o client espera o server confirmar o dano que previu no próprio tiro, em segundos
	PredictionLifetime = 1,

	-- A cor do bloco avança até DamageColor conforme perde vida. MaxTint é o quanto chega no fim
	DamageColor = Color3.fromRGB(230, 50, 50),
	MaxTint = 0.55,
	-- Mudança menor que esta não se vê e não repinta as peças. Vale também para as construções
	MinTintStep = 0.01,

	-- A mola vai de 0 (parado) a 1 (abaixado) e balança até parar. Só o client a usa
	HitSpring = table.freeze({
		Frequency = 3.5,
		DampingRatio = 0.45,
		Impulse = 38,
		Distance = 0.2, -- quanto o bloco desce com a mola em 1, em studs
	}),

	-- Efeito de quebra, só no client. Durações em segundos, distâncias em studs
	Pop = table.freeze({
		ShrinkDuration = 0.25,
		ShrinkSpring = table.freeze({
			Frequency = 4,
			DampingRatio = 1,
		}),
		DebrisCount = 6,
		-- Numa quebra em grupo (explosão), só os primeiros blocos encolhem e soltam pedacinhos
		MaxShrinkBlocks = 12,
		MaxDebrisBlocks = 6,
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

	-- Terra do mapa (monte, trincheiras, encostas e colinas da borda), pré-montada no place em faixas
	-- que são recortadas em blocos onde são atingidas. O bloco herda a cor e o material da faixa, que
	-- pode ser de grama; Color e Material são os da terra comum
	Mound = table.freeze({
		ModelName = "DirtMound",
		StripTag = "DirtMoundStrip", -- a faixa não tem a tag dos blocos: não tem vida
		-- As árvores das colinas, dentro do monte para voltarem com ele. Cada uma é um Model com o
		-- tronco no centro de um bloco, que é o apoio dela
		TreesName = "Trees",
		-- Volume onde pode haver faixas: largura, altura e comprimento, em blocos. Centrado na
		-- origem, apoiado no chão. É também o contorno do mapa, onde ficam as barreiras do limite
		BlockCount = Vector3.new(156, 16, 324),
		SlopeTag = "HillSlope", -- as encostas lisas, que são WedgeParts
		BumpTag = "GroundBump", -- os morrinhos do chão, esferas quase todas enterradas
		-- Quando o bloco foi recortado, para o client dar o quique que o dano já aplicado não dá
		CarvedAtAttribute = "CarvedAt",
		CarveReactionWindow = 1, -- em segundos desde o recorte
		Color = Color3.fromRGB(134, 94, 62),
		Material = Enum.Material.Ground,
	}),

	-- O chão cavável, montado pelo server ao carregar o mapa no lugar do chão maciço do place. São
	-- faixas como as do monte, abaixo de Y = 0
	Floor = table.freeze({
		Tag = "DirtFloorStrip", -- nas faixas do chão, além da StripTag: tiros não as cavam
		Layers = 10, -- blocos de profundidade, até a bedrock
		TopCell = -1, -- altura da primeira camada, na grade dos blocos
		ChunkBlocks = 32, -- lado de cada faixa intacta, em blocos
		BedrockThickness = 2, -- em studs
		BedrockColor = Color3.fromRGB(38, 38, 44),
		BedrockMaterial = Enum.Material.Slate,
		-- O que não se cava, em nenhuma profundidade: o piso dos spawns, as bandeiras e os laguinhos.
		-- Cada área é aumentada até a borda dos blocos
		FlagHalfSize = 6, -- do centro do marcador, em studs
		WaterMargin = 3, -- além da água, em studs
		-- Nomes no Map do place
		GroundName = "Ground",
		SpawnsName = "Spawns",
		BarriersName = "Barriers",
		IslandName = "Island",
		IslandEdgeName = "Edge",
		DecorationName = "Decoration",
	}),
}

return table.freeze(BlockConfig)
