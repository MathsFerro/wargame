--!strict
-- Itens em 1ª pessoa (braços, peças e animações), recuo e balanço. Tudo aqui é só visual.
-- Posições em studs e ângulos em radianos, relativos à câmera.
-- Para um item novo, basta acrescentar uma entrada em Items.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

export type PartSpec = { Name: string, Size: Vector3, Offset: CFrame, Color: Color3 }
-- Limb é o braço do personagem que dá a cor. Hand e Elbow são relativos à posição de repouso
export type ArmSpec = { Limb: string, Hand: Vector3, Elbow: Vector3 }
export type SpringSettings = { Frequency: number, DampingRatio: number }
export type Pose = { Spring: SpringSettings, Offset: Vector3, Rotation: Vector3 }
export type Impulse = { Spring: SpringSettings, Offset: Vector3, Rotation: Vector3 }
export type Reload = {
	Spring: SpringSettings,
	Offset: Vector3,
	Rotation: Vector3,
	ReturnDuration: number, -- quanto antes do fim da recarga o item começa a voltar
}
export type Animations = {
	Equip: Pose, -- pose de onde o item sai ao aparecer
	Swing: Impulse?, -- velocidade somada a cada golpe
	Reload: Reload?, -- pose mantida durante a recarga
}
export type Item = {
	ToolName: string?, -- Tool que põe o item na mão; o item padrão não tem
	RestOffset: Vector3,
	Parts: { PartSpec },
	Arms: { ArmSpec },
	Animations: Animations,
}

local EQUIP: Pose = {
	Spring = { Frequency = 4.5, DampingRatio = 1 },
	Offset = Vector3.new(0, -1, 0),
	Rotation = Vector3.new(-0.8, 0, 0),
}

local PISTOL: Item = {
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
		Reload = {
			Spring = { Frequency = 3, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.15, 0.1),
			Rotation = Vector3.new(0.5, 0.35, 0.7),
			ReturnDuration = 0.25,
		},
	},
}

-- Inclinação da pá na mão: lâmina para a frente e um pouco para o centro
local SHOVEL_TILT = CFrame.Angles(0, 0, math.rad(12)) * CFrame.Angles(math.rad(-58), 0, 0)

local SHOVEL: Item = {
	ToolName = ShovelConfig.ToolName,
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
			Elbow = Vector3.new(0.3, -0.8, 1.3),
		},
		{
			Limb = "Left Arm",
			Hand = SHOVEL_TILT:PointToWorldSpace(Vector3.new(0, 0.6, 0)),
			Elbow = Vector3.new(-1.1, -0.8, 0.6),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Precisa terminar dentro de ShovelConfig.SwingInterval
		Swing = {
			Spring = { Frequency = 4.5, DampingRatio = 1 },
			Offset = Vector3.new(-12, 10, -30),
			Rotation = Vector3.new(60, 12, 0),
		},
	},
}

-- Com indexador, para o controlador poder percorrer os itens
local ITEMS: { [string]: Item } = { Pistol = PISTOL, Shovel = SHOVEL }

local ViewModelConfig = {
	Items = table.freeze(ITEMS),
	-- Na mão quando nenhuma Tool de outro item está no personagem
	DefaultItem = PISTOL,

	Arm = table.freeze({
		Thickness = 0.32,
		Length = 1.7, -- além do cotovelo, para a ponta ficar fora da tela
	}),

	Recoil = {
		Spring = { Frequency = 5, DampingRatio = 0.6 },
		KickImpulse = Vector3.new(0, 1.5, 12), -- velocidade somada a cada tiro
		PitchImpulse = 9,
		YawImpulse = 2, -- sorteado para os dois lados
		RollImpulse = 3, -- sorteado para os dois lados
		MaxKick = 0.35,
		MaxRotation = 0.25,
	},

	-- Item ao andar, pular e aterrissar
	Motion = {
		Spring = { Frequency = 4, DampingRatio = 0.6 },
		BobAmplitude = Vector2.new(0.06, 0.045),
		JumpImpulse = -2,
		LandImpulse = -4,
		MaxOffset = 0.2,
	},

	-- Item atrasando quando a câmera vira
	Turn = {
		Spring = { Frequency = 3.5, DampingRatio = 0.7 },
		AnglePerSpeed = 0.03, -- radianos de atraso para cada radiano por segundo de giro
		MaxAngle = 0.12,
	},

	-- Câmera (Humanoid.CameraOffset)
	Camera = {
		Spring = { Frequency = 3.5, DampingRatio = 0.7 },
		BobAmplitude = Vector2.new(0.08, 0.06),
		JumpImpulse = -2,
		LandImpulse = -5,
		MaxOffset = 0.25,
	},

	Walk = {
		CyclesPerSecond = 1.4, -- ciclos de passada (dois passos cada) na velocidade de referência
		ReferenceSpeed = 16,
		MinSpeed = 0.5,
	},
}

return table.freeze(ViewModelConfig)
