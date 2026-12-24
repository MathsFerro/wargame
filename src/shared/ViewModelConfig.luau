--!strict
-- Itens em 1ª pessoa (braços, peças e animações), recuo e balanço. Tudo aqui é só visual.
-- Para um item novo, basta acrescentar uma entrada em Items.
--
-- Como ler os valores (tudo relativo à câmera):
--   Posição (studs):  X = direita (+) / esquerda (-)
--                     Y = cima (+) / baixo (-)
--                     Z = para trás, perto do rosto (+) / para a frente (-)
--   Rotação (radianos; use math.rad para escrever em graus):
--                     X = ponta sobe (+) / desce (-)
--                     Y = vira para a esquerda (+) / direita (-)
--                     Z = tomba para a esquerda (+) / direita (-)
--   Molas: Frequency é a rapidez (maior = mais rápido). DampingRatio é o balanço
--          (1 = para sem balançar; menor que 1 = passa do ponto e volta).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

export type PartSpec = {
	Name: string,
	Size: Vector3,
	Offset: CFrame, -- posição e giro da peça a partir da mão
	Color: Color3,
}
export type ArmSpec = {
	Limb: string, -- braço do personagem que dá a cor de pele
	Hand: Vector3, -- onde fica a mão, a partir da posição de repouso
	Elbow: Vector3, -- onde fica o cotovelo, a partir da posição de repouso
}
export type SpringSettings = { Frequency: number, DampingRatio: number }
export type Pose = { Spring: SpringSettings, Offset: Vector3, Rotation: Vector3 }
-- O golpe salta para a pose Start, sobe até a pose Peak e volta ao repouso
export type Swing = {
	Spring: SpringSettings,
	StartOffset: Vector3,
	StartRotation: Vector3,
	PeakOffset: Vector3,
	PeakRotation: Vector3,
	RiseDuration: number, -- segundos entre o começo do golpe e o início da volta
}
export type Reload = {
	Spring: SpringSettings,
	Offset: Vector3,
	Rotation: Vector3,
	ReturnDuration: number, -- quantos segundos antes do fim da recarga o item começa a voltar
}
export type Animations = {
	Equip: Pose, -- pose de onde o item sai ao aparecer
	Swing: Swing?, -- golpe
	Reload: Reload?, -- pose mantida durante a recarga
}
export type Item = {
	ToolName: string?, -- Tool que põe o item na mão; o item padrão não tem
	RestOffset: Vector3, -- onde o item fica parado na tela
	Parts: { PartSpec }, -- peças que desenham o item
	Arms: { ArmSpec }, -- braços que o seguram
	Animations: Animations,
}

-- Animação de sacar, usada por todos os itens: sobe de baixo da tela
local EQUIP: Pose = {
	Spring = { Frequency = 4.5, DampingRatio = 1 }, -- rapidez do saque
	Offset = Vector3.new(0, -1, 0), -- de onde o item sai
	Rotation = Vector3.new(-0.8, 0, 0), -- giro com que o item sai
}

local PISTOL: Item = {
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.65, -0.55, -1.85),
	Parts = {
		{
			Name = "Slide",
			Size = Vector3.new(0.26, 0.28, 1.05),
			Offset = CFrame.new(0, 0.15, -0.2),
			Color = Color3.fromRGB(58, 60, 66),
		},
		{
			Name = "Grip",
			Size = Vector3.new(0.23, 0.55, 0.32),
			Offset = CFrame.new(0, -0.22, 0.16) * CFrame.Angles(math.rad(-12), 0, 0),
			Color = Color3.fromRGB(34, 34, 38),
		},
		{
			Name = "Trigger",
			Size = Vector3.new(0.06, 0.16, 0.08),
			Offset = CFrame.new(0, -0.07, -0.1),
			Color = Color3.fromRGB(20, 20, 22),
		},
		{
			Name = "FrontSight",
			Size = Vector3.new(0.06, 0.08, 0.08),
			Offset = CFrame.new(0, 0.33, -0.65),
			Color = Color3.fromRGB(20, 20, 22),
		},
		{
			Name = "RearSight",
			Size = Vector3.new(0.18, 0.08, 0.08),
			Offset = CFrame.new(0, 0.33, 0.24),
			Color = Color3.fromRGB(20, 20, 22),
		},
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.3, 0.2),
			Elbow = Vector3.new(0.1, -0.85, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.15, -0.36, 0.2),
			Elbow = Vector3.new(-0.9, -0.85, 1.2),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da pistola durante a recarga
		Reload = {
			Spring = { Frequency = 3, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.15, 0.1),
			Rotation = Vector3.new(0.5, 0.35, 0.7),
			ReturnDuration = 0.25,
		},
	},
}

-- Inclinação da pá parada: o primeiro ângulo é o do cabo (0 = em pé, -90 = deitado
-- para a frente, abaixo de -90 = lâmina para baixo); o segundo aponta a lâmina para o centro
local SHOVEL_TILT = CFrame.Angles(0, 0, math.rad(12))
	* CFrame.Angles(math.rad(-80), math.rad(0), math.rad(5))

