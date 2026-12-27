--!strict
-- Itens em 1ª pessoa (braços, peças e animações), recuo e balanço. Tudo aqui é só visual.
-- Para um item novo, basta acrescentar uma entrada em Items. Nas armas, a chave é o Id do
-- catálogo, as peças também formam a Tool na mão e a peça "Grip" é a que a mão segura.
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

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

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
export type Aim = {
	FieldOfView: number, -- campo de visão mirando
	Spring: SpringSettings,
	EyeDistance: number,
	RecoilScale: number, -- de 0 (sem recuo) a 1 (recuo normal)
	SwayScale: number,
}
export type Item = {
	ToolName: string, -- Tool que põe o item na mão
	RestOffset: Vector3, -- onde o item fica parado na tela
	Parts: { PartSpec }, -- peças que desenham o item
	Arms: { ArmSpec }, -- braços que o seguram
	Animations: Animations,
	Sprint: Pose, -- pose abaixada mantida durante a corrida
	Aim: Aim?, -- só nas armas que miram; exige as peças de ViewModelConfig.Sight
	MuzzlePoint: Vector3?, -- só nas armas: ponta do cano, de onde saem o clarão e o rastro
	RecoilYawScale: number?, -- fração do desvio lateral de Recoil.YawImpulse; sem ela, 1
}

-- Animação de sacar, usada por todos os itens: sobe de baixo da tela
local EQUIP: Pose = {
	Spring = { Frequency = 4.5, DampingRatio = 1 }, -- rapidez do saque
	Offset = Vector3.new(0, -1, 0), -- de onde o item sai
	Rotation = Vector3.new(-0.8, 0, 0), -- giro com que o item sai
}

-- Item abaixado enquanto se corre: o deslocamento e o giro somam à pose parada
local SPRINT_SPRING: SpringSettings = { Frequency = 3, DampingRatio = 1 }
local WEAPON_SPRINT: Pose = {
	Spring = SPRINT_SPRING,
	Offset = Vector3.new(-0.15, -0.35, 0.1),
	Rotation = Vector3.new(math.rad(-35), math.rad(20), 0),
}
local SHOVEL_SPRINT: Pose = {
	Spring = SPRINT_SPRING,
	Offset = Vector3.new(0, -0.45, 0.1),
	Rotation = Vector3.new(math.rad(-20), 0, 0),
}
local BLOCK_SPRINT: Pose = {
	Spring = SPRINT_SPRING,
	Offset = Vector3.new(0, -0.5, 0),
	Rotation = Vector3.new(math.rad(-15), 0, 0),
}

local PISTOL: Item = {
	ToolName = WeaponConfig.Weapons.Pistol.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.7, -1.5),
	MuzzlePoint = Vector3.new(0, 0.15, -0.73),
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
			Name = "RearSightLeft",
			Size = Vector3.new(0.06, 0.08, 0.08),
			Offset = CFrame.new(-0.06, 0.33, 0.24),
			Color = Color3.fromRGB(20, 20, 22),
		},
		{
			Name = "RearSightRight",
			Size = Vector3.new(0.06, 0.08, 0.08),
			Offset = CFrame.new(0.06, 0.33, 0.24),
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
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 58,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 4.5, DampingRatio = 1 },
		EyeDistance = 1.2, -- do olho até a alça, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

-- Nos rifles o coice balança menos para os lados
local RIFLE_RECOIL_YAW_SCALE = 0.75

-- Visual de M4A1 (coronha retrátil e carregador curvo), só com os dois metais
-- Receita completa em docs/3d/models/m4a1/README.md
local RIFLE_METAL = Color3.fromRGB(55, 58, 60)
local RIFLE_DARK_METAL = Color3.fromRGB(32, 34, 36)

