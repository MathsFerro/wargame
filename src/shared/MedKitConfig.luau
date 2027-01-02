--!strict
-- Caixa médica: cura e visual da área. A queda e a destruição estão no DeployableBoxConfig. O
-- server aplica as regras; o client usa o raio e o visual. Distâncias em studs e tempos em
-- segundos.

local MedKitConfig = {
	Tag = "MedKit",
	FolderName = "MedKits",
	ModelName = "MedKit", -- a malha "MedKit/Body" do ItemMeshConfig

	Radius = 17.5, -- da área de cura, uma esfera centrada na base da caixa
	Heal = table.freeze({
		Amount = 3,
		Interval = 1,
		DamagePause = 2, -- sem cura depois de tomar dano
		CheckInterval = 0.2, -- de quanto em quanto se confere quem está na área
	}),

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

	-- Sound montado no Studio, em ReplicatedStorage.Sounds, ouvido só por quem é curado
	HealSoundName = "HealSound",

	-- Brilho verde na parte de baixo da tela a cada cura
	Vignette = table.freeze({
		Color = Color3.fromRGB(150, 255, 170),
		EdgeSize = 0.22, -- fração da altura da tela
		EdgeTransparency = 0.6, -- na borda, no auge
		Spring = table.freeze({ Frequency = 1.2, DampingRatio = 1 }), -- como o brilho some
	}),
}

return table.freeze(MedKitConfig)