local SHOVEL: Item = {
	ToolName = ShovelConfig.ToolName,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.95, -1.1, -2),
	Parts = {
		{
			Name = "Handle",
			Size = ShovelConfig.Handle.Size,
			Offset = SHOVEL_TILT,
			Color = ShovelConfig.Handle.Color,
		},
		{
			Name = "Blade",
			Size = ShovelConfig.Blade.Size,
			Offset = SHOVEL_TILT * ShovelConfig.Blade.Offset,
			Color = ShovelConfig.Blade.Color,
		},
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = SHOVEL_TILT:PointToWorldSpace(Vector3.new(0, -0.1, 0)),
			Elbow = Vector3.new(0.3, -1.3, 1.3),
		},
		{
			Limb = "Left Arm",
			Hand = SHOVEL_TILT:PointToWorldSpace(Vector3.new(0, 0.6, 0)),
			Elbow = Vector3.new(-1.6, -0.8, 0.6),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Animação do golpe. A volta começa em RiseDuration e precisa terminar
		-- dentro de ShovelConfig.SwingInterval (tempo entre um golpe e outro)
		Swing = {
			-- Rapidez da subida e da volta
			Spring = { Frequency = 5, DampingRatio = 1 },
			-- Começo do golpe: abaixo da pose parada
			StartOffset = Vector3.new(0, -0.5, 0),
			StartRotation = Vector3.new(math.rad(-15), 0, 0),
			-- Fim da subida: a ponta chega perto do centro da tela
			PeakOffset = Vector3.new(-0.15, 0.03, -0.22),
			PeakRotation = Vector3.new(math.rad(45), math.rad(9), 0),
			-- Quanto tempo sobe antes de voltar
			RiseDuration = 0.1,
		},
	},
}

-- Com indexador, para o controlador poder percorrer os itens
local ITEMS: { [string]: Item } = { Pistol = PISTOL, Shovel = SHOVEL }

local ViewModelConfig = {
	Items = table.freeze(ITEMS),
	-- Na mão quando nenhuma Tool de outro item está no personagem
	DefaultItem = PISTOL,

	-- Formato dos braços
	Arm = table.freeze({
		Thickness = 0.32, -- grossura, em studs
		Length = 1.7, -- vai além do cotovelo, para a ponta ficar fora da tela
	}),

	-- Recuo do tiro (só visual, não desloca a mira)
	Recoil = {
		Spring = { Frequency = 5, DampingRatio = 0.6 }, -- como o item volta após o coice
		KickImpulse = Vector3.new(0, 1.5, 12), -- empurrão a cada tiro (cima e para trás)
		PitchImpulse = 9, -- força com que o cano levanta
		YawImpulse = 2, -- força do desvio lateral, sorteado para os dois lados
		RollImpulse = 3, -- força do tombo, sorteado para os dois lados
		MaxKick = 0.35, -- deslocamento máximo, em studs
		MaxRotation = 0.25, -- giro máximo, em radianos
	},

	-- Item ao andar, pular e aterrissar
	Motion = {
		Spring = { Frequency = 4, DampingRatio = 0.6 }, -- como o item acompanha o movimento
		BobAmplitude = Vector2.new(0.06, 0.045), -- balanço da passada (lados, altura), em studs
		JumpImpulse = -2, -- empurrão ao pular (negativo = desce)
		LandImpulse = -4, -- empurrão ao aterrissar (negativo = desce)
		MaxOffset = 0.2, -- deslocamento máximo, em studs
	},

	-- Item atrasando quando a câmera vira
	Turn = {
		Spring = { Frequency = 3.5, DampingRatio = 0.7 }, -- como o item alcança a câmera
		AnglePerSpeed = 0.03, -- radianos de atraso para cada radiano por segundo de giro
		MaxAngle = 0.12, -- atraso máximo, em radianos
	},

	-- Balanço da câmera (Humanoid.CameraOffset)
	Camera = {
		Spring = { Frequency = 3.5, DampingRatio = 0.7 }, -- como a câmera acompanha o movimento
		BobAmplitude = Vector2.new(0.08, 0.06), -- balanço da passada (lados, altura), em studs
		JumpImpulse = -2, -- empurrão ao pular (negativo = desce)
		LandImpulse = -5, -- empurrão ao aterrissar (negativo = desce)
		MaxOffset = 0.25, -- deslocamento máximo, em studs
	},

	-- Ritmo da passada, usado pelos dois balanços
	Walk = {
		CyclesPerSecond = 1.4, -- ciclos (dois passos cada) por segundo na velocidade de referência
		ReferenceSpeed = 16, -- velocidade, em studs/s, em que o balanço é máximo
		MinSpeed = 0.5, -- abaixo dessa velocidade não há balanço
	},
}

return table.freeze(ViewModelConfig)