local RIFLE: Item = {
	ToolName = WeaponConfig.Weapons.Rifle.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.78, -1.5),
	MuzzlePoint = Vector3.new(0, 0.15, -1.87),
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = {
		{
			Name = "Receiver",
			Size = Vector3.new(0.24, 0.24, 0.74),
			Offset = CFrame.new(0, 0.14, -0.12),
			Color = RIFLE_METAL,
		},
		{
			Name = "MagWell",
			Size = Vector3.new(0.22, 0.2, 0.28),
			Offset = CFrame.new(0, -0.05, -0.33),
			Color = RIFLE_METAL,
		},
		{
			Name = "Grip",
			Size = Vector3.new(0.2, 0.38, 0.22),
			Offset = CFrame.new(0, -0.12, 0.14) * CFrame.Angles(math.rad(-20), 0, 0),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "TriggerGuard",
			Size = Vector3.new(0.08, 0.05, 0.26),
			Offset = CFrame.new(0, -0.14, -0.07),
			Color = RIFLE_METAL,
		},
		{
			Name = "MagazineTop",
			Size = Vector3.new(0.18, 0.3, 0.24),
			Offset = CFrame.new(0, -0.24, -0.35) * CFrame.Angles(math.rad(8), 0, 0),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "MagazineBottom",
			Size = Vector3.new(0.17, 0.26, 0.24),
			Offset = CFrame.new(0, -0.48, -0.415) * CFrame.Angles(math.rad(22), 0, 0),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "BufferTube",
			Size = Vector3.new(0.14, 0.14, 0.46),
			Offset = CFrame.new(0, 0.15, 0.45),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "Stock",
			Size = Vector3.new(0.2, 0.32, 0.38),
			Offset = CFrame.new(0, 0.08, 0.84),
			Color = RIFLE_METAL,
		},
		{
			Name = "StockBrace",
			Size = Vector3.new(0.12, 0.08, 0.36),
			Offset = CFrame.new(0, 0.03, 0.58) * CFrame.Angles(math.rad(28), 0, 0),
			Color = RIFLE_METAL,
		},
		{
			Name = "Handguard",
			Size = Vector3.new(0.26, 0.22, 0.6),
			Offset = CFrame.new(0, 0.135, -0.78),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "Barrel",
			Size = Vector3.new(0.1, 0.1, 0.66),
			Offset = CFrame.new(0, 0.15, -1.39),
			Color = RIFLE_METAL,
		},
		{
			Name = "Muzzle",
			Size = Vector3.new(0.14, 0.14, 0.18),
			Offset = CFrame.new(0, 0.15, -1.78),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "FrontSight",
			Size = Vector3.new(0.08, 0.3, 0.08),
			Offset = CFrame.new(0, 0.31, -1.3),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "FrontSightBrace",
			Size = Vector3.new(0.06, 0.07, 0.28),
			Offset = CFrame.new(0, 0.31, -1.215) * CFrame.Angles(math.rad(58), 0, 0),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "RearSight",
			Size = Vector3.new(0.14, 0.12, 0.24),
			Offset = CFrame.new(0, 0.31, 0.08),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "RearSightLeft",
			Size = Vector3.new(0.04, 0.09, 0.06),
			Offset = CFrame.new(-0.05, 0.415, 0.08),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "RearSightRight",
			Size = Vector3.new(0.04, 0.09, 0.06),
			Offset = CFrame.new(0.05, 0.415, 0.08),
			Color = RIFLE_DARK_METAL,
		},
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.08, -0.82),
			Elbow = Vector3.new(-1, -0.95, 0.4),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose do rifle durante a recarga
		Reload = {
			Spring = { Frequency = 2.5, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.2, 0.15),
			Rotation = Vector3.new(0.35, 0.4, 0.6),
			ReturnDuration = 0.3,
		},
	},
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 50,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 4, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a alça, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

-- Visual clássico (madeira e os dois metais), com coronha maciça e carregador bem curvo
local AK47_WOOD = Color3.fromRGB(86, 72, 63)
local AK47_METAL = Color3.fromRGB(55, 58, 60)
local AK47_DARK_METAL = Color3.fromRGB(32, 34, 36)

