--!strict
-- Caixa médica: queda, cura, destruição e visual. O server aplica as regras; o client usa o
-- raio e o visual. Distâncias em studs e tempos em segundos.

local TeamConfig = require(script.Parent.TeamConfig)

local MedKitConfig = {
	-- Uma caixa por jogador, com o servidor cheio
	PoolSize = TeamConfig.MaxPlayersPerTeam * #TeamConfig.Teams,
	FolderName = "MedKits",

	-- Como o client e os raios reconhecem uma caixa no mapa
	Tag = "MedKit",
	TeamAttribute = "Team", -- nome do time do dono
	HealthAttribute = "Health", -- acertos que ainda aguenta
	PositionAttribute = "Position", -- centro da base

	DropDistance = 4,
	MinDropDistance = -1, -- colado numa parede, recua até aqui
	DropStep = 0.25, -- de quanto em quanto se procura um lugar em que ela caiba
	Size = Vector3.new(1.6, 0.84, 1.08), -- volume da caixa no chão, igual ao do modelo
	Clearance = 0.35, -- folga até paredes e rampas
	ResettleLift = 0.6, -- de que altura ela volta a cair quando perde o apoio
	MaxFallDistance = 500, -- sem apoio até aqui, a caixa caiu do mapa

	HitsToDestroy = 5, -- tiros ou golpes de pá de inimigos

	Radius = 17.5, -- da área de cura, uma esfera centrada na base da caixa
	Heal = table.freeze({
		Amount = 3,
		Interval = 1,
		DamagePause = 2, -- sem cura depois de tomar dano
		CheckInterval = 0.2, -- de quanto em quanto se confere quem está na área
	}),

	HeldScale = 0.65, -- tamanho do item na mão em relação à caixa no chão

	Area = table.freeze({
		Color = Color3.fromRGB(150, 255, 170),
		Transparency = 0.92,
	}),

	-- Sinais de "+" que sobem dentro da área
	Plus = table.freeze({
		Color = Color3.fromRGB(190, 255, 200),
		Size = 0.8,
		Transparency = 0.35, -- no meio da subida
		Interval = 0.45, -- entre um sinal e outro, por caixa
		Lifetime = 2.5,
		Rise = 3,
		Spread = 0.8, -- fração do raio em que eles nascem
		MaxDistance = 90, -- da câmera até a caixa
		PoolSize = 50,
	}),

	HealthBar = table.freeze({
		Size = UDim2.fromOffset(44, 6),
		Height = 1.5, -- acima do corpo da caixa
		MaxDistance = 150,
		BackgroundColor = Color3.fromRGB(12, 12, 16),
		BackgroundTransparency = 0.3,
		FillColor = Color3.fromRGB(85, 210, 95),
	}),

	-- Sounds montados no Studio, em ReplicatedStorage.Sounds
	Sounds = table.freeze({
		DeployName = "DeployEquipmentSound", -- na caixa solta, para quem está perto
		DestroyName = "CrackSound", -- na caixa destruída, para quem está perto
		HealName = "HealSound", -- só para quem é curado
		MinDistance = 5,
		MaxDistance = 40,
	}),

	-- Brilho verde na parte de baixo da tela a cada cura
	Vignette = table.freeze({
		Color = Color3.fromRGB(150, 255, 170),
		EdgeSize = 0.22, -- fração da altura da tela
		EdgeTransparency = 0.6, -- na borda, no auge
		Spring = table.freeze({ Frequency = 1.2, DampingRatio = 1 }), -- como o brilho some
	}),
}

return table.freeze(MedKitConfig)
