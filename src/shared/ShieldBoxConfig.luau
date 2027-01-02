--!strict
-- Caixa de Shields: estoque, uso e visual. A queda e a destruição estão no DeployableBoxConfig,
-- e o valor do escudo no HealthConfig. Distâncias em studs e tempos em segundos.

local ShieldBoxConfig = {
	Tag = "ShieldBox",
	FolderName = "ShieldBoxes",
	ModelName = "ShieldBox", -- a malha "ShieldBox/Body" do ItemMeshConfig
	StockAttribute = "Stock", -- usos que restam, escrito só pelo server

	Stock = 9, -- cada uso enche um segmento do escudo

	Prompt = table.freeze({
		Name = "ShieldBoxPrompt",
		ActionText = "Get Shield",
		ObjectText = "Shield Box ({stock} left)",
		KeyCode = Enum.KeyCode.E,
		HoldDuration = 1,
		MaxDistance = 8,
		Height = 0.75, -- acima do centro do corpo, para a própria caixa não o esconder
		UIOffset = Vector2.new(0, 60), -- em pixels, para cima, sem cobrir o anel do tempo
	}),

	Server = table.freeze({
		DistanceTolerance = 4, -- o personagem no server fica atrás do visto pelo client
		-- Entre um uso e outro do mesmo jogador. Menor que o HoldDuration, para a variação da rede
		-- não recusar apertos seguidos
		MinUseInterval = 0.15,
	}),

	-- Ícone sobre a caixa, visto só pelo time do dono
	Icon = table.freeze({
		Height = 2.4, -- acima do corpo da caixa
		MaxDistance = 125, -- studs a partir da câmera
		Scale = 0.8,
	}),

	-- Sound montado no Studio, em ReplicatedStorage.Sounds, ouvido só por quem recebe o escudo
	EquipSoundName = "ShieldEquipSound",

	-- Brilho azul nas bordas com escudos, a cada escudo recebido
	Vignette = table.freeze({
		Color = Color3.fromRGB(70, 170, 255),
		EdgeSize = 0.14, -- fração da tela coberta a partir de cada borda
		EdgeTransparency = 0.6, -- na borda, no auge
		Spring = table.freeze({ Frequency = 0.8, DampingRatio = 1 }), -- como o brilho some
		RiseSpring = table.freeze({ Frequency = 1.5, DampingRatio = 1 }), -- como os escudos sobem
		RiseDistance = 0.25, -- quanto os escudos sobem, em fração da altura da tela
		IconScale = 1.4,
		-- Onde cada escudo para de subir, em frações da tela: embaixo, longe da mira e dos
		-- cantos dos controles de toque
		IconPositions = table.freeze({
			Vector2.new(0.3, 0.8),
			Vector2.new(0.4, 0.86),
			Vector2.new(0.5, 0.78),
			Vector2.new(0.6, 0.86),
			Vector2.new(0.7, 0.8),
		}),
	}),
}

return table.freeze(ShieldBoxConfig)