local AK47: Item = {
	ToolName = WeaponConfig.Weapons.AK47.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.78, -1.5),
	MuzzlePoint = Vector3.new(0, 0.13, -1.87),
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = {
		{
			Name = "Receiver",
			Size = Vector3.new(0.24, 0.24, 0.8),
			Offset = CFrame.new(0, 0.12, -0.13),
			Color = AK47_METAL,
		},
		{
			Name = "Grip",
			Size = Vector3.new(0.2, 0.42, 0.22),
			Offset = CFrame.new(0, -0.13, 0.14) * CFrame.Angles(math.rad(-20), 0, 0),
			Color = AK47_WOOD,
		},
		{
			Name = "TriggerGuard",
			Size = Vector3.new(0.08, 0.05, 0.28),
			Offset = CFrame.new(0, -0.14, -0.07),
			Color = AK47_METAL,
		},
		{
			Name = "MagazineTop",
			Size = Vector3.new(0.18, 0.28, 0.26),
			Offset = CFrame.new(0, -0.12, -0.35) * CFrame.Angles(math.rad(10), 0, 0),
			Color = AK47_DARK_METAL,
		},
		{
			Name = "MagazineMiddle",
			Size = Vector3.new(0.18, 0.26, 0.26),
			Offset = CFrame.new(0, -0.37, -0.425) * CFrame.Angles(math.rad(24), 0, 0),
			Color = AK47_DARK_METAL,
		},
		{
			Name = "MagazineBottom",
			Size = Vector3.new(0.17, 0.24, 0.25),
			Offset = CFrame.new(0, -0.57, -0.55) * CFrame.Angles(math.rad(40), 0, 0),
			Color = AK47_DARK_METAL,
		},
		{
			Name = "StockNeck",
			Size = Vector3.new(0.18, 0.2, 0.42),
			Offset = CFrame.new(0, 0.07, 0.46) * CFrame.Angles(math.rad(8), 0, 0),
			Color = AK47_WOOD,
		},
		{
			Name = "Stock",
			Size = Vector3.new(0.2, 0.32, 0.4),
			Offset = CFrame.new(0, 0.01, 0.84),
			Color = AK47_WOOD,
		},
		{
			Name = "Handguard",
			Size = Vector3.new(0.26, 0.2, 0.56),
			Offset = CFrame.new(0, 0.09, -0.81),
			Color = AK47_WOOD,
		},
		{
			Name = "GasTube",
			Size = Vector3.new(0.14, 0.12, 0.7),
			Offset = CFrame.new(0, 0.25, -0.88),
			Color = AK47_DARK_METAL,
		},
		{
			Name = "Barrel",
			Size = Vector3.new(0.1, 0.1, 0.66),
			Offset = CFrame.new(0, 0.13, -1.39),
			Color = AK47_METAL,
		},
		{
			Name = "Muzzle",
			Size = Vector3.new(0.14, 0.14, 0.18),
			Offset = CFrame.new(0, 0.13, -1.78),
			Color = AK47_DARK_METAL,
		},
		{
			Name = "FrontSight",
			Size = Vector3.new(0.08, 0.22, 0.1),
			Offset = CFrame.new(0, 0.29, -1.55),
			Color = AK47_DARK_METAL,
		},
		{
			Name = "RearSight",
			Size = Vector3.new(0.14, 0.08, 0.2),
			Offset = CFrame.new(0, 0.27, -0.42),
			Color = AK47_DARK_METAL,
		},
		{
			Name = "RearSightLeft",
			Size = Vector3.new(0.04, 0.09, 0.06),
			Offset = CFrame.new(-0.05, 0.355, -0.42),
			Color = AK47_DARK_METAL,
		},
		{
			Name = "RearSightRight",
			Size = Vector3.new(0.04, 0.09, 0.06),
			Offset = CFrame.new(0.05, 0.355, -0.42),
			Color = AK47_DARK_METAL,
		},
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.08, -0.82),
			Elbow = Vector3.new(-1, -0.95, 0.4),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da AK47 durante a recarga
		Reload = {
			Spring = { Frequency = 2.2, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.2, 0.15),
			Rotation = Vector3.new(0.35, 0.4, 0.6),
			ReturnDuration = 0.35,
		},
	},
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 50,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 3.8, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a alça, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

-- Inclinação da pá parada: o primeiro ângulo é o do cabo (0 = em pé, -90 = deitado
-- para a frente, abaixo de -90 = lâmina para baixo); o segundo aponta a lâmina para o centro
local SHOVEL_TILT = CFrame.Angles(0, 0, math.rad(12))
	* CFrame.Angles(math.rad(-80), math.rad(0), math.rad(5))

local SHOVEL: Item = {
	ToolName = ShovelConfig.ToolName,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.9, -1.22, -2),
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
			PeakOffset = Vector3.new(-0.1, 0.15, -0.22),
			PeakRotation = Vector3.new(math.rad(45), math.rad(9), 0),
			-- Quanto tempo sobe antes de voltar
			RiseDuration = 0.1,
		},
	},
	Sprint = SHOVEL_SPRINT,
}

-- Inclinação do bloco parado, para mostrar três faces
local BLOCK_TILT = CFrame.Angles(math.rad(10), math.rad(30), 0)

local BLOCK: Item = {
	ToolName = BlockPlacementConfig.ToolName,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(1.2, -1.35, -3),
	Parts = {
		{
			Name = "Block",
			Size = BlockPlacementConfig.Held.Size,
			Offset = BLOCK_TILT,
			Color = BlockPlacementConfig.Held.Color,
		},
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.1, -0.55, 0.15),
			Elbow = Vector3.new(0.35, -1.1, 1.4),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Batida leve ao colocar um bloco. A volta começa em RiseDuration e precisa terminar
		-- dentro de BlockPlacementConfig.PlaceInterval
		Swing = {
			Spring = { Frequency = 6, DampingRatio = 0.8 },
			StartOffset = Vector3.new(0, -0.05, 0.05),
			StartRotation = Vector3.new(math.rad(5), 0, 0),
			PeakOffset = Vector3.new(-0.12, 0.05, -0.3),
			PeakRotation = Vector3.new(math.rad(-15), 0, 0),
			RiseDuration = 0.08,
		},
	},
	Sprint = BLOCK_SPRINT,
}

-- Caixa médica provisória: caixinha verde com um "+" branco (nunca uma cruz vermelha). As
-- barras atravessam a caixa, para o "+" aparecer na frente, atrás, em cima e embaixo
local MED_KIT_SIZE = Vector3.new(0.9, 0.65, 0.6)
local MED_KIT_GREEN = Color3.fromRGB(58, 145, 74)
local MED_KIT_WHITE = Color3.fromRGB(240, 240, 240)
local PLUS_LENGTH = 0.42
local PLUS_WIDTH = 0.14
local PLUS_RELIEF = 0.03 -- quanto as barras saem da caixa

local MED_KIT: Item = {
	ToolName = GadgetConfig.Gadgets.MedKit.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.95, -1.05, -2.4),
	Parts = {
		{
			Name = "Grip",
			Size = MED_KIT_SIZE,
			Offset = CFrame.identity,
			Color = MED_KIT_GREEN,
		},
		{
			Name = "FacePlusHorizontal",
			Size = Vector3.new(PLUS_LENGTH, PLUS_WIDTH, MED_KIT_SIZE.Z + PLUS_RELIEF),
			Offset = CFrame.identity,
			Color = MED_KIT_WHITE,
		},
		{
			Name = "FacePlusVertical",
			Size = Vector3.new(PLUS_WIDTH, PLUS_LENGTH, MED_KIT_SIZE.Z + PLUS_RELIEF),
			Offset = CFrame.identity,
			Color = MED_KIT_WHITE,
		},
		{
			Name = "TopPlusHorizontal",
			Size = Vector3.new(PLUS_LENGTH, MED_KIT_SIZE.Y + PLUS_RELIEF, PLUS_WIDTH),
			Offset = CFrame.identity,
			Color = MED_KIT_WHITE,
		},
		{
			Name = "TopPlusVertical",
			Size = Vector3.new(PLUS_WIDTH, MED_KIT_SIZE.Y + PLUS_RELIEF, PLUS_LENGTH),
			Offset = CFrame.identity,
			Color = MED_KIT_WHITE,
		},
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.45, 0.1),
			Elbow = Vector3.new(0.3, -1, 1.4),
		},
	},
	Animations = {
		Equip = EQUIP,
	},
	Sprint = BLOCK_SPRINT,
}

-- Com indexador, para o controlador poder percorrer os itens
local ITEMS: { [string]: Item } = {
	[RIFLE.ToolName] = RIFLE,
	[AK47.ToolName] = AK47,
	[PISTOL.ToolName] = PISTOL,
	Shovel = SHOVEL,
	Block = BLOCK,
	[MED_KIT.ToolName] = MED_KIT,
}

local ViewModelConfig = {
	Items = table.freeze(ITEMS),

	-- Campo de visão fora da mira
	NormalFieldOfView = 70,

	-- Nas armas, a peça que a mão segura
	GripPartName = "Grip",

	-- Peças que alinham a mira: o topo da massa fica no centro da tela, visto entre os
	-- postes da alça
	Sight = table.freeze({
		FrontPart = "FrontSight",
		RearParts = table.freeze({ "RearSightLeft", "RearSightRight" }),
	}),

	-- Arma inclinando para o lado em que se anda, só mirando. Gira em volta da linha de mira,
	-- então a alça e a massa continuam no centro da tela
	AimTilt = {
		Spring = { Frequency = 3, DampingRatio = 1 }, -- rapidez com que inclina e volta
		MaxAngle = math.rad(8), -- inclinação andando totalmente de lado
	},

	-- Formato dos braços
	Arm = table.freeze({
		Thickness = 0.4, -- grossura, em studs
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
