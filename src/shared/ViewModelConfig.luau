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

local Aa12ModelModule = require(ReplicatedStorage.Shared.Modules.Aa12ModelModule)
local AwmModelModule = require(ReplicatedStorage.Shared.Modules.AwmModelModule)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local DesertEagleModelModule = require(ReplicatedStorage.Shared.Modules.DesertEagleModelModule)
local FamasModelModule = require(ReplicatedStorage.Shared.Modules.FamasModelModule)
local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local Glock18ModelModule = require(ReplicatedStorage.Shared.Modules.Glock18ModelModule)
local HolographicSightModule = require(ReplicatedStorage.Shared.Modules.HolographicSightModule)
local ItemMeshModule = require(ReplicatedStorage.Shared.Modules.ItemMeshModule)
local Kar98kModelModule = require(ReplicatedStorage.Shared.Modules.Kar98kModelModule)
local M14ModelModule = require(ReplicatedStorage.Shared.Modules.M14ModelModule)
local M1911ModelModule = require(ReplicatedStorage.Shared.Modules.M1911ModelModule)
local M249ModelModule = require(ReplicatedStorage.Shared.Modules.M249ModelModule)
local M870ModelModule = require(ReplicatedStorage.Shared.Modules.M870ModelModule)
local MauserC96ModelModule = require(ReplicatedStorage.Shared.Modules.MauserC96ModelModule)
local MinigunModelModule = require(ReplicatedStorage.Shared.Modules.MinigunModelModule)
local Mk23ModelModule = require(ReplicatedStorage.Shared.Modules.Mk23ModelModule)
local Mp5ModelModule = require(ReplicatedStorage.Shared.Modules.Mp5ModelModule)
local P90ModelModule = require(ReplicatedStorage.Shared.Modules.P90ModelModule)
local RevolverModelModule = require(ReplicatedStorage.Shared.Modules.RevolverModelModule)
local SawedOffModelModule = require(ReplicatedStorage.Shared.Modules.SawedOffModelModule)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local VectorModelModule = require(ReplicatedStorage.Shared.Modules.VectorModelModule)
local VssModelModule = require(ReplicatedStorage.Shared.Modules.VssModelModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponPartModule = require(ReplicatedStorage.Shared.Modules.WeaponPartModule)

export type PartSpec = HolographicSightModule.PartSpec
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
-- Desenho dentro da luneta (ver ScopeOverlay)
export type ScopeReticle = "Crosshair" | "PSO1"
export type Aim = {
	FieldOfView: number, -- campo de visão mirando
	Spring: SpringSettings,
	EyeDistance: number,
	-- Peça cujo centro vai para o centro da tela (mira red dot); sem ela, alinha alça e massa
	ReticlePart: string?,
	RecoilScale: number, -- de 0 (sem recuo) a 1 (recuo normal)
	SwayScale: number,
	-- Zoom leve: muda só o campo de visão, a sensibilidade e o balanço. A arma fica onde está, sem
	-- alça nem massa, e os tracinhos continuam na tela
	IsHipAim: boolean?,
	-- Completada a mira, arma e braços saem da tela e entra a luneta (ver ScopeThreshold)
	HasScope: boolean?,
	ScopeReticle: ScopeReticle?, -- só com HasScope; sem ele, a cruz fina
	-- Sem mirar, não há tracinhos na tela: para ter mira, só pela arma
	HidesHipCrosshair: boolean?,
	-- Multiplica o Aim Speed enquanto se mira com este item, para o zoom forte não ficar arisco
	SensitivityScale: number?,
	-- Limites do zoom ajustável pelo jogador; FieldOfView é o ponto de partida. Quanto mais zoom,
	-- mais pesada a mira, na proporção do campo de visão
	Zoom: { MinFieldOfView: number, MaxFieldOfView: number }?,
}
-- Peças que recuam e voltam depois de cada tiro, junto com os braços da lista: a bomba da escopeta e
-- o ferrolho das pistolas
export type Pump = {
	PartNames: { string }, -- peças do item e braços (pelo Limb)
	Travel: number, -- quanto recua, em studs
	Delay: number, -- segundos entre o tiro e o começo do movimento
	Duration: number, -- ida e volta, em segundos
}
-- Ferrolho puxado à mão depois de cada tiro
export type Bolt = {
	PartNames: { string }, -- peças do item que giram e recuam
	KnobPartName: string, -- onde a mão pega
	ArmLimb: string, -- braço que vai até o ferrolho
	HandOffset: Vector3, -- da bola da alavanca até a mão
	Axis: Vector3, -- ponto do eixo (paralelo ao Z) em volta do qual o ferrolho gira
	LiftAngle: number, -- quanto a alavanca sobe, em radianos
	Travel: number, -- quanto recua, em studs
	Delay: number, -- segundos entre o tiro e o começo do movimento
	Duration: number, -- ciclo completo, em segundos
}
-- Giro das peças da dobradiça a cada tiro. O ângulo precisa levar o desenho a uma posição igual à
-- de repouso, porque depois dele o giro volta a zero
export type Spin = {
	Center: Vector3, -- ponto do eixo (paralelo ao Z)
	Angle: number, -- em radianos
	Duration: number, -- em segundos; precisa terminar antes do tiro seguinte
}
-- Peças que abrem em volta de um eixo no começo da recarga. Não podem estar também no Pump
export type Hinge = {
	PartNames: { string },
	Pivot: Vector3, -- ponto do eixo da dobradiça
	Rotation: Vector3, -- giro com tudo aberto, em radianos
	Spring: SpringSettings, -- rapidez com que abre e fecha
	Spin: Spin?,
	ArmLimb: string?, -- braço que acompanha as peças, com o cotovelo parado
	-- Quantos segundos antes do fim da recarga começa a fechar. Sem ele, fica aberto até ela
	-- terminar ou ser interrompida, como a recarga por bala precisa
	CloseBefore: number?,
}
-- Clipe de balas que a mão leva até a arma na recarga. Em repouso, a peça fica escondida dentro
-- da arma
export type Clip = {
	PartName: string, -- peça IsViewModelOnly
	ArmLimb: string, -- braço que o leva
	HandOffset: Vector3, -- do clipe até a mão
	PickupHand: Vector3, -- onde a mão pega o clipe, fora da tela
	RaisedOffset: Vector3, -- da posição dentro da arma até a de cima, de onde ele desce
	Spring: SpringSettings, -- rapidez com que a mão vai de um ponto ao outro
}
-- Canos que giram sem parar enquanto a arma está em giro (ver Spin do WeaponConfig)
export type BarrelSpin = {
	PartNames: { string },
	RootPartName: string, -- na Tool, a peça que leva as outras (ver AttachedTo do PartSpec)
	Center: Vector3, -- ponto do eixo (paralelo ao Z)
	Speed: number, -- com o giro completo, em radianos por segundo
}
export type Item = {
	ToolName: string, -- Tool que põe o item na mão
	RestOffset: Vector3, -- onde o item fica parado na tela
	Parts: { PartSpec }, -- peças que desenham o item
	Arms: { ArmSpec }, -- braços que o seguram
	Animations: Animations,
	Sprint: Pose, -- pose abaixada mantida durante a corrida
	Pump: Pump?, -- só nas armas de bomba e nas pistolas com ferrolho
	Bolt: Bolt?, -- só nas armas de ferrolho puxado à mão
	Hinge: Hinge?, -- só no revólver e no cano serrado
	Clip: Clip?, -- só na Mauser C96
	BarrelSpin: BarrelSpin?, -- só na Minigun
	Aim: Aim?, -- só nas armas que miram; exige o ReticlePart ou as peças de ViewModelConfig.Sight
	MuzzlePoint: Vector3?, -- só nas armas: ponta do cano, de onde saem o clarão e o rastro
	RecoilYawScale: number?, -- fração do desvio lateral de Recoil.YawImpulse; sem ela, 1
	RecoilImpulseScale: number?, -- multiplica todos os impulsos do recuo; sem ela, 1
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
local HAMMER_SPRINT: Pose = {
	Spring = SPRINT_SPRING,
	Offset = Vector3.new(0, -0.5, 0),
	Rotation = Vector3.new(math.rad(-15), 0, 0),
}

-- A alça e a massa ficam em Parts, para a mira alinhar com o centro da tela
local PISTOL_SIGHT_BLACK = Color3.fromRGB(20, 20, 22)

local PISTOL: Item = {
	ToolName = WeaponConfig.Weapons.Pistol.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.7, -1.5),
	MuzzlePoint = Vector3.new(0, 0.15, -0.73),
	Parts = {
		ItemMeshModule.grip(
			"Grip",
			CFrame.new(0, -0.22, 0.16) * CFrame.Angles(math.rad(-12), 0, 0)
		),
		ItemMeshModule.spec("Pistol/Body"),
		{
			Name = "FrontSight",
			Size = Vector3.new(0.06, 0.08, 0.08),
			Offset = CFrame.new(0, 0.33, -0.65),
			Color = PISTOL_SIGHT_BLACK,
		},
		{
			Name = "RearSightLeft",
			Size = Vector3.new(0.06, 0.08, 0.08),
			Offset = CFrame.new(-0.06, 0.33, 0.24),
			Color = PISTOL_SIGHT_BLACK,
		},
		{
			Name = "RearSightRight",
			Size = Vector3.new(0.06, 0.08, 0.08),
			Offset = CFrame.new(0.06, 0.33, 0.24),
			Color = PISTOL_SIGHT_BLACK,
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

-- Mira das armas secundárias, igual à da pistola menos no campo de visão
local function createSecondaryAim(fieldOfView: number): Aim
	local aim = table.clone(PISTOL.Aim :: Aim)
	aim.FieldOfView = fieldOfView

	return aim
end

local GLOCK18: Item = {
	ToolName = WeaponConfig.Weapons.Glock18.Id,
	RestOffset = PISTOL.RestOffset,
	MuzzlePoint = Glock18ModelModule.MuzzlePoint,
	Parts = Glock18ModelModule.Parts,
	Arms = PISTOL.Arms,
	Animations = PISTOL.Animations,
	Sprint = WEAPON_SPRINT,
	-- Ferrolho. O intervalo entre tiros é de 0,1 s: precisa terminar antes do seguinte
	Pump = {
		PartNames = Glock18ModelModule.SlidePartNames,
		Travel = 0.14,
		Delay = 0,
		Duration = 0.08,
	},
	Aim = createSecondaryAim(58),
}

local M1911: Item = {
	ToolName = WeaponConfig.Weapons.M1911.Id,
	RestOffset = PISTOL.RestOffset,
	MuzzlePoint = M1911ModelModule.MuzzlePoint,
	Parts = M1911ModelModule.Parts,
	Arms = PISTOL.Arms,
	Animations = PISTOL.Animations,
	Sprint = WEAPON_SPRINT,
	-- Ferrolho
	Pump = {
		PartNames = M1911ModelModule.SlidePartNames,
		Travel = 0.16,
		Delay = 0,
		Duration = 0.12,
	},
	Aim = createSecondaryAim(58),
}

local DESERT_EAGLE: Item = {
	ToolName = WeaponConfig.Weapons.DesertEagle.Id,
	RestOffset = PISTOL.RestOffset,
	MuzzlePoint = DesertEagleModelModule.MuzzlePoint,
	Parts = DesertEagleModelModule.Parts,
	Arms = PISTOL.Arms,
	Animations = PISTOL.Animations,
	Sprint = WEAPON_SPRINT,
	RecoilImpulseScale = 1.5,
	-- Ferrolho, mais lento que o das outras pelo peso
	Pump = {
		PartNames = DesertEagleModelModule.SlidePartNames,
		Travel = 0.18,
		Delay = 0,
		Duration = 0.16,
	},
	Aim = createSecondaryAim(55),
}

local MK23: Item = {
	ToolName = WeaponConfig.Weapons.MK23.Id,
	RestOffset = PISTOL.RestOffset,
	MuzzlePoint = Mk23ModelModule.MuzzlePoint,
	Parts = Mk23ModelModule.Parts,
	Arms = PISTOL.Arms,
	Animations = PISTOL.Animations,
	Sprint = WEAPON_SPRINT,
	-- Ferrolho
	Pump = {
		PartNames = Mk23ModelModule.SlidePartNames,
		Travel = 0.15,
		Delay = 0,
		Duration = 0.12,
	},
	Aim = createSecondaryAim(58),
}

local REVOLVER: Item = {
	ToolName = WeaponConfig.Weapons.Revolver.Id,
	RestOffset = PISTOL.RestOffset,
	MuzzlePoint = RevolverModelModule.MuzzlePoint,
	Parts = RevolverModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.25, 0.24),
			Elbow = Vector3.new(0.1, -0.85, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.15, -0.34, 0.24),
			Elbow = Vector3.new(-0.9, -0.85, 1.2),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Um solavanco por bala: precisa caber no ReloadDuration do revólver
		Reload = {
			Spring = { Frequency = 3.8, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.15, -0.1, 0.1),
			Rotation = Vector3.new(0.3, 0.25, 0.35),
			ReturnDuration = 0.12,
		},
	},
	Sprint = WEAPON_SPRINT,
	-- O tambor: gira a cada tiro e fica aberto para a esquerda durante a recarga inteira
	Hinge = {
		PartNames = RevolverModelModule.CylinderPartNames,
		Pivot = RevolverModelModule.CylinderHinge,
		Rotation = Vector3.new(0, 0, math.rad(105)),
		Spring = { Frequency = 5, DampingRatio = 1 },
		Spin = {
			Center = RevolverModelModule.CylinderCenter,
			Angle = RevolverModelModule.CylinderStep,
			Duration = 0.15,
		},
	},
	Aim = createSecondaryAim(55),
}

local SAWED_OFF: Item = {
	ToolName = WeaponConfig.Weapons.SawedOff.Id,
	RestOffset = PISTOL.RestOffset,
	MuzzlePoint = SawedOffModelModule.MuzzlePoint,
	Parts = SawedOffModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.25, 0.24),
			Elbow = Vector3.new(0.1, -0.85, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.1, -0.45),
			Elbow = Vector3.new(-1, -0.95, 0.75),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Só abaixa e vira um pouco, para os canos abertos aparecerem
		Reload = {
			Spring = { Frequency = 3, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.05, 0.1),
			Rotation = Vector3.new(0.25, 0.3, 0.3),
			ReturnDuration = 0.25,
		},
	},
	Sprint = WEAPON_SPRINT,
	-- Os canos, com a mão esquerda no guarda-mão
	Hinge = {
		PartNames = SawedOffModelModule.HingedPartNames,
		Pivot = SawedOffModelModule.Hinge,
		Rotation = Vector3.new(math.rad(-35), 0, 0),
		Spring = { Frequency = 4, DampingRatio = 1 },
		ArmLimb = "Left Arm",
		CloseBefore = 0.4,
	},
	Aim = createSecondaryAim(60),
}

local MAUSER_C96: Item = {
	ToolName = WeaponConfig.Weapons.MauserC96.Id,
	RestOffset = PISTOL.RestOffset,
	MuzzlePoint = MauserC96ModelModule.MuzzlePoint,
	Parts = MauserC96ModelModule.Parts,
	Arms = REVOLVER.Arms,
	Animations = {
		Equip = EQUIP,
		-- Quase sem tombar, para o clipe entrar por cima à vista
		Reload = {
			Spring = { Frequency = 3, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.25, -0.1, 0),
			Rotation = Vector3.new(0.15, 0.3, 0.2),
			ReturnDuration = 0.3,
		},
	},
	Sprint = WEAPON_SPRINT,
	-- Ferrolho
	Pump = {
		PartNames = MauserC96ModelModule.BoltPartNames,
		Travel = 0.16,
		Delay = 0,
		Duration = 0.12,
	},
	Clip = {
		PartName = MauserC96ModelModule.ClipPartName,
		ArmLimb = "Left Arm",
		HandOffset = Vector3.new(-0.26, 0.12, 0.08),
		PickupHand = Vector3.new(-0.9, -1.3, 0.1),
		RaisedOffset = Vector3.new(0, 0.55, 0),
		Spring = { Frequency = 3.5, DampingRatio = 1 },
	},
	Aim = createSecondaryAim(50),
}

-- Nos rifles o coice balança menos para os lados
local RIFLE_RECOIL_YAW_SCALE = 0.75

-- M4A1: a malha vem de tools/models/models/Rifle.js; a red dot continua em Parts
local RIFLE_SIGHT_BLACK = Color3.fromRGB(18, 19, 22)

local RETICLE_PART_NAME = "RedDot"

-- Anel da red dot, em studs. O centro é a altura da linha de mira: a massa (topo em 0,4) tem de
-- ficar abaixo da janela
local RED_DOT = table.freeze({
	Center = Vector3.new(0, 0.555, 0),
	Sides = 20,
	InnerRadius = 0.061,
	OuterRadius = 0.0765,
	Depth = 0.077,
	-- A borda de fora tem o centro abaixo do da janela, para o anel ser fino no alto e não
	-- tampar o número de dano sobre o inimigo
	OuterDrop = 0.0085,
	TopDepth = 0.026,
	DotSize = 0.007,
	DotColor = Color3.fromRGB(255, 30, 30),
})

local function sightPart(name: string, size: Vector3, offset: CFrame): PartSpec
	return { Name = name, Size = size, Offset = offset, Color = RIFLE_SIGHT_BLACK }
end

-- Anel vazado em segmentos retos, com os dois botões, o pé e o ponto vermelho
local function buildRedDotParts(): { PartSpec }
	local center = CFrame.new(RED_DOT.Center)
	local step = math.pi * 2 / RED_DOT.Sides

	local parts: { PartSpec } = {
		sightPart("SightRail", Vector3.new(0.085, 0.11, 0.29), CFrame.new(0, 0.31, 0)),
		sightPart("SightClamp", Vector3.new(0.109, 0.034, 0.128), CFrame.new(0, 0.377, 0)),
		sightPart("SightNeck", Vector3.new(0.051, 0.09, 0.064), CFrame.new(0, 0.43, 0)),
		sightPart(
			"SightTopKnob",
			Vector3.new(0.026, 0.01, 0.017),
			center * CFrame.new(0, RED_DOT.OuterRadius - RED_DOT.OuterDrop + 0.0026, 0)
		),
		sightPart(
			"SightSideKnob",
			Vector3.new(0.029, 0.037, 0.038),
			center * CFrame.new(RED_DOT.OuterRadius + 0.0017, 0, 0)
		),
		{
			Name = RETICLE_PART_NAME,
			Size = Vector3.one * RED_DOT.DotSize,
			Offset = center,
			Color = RED_DOT.DotColor,
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Ball,
		},
	}

	local drop = RED_DOT.OuterDrop
	local outerCenter = center * CFrame.new(0, -drop, 0)
	-- Medido na borda de fora, para os segmentos se encostarem sem fresta
	local width = 2 * RED_DOT.OuterRadius * math.tan(step / 2)
	for index = 1, RED_DOT.Sides do
		local angle = step * (index - 1)
		-- Do centro de fora até a borda da janela, nessa direção
		local windowEdge = drop * math.cos(angle)
			+ math.sqrt(RED_DOT.InnerRadius ^ 2 - (drop * math.sin(angle)) ^ 2)
		local thickness = RED_DOT.OuterRadius - windowEdge
		-- 1 no topo e 0 dos lados para baixo
		local topness = math.max(math.cos(angle), 0)
		local depth = RED_DOT.Depth + (RED_DOT.TopDepth - RED_DOT.Depth) * topness
		local offset = outerCenter
			* CFrame.Angles(0, 0, angle)
			* CFrame.new(0, windowEdge + thickness / 2, 0)
		table.insert(
			parts,
			sightPart(`SightRing{index}`, Vector3.new(width, thickness, depth), offset)
		)
	end

	return parts
end

local function joinParts(first: { PartSpec }, second: { PartSpec }): { PartSpec }
	return table.move(second, 1, #second, #first + 1, table.clone(first))
end

local RIFLE: Item = {
	ToolName = WeaponConfig.Weapons.Rifle.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.78, -1.5),
	MuzzlePoint = Vector3.new(0, 0.15, -1.87),
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = joinParts({
		ItemMeshModule.grip(
			"Grip",
			CFrame.new(0, -0.12, 0.14) * CFrame.Angles(math.rad(-20), 0, 0)
		),
		ItemMeshModule.spec("Rifle/Body"),
	}, buildRedDotParts()),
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
		EyeDistance = 1, -- do olho até o anel da red dot, em studs
		ReticlePart = RETICLE_PART_NAME,
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

-- AK47: a malha vem de tools/models/models/AK47.js; a mira holográfica continua em Parts

-- Sobre o topo da caixa, no lugar da alça de ferro
local AK47_SIGHT_POSITION = Vector3.new(0, 0.24, -0.2)

local AK47: Item = {
	ToolName = WeaponConfig.Weapons.AK47.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.78, -1.5),
	MuzzlePoint = Vector3.new(0, 0.13, -1.87),
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = {
		ItemMeshModule.grip(
			"Grip",
			CFrame.new(0, -0.13, 0.14) * CFrame.Angles(math.rad(-20), 0, 0)
		),
		ItemMeshModule.spec("AK47/Body"),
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
		EyeDistance = 1, -- do olho até o retículo, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
		ReticlePart = HolographicSightModule.ReticlePartName,
	},
}

HolographicSightModule.addParts(AK47.Parts, {
	Position = AK47_SIGHT_POSITION,
	BodyColor = WeaponPartModule.Metal,
	FrameColor = WeaponPartModule.DarkMetal,
})

local MP5: Item = {
	ToolName = WeaponConfig.Weapons.MP5.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.75, -1.5),
	MuzzlePoint = Mp5ModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = Mp5ModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.05, -0.72),
			Elbow = Vector3.new(-1, -0.92, 0.45),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da MP5 durante a recarga
		Reload = {
			Spring = { Frequency = 2.8, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.2, 0.15),
			Rotation = Vector3.new(0.35, 0.4, 0.6),
			ReturnDuration = 0.3,
		},
	},
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 55,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 4.5, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a alça, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

local M870: Item = {
	ToolName = WeaponConfig.Weapons.M870.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.76, -1.5),
	MuzzlePoint = M870ModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = M870ModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.1, -0.98),
			Elbow = Vector3.new(-1, -0.95, 0.3),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Um solavanco por cartucho: precisa caber no ReloadDuration da M870
		Reload = {
			Spring = { Frequency = 3.5, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.15, -0.15, 0.1),
			Rotation = Vector3.new(0.25, 0.3, 0.5),
			ReturnDuration = 0.12,
		},
	},
	Sprint = WEAPON_SPRINT,
	-- Termina antes do tiro seguinte
	Pump = {
		PartNames = { "Pump", "Left Arm" },
		Travel = 0.26,
		Delay = 0.18,
		Duration = 0.4,
	},
	Aim = {
		FieldOfView = 60,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 4, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a alça, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

local M249: Item = {
	ToolName = WeaponConfig.Weapons.M249.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.8, -1.5),
	MuzzlePoint = M249ModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = M249ModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.1, -0.88),
			Elbow = Vector3.new(-1, -0.95, 0.35),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da M249 durante a recarga, mais lenta que a das outras armas
		Reload = {
			Spring = { Frequency = 1.8, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.25, 0.15),
			Rotation = Vector3.new(0.3, 0.4, 0.65),
			ReturnDuration = 0.5,
		},
	},
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 50,
		-- Mais lenta que a das outras armas, pelo peso
		Spring = { Frequency = 3, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a alça, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

local AWM: Item = {
	ToolName = WeaponConfig.Weapons.AWM.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.8, -1.5),
	MuzzlePoint = AwmModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = AwmModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.07, -0.78),
			Elbow = Vector3.new(-1, -0.95, 0.35),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da AWM durante a recarga
		Reload = {
			Spring = { Frequency = 2.2, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.2, 0.15),
			Rotation = Vector3.new(0.3, 0.4, 0.6),
			ReturnDuration = 0.4,
		},
	},
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 12,
		Spring = { Frequency = 5, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a ocular, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
		ReticlePart = AwmModelModule.EyepiecePartName,
		HasScope = true,
		HidesHipCrosshair = true,
		SensitivityScale = 0.3,
		Zoom = { MinFieldOfView = 6, MaxFieldOfView = 24 },
	},
}

local KAR98K: Item = {
	ToolName = WeaponConfig.Weapons.Kar98k.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.78, -1.5),
	MuzzlePoint = Kar98kModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = Kar98kModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.16, 0.24),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.07, -0.78),
			Elbow = Vector3.new(-1, -0.95, 0.35),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Um solavanco por bala: precisa caber no ReloadDuration da Kar98k
		Reload = {
			Spring = { Frequency = 3.2, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.15, -0.15, 0.1),
			Rotation = Vector3.new(0.25, 0.3, 0.5),
			ReturnDuration = 0.15,
		},
	},
	Sprint = WEAPON_SPRINT,
	-- Termina antes do tiro seguinte
	Bolt = {
		PartNames = Kar98kModelModule.BoltPartNames,
		KnobPartName = Kar98kModelModule.BoltKnobPartName,
		ArmLimb = "Right Arm",
		HandOffset = Vector3.new(0.1, -0.06, 0.05),
		Axis = Kar98kModelModule.BoltAxis,
		LiftAngle = math.rad(60),
		Travel = 0.18,
		Delay = 0.15,
		Duration = 0.8,
	},
	Aim = {
		FieldOfView = 45,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 4, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a alça, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

local M14: Item = {
	ToolName = WeaponConfig.Weapons.M14.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.78, -1.5),
	MuzzlePoint = M14ModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = M14ModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.16, 0.24),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.07, -0.78),
			Elbow = Vector3.new(-1, -0.95, 0.35),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da M14 durante a recarga
		Reload = {
			Spring = { Frequency = 2.4, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.2, 0.15),
			Rotation = Vector3.new(0.35, 0.4, 0.6),
			ReturnDuration = 0.3,
		},
	},
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 48,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 4, DampingRatio = 1 },
		EyeDistance = 0.62, -- do olho até o aro, em studs: perto, como na arma real
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

local P90: Item = {
	ToolName = WeaponConfig.Weapons.P90.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.5, -0.78, -1.5),
	MuzzlePoint = P90ModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = P90ModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.18),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.2, -0.24),
			Elbow = Vector3.new(-1, -0.95, 0.85),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da P90 durante a recarga: menos tombada, para o carregador de cima aparecer
		Reload = {
			Spring = { Frequency = 2.4, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.15, -0.2, 0.1),
			Rotation = Vector3.new(0.3, 0.35, 0.45),
			ReturnDuration = 0.35,
		},
	},
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 55,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 4.5, DampingRatio = 1 },
		EyeDistance = 0.8, -- do olho até a janela, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
		ReticlePart = HolographicSightModule.ReticlePartName,
	},
}

local FAMAS: Item = {
	ToolName = WeaponConfig.Weapons.FAMAS.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.82, -1.5),
	MuzzlePoint = FamasModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = FamasModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.12, -0.5),
			Elbow = Vector3.new(-1, -0.95, 0.6),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da FAMAS durante a recarga
		Reload = {
			Spring = { Frequency = 2.4, DampingRatio = 0.8 },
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
		EyeDistance = 0.62, -- do olho até o aro, em studs: perto, como na arma real
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

local AA12: Item = {
	ToolName = WeaponConfig.Weapons.AA12.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.84, -1.5),
	MuzzlePoint = Aa12ModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = Aa12ModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.06, -0.78),
			Elbow = Vector3.new(-1, -0.95, 0.4),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da AA-12 durante a recarga
		Reload = {
			Spring = { Frequency = 2, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.25, 0.15),
			Rotation = Vector3.new(0.35, 0.4, 0.6),
			ReturnDuration = 0.4,
		},
	},
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 60,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 3.6, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a alça, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
	},
}

local VSS: Item = {
	ToolName = WeaponConfig.Weapons.VSS.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.55, -0.8, -1.5),
	MuzzlePoint = VssModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = VssModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.04, -0.56),
			Elbow = Vector3.new(-1, -0.95, 0.5),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da VSS durante a recarga
		Reload = {
			Spring = { Frequency = 2.3, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.2, 0.15),
			Rotation = Vector3.new(0.3, 0.4, 0.6),
			ReturnDuration = 0.35,
		},
	},
	Sprint = WEAPON_SPRINT,
	-- Zoom fixo, sem o bloco Zoom: o scroll continua trocando de item
	Aim = {
		FieldOfView = 30,
		Spring = { Frequency = 5, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a ocular, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
		ReticlePart = VssModelModule.EyepiecePartName,
		HasScope = true,
		ScopeReticle = "PSO1",
		SensitivityScale = 0.6,
	},
}

local MINIGUN: Item = {
	ToolName = WeaponConfig.Weapons.Minigun.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.65, -0.88, -1.4),
	MuzzlePoint = MinigunModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	Parts = MinigunModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.24, 0.24),
			Elbow = Vector3.new(0.25, -0.95, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.24, 0.05, -0.6),
			Elbow = Vector3.new(-1.1, -0.85, 0.45),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da Minigun durante a recarga, a mais lenta de todas
		Reload = {
			Spring = { Frequency = 1.6, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.25, 0.1),
			Rotation = Vector3.new(0.25, 0.35, 0.5),
			ReturnDuration = 0.6,
		},
	},
	Sprint = WEAPON_SPRINT,
	BarrelSpin = {
		PartNames = MinigunModelModule.SpinningPartNames,
		RootPartName = MinigunModelModule.SpinRootName,
		Center = MinigunModelModule.BarrelCenter,
		Speed = 14,
	},
	Aim = {
		FieldOfView = 60,
		-- Rapidez com que o campo de visão fecha e abre
		Spring = { Frequency = 3, DampingRatio = 1 },
		EyeDistance = 1, -- sem efeito: a arma não vai ao centro
		RecoilScale = 1, -- o recuo não muda com o zoom
		SwayScale = 0.5, -- quanto do balanço da passada e do atraso de giro sobra com o zoom
		IsHipAim = true,
	},
}

local VECTOR: Item = {
	ToolName = WeaponConfig.Weapons.Vector.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.5, -0.74, -1.5),
	MuzzlePoint = VectorModelModule.MuzzlePoint,
	RecoilYawScale = RIFLE_RECOIL_YAW_SCALE,
	RecoilImpulseScale = 0.7, -- mais leve por tiro, pela cadência alta
	Parts = VectorModelModule.Parts,
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.2, -0.52),
			Elbow = Vector3.new(-1, -0.95, 0.6),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Pose da Vector durante a recarga, curta como ela
		Reload = {
			Spring = { Frequency = 2.6, DampingRatio = 0.8 },
			Offset = Vector3.new(-0.2, -0.15, 0.1),
			Rotation = Vector3.new(0.35, 0.4, 0.6),
			ReturnDuration = 0.3,
		},
	},
	Sprint = WEAPON_SPRINT,
	Aim = {
		FieldOfView = 55,
		-- Rapidez com que a arma vai até o centro e volta
		Spring = { Frequency = 4.5, DampingRatio = 1 },
		EyeDistance = 1, -- do olho até a janela, em studs
		RecoilScale = 0.12, -- quanto do recuo sobra mirando
		SwayScale = 0.15, -- quanto do balanço da passada e do atraso de giro sobra mirando
		ReticlePart = HolographicSightModule.ReticlePartName,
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
		ItemMeshModule.spec("Shovel/Body", { Origin = SHOVEL_TILT }),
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

-- Cabo do martelo parado, inclinado para a frente
local HAMMER_TILT = CFrame.Angles(math.rad(-35), math.rad(15), 0)

local HAMMER: Item = {
	ToolName = BlockPlacementConfig.ToolName,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(1.1, -1.15, -2.6),
	Parts = {
		ItemMeshModule.spec("Hammer/Body", { Origin = HAMMER_TILT * CFrame.new(0, 0.4, 0) }),
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.1, 0.1),
			Elbow = Vector3.new(0.35, -0.8, 1.4),
		},
	},
	Animations = {
		Equip = EQUIP,
		-- Martelada ao construir. A volta começa em RiseDuration e precisa terminar
		-- dentro de BlockPlacementConfig.PlaceInterval
		Swing = {
			Spring = { Frequency = 6, DampingRatio = 0.8 },
			StartOffset = Vector3.new(0, 0.1, 0.05),
			StartRotation = Vector3.new(math.rad(20), 0, 0),
			PeakOffset = Vector3.new(-0.15, 0, -0.3),
			PeakRotation = Vector3.new(math.rad(-40), 0, 0),
			RiseDuration = 0.08,
		},
	},
	Sprint = HAMMER_SPRINT,
}

-- A caixa na mão é a mesma malha que vai para o chão, menor, girada por rotation. A mão segura
-- um ponto de pega no meio dela
local function buildBoxParts(modelName: string, rotation: CFrame): { PartSpec }
	local scale = DeployableBoxConfig.HeldScale
	local size = DeployableBoxConfig.Size * scale
	-- A origem da malha é o centro da base: desce meia altura para o centro ficar na mão
	local origin = rotation * CFrame.new(0, -size.Y / 2, 0)

	return {
		ItemMeshModule.grip("Grip", CFrame.identity),
		ItemMeshModule.spec(`{modelName}/Body`, { Origin = origin, Scale = scale }),
	}
end

local MED_KIT: Item = {
	ToolName = GadgetConfig.Gadgets.MedKit.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.95, -1.05, -2.4),
	Parts = buildBoxParts("MedKit", CFrame.identity),
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.3, 0.1),
			Elbow = Vector3.new(0.3, -1, 1.4),
		},
	},
	Animations = {
		Equip = EQUIP,
	},
	Sprint = HAMMER_SPRINT,
}

local SHIELD_BOX: Item = {
	ToolName = GadgetConfig.Gadgets.ShieldBox.Id,
	RestOffset = MED_KIT.RestOffset,
	-- Girada, para o escudo ficar em pé para quem segura
	Parts = buildBoxParts("ShieldBox", CFrame.Angles(0, math.pi, 0)),
	Arms = MED_KIT.Arms,
	Animations = MED_KIT.Animations,
	Sprint = MED_KIT.Sprint,
}

local DIRT_BOX: Item = {
	ToolName = GadgetConfig.Gadgets.DirtBox.Id,
	RestOffset = MED_KIT.RestOffset,
	Parts = buildBoxParts("DirtBox", CFrame.identity),
	Arms = MED_KIT.Arms,
	Animations = MED_KIT.Animations,
	Sprint = MED_KIT.Sprint,
}

local BINOCULARS: Item = {
	ToolName = GadgetConfig.Gadgets.Binoculars.Id,
	RestOffset = Vector3.new(0.35, -0.65, -1.7),
	Parts = {
		-- O ponto de pega fica na ponte entre os tubos
		ItemMeshModule.grip("Grip", CFrame.identity),
		ItemMeshModule.spec("Binoculars/Body"),
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.45, -0.15, 0.1),
			Elbow = Vector3.new(0.8, -0.8, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.45, -0.15, 0.1),
			Elbow = Vector3.new(-1, -0.8, 1.3),
		},
	},
	Animations = {
		Equip = EQUIP,
	},
	Sprint = HAMMER_SPRINT,
}

-- O arremesso: o braço vem de trás e passa à frente. Dura o ThrowableConfig.Animation.Duration
local THROW_SWING: Swing = {
	Spring = { Frequency = 5, DampingRatio = 0.9 },
	StartOffset = Vector3.new(0.35, 0.55, 0.7),
	StartRotation = Vector3.new(1.1, 0, -0.25),
	PeakOffset = Vector3.new(-0.5, -0.15, -1.2),
	PeakRotation = Vector3.new(-1.2, 0.25, 0.2),
	RiseDuration = 0.18,
}

-- Também é o desenho da granada no ar
local GRENADE: Item = {
	ToolName = ThrowableConfig.Throwables.Grenade.Id,
	RestOffset = Vector3.new(0.75, -0.75, -1.8),
	Parts = {
		-- O ponto de pega fica no meio do corpo
		ItemMeshModule.grip("Grip", CFrame.identity),
		ItemMeshModule.spec("Grenade/Body"),
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.3, 0.1),
			Elbow = Vector3.new(0.3, -1, 1.4),
		},
	},
	Animations = {
		Equip = EQUIP,
		Swing = THROW_SWING,
	},
	Sprint = HAMMER_SPRINT,
}

-- Uma lata cinza, para não ser confundida com a granada. Também é o desenho dela no ar
local SMOKE: Item = {
	ToolName = ThrowableConfig.Throwables.Smoke.Id,
	RestOffset = GRENADE.RestOffset,
	Parts = {
		-- O ponto de pega fica no meio da lata
		ItemMeshModule.grip("Grip", CFrame.identity),
		ItemMeshModule.spec("Smoke/Body"),
	},
	Arms = GRENADE.Arms,
	Animations = GRENADE.Animations,
	Sprint = GRENADE.Sprint,
}

-- Com indexador, para o controlador poder percorrer os itens
local ITEMS: { [string]: Item } = {
	[MP5.ToolName] = MP5,
	[M870.ToolName] = M870,
	[RIFLE.ToolName] = RIFLE,
	[AK47.ToolName] = AK47,
	[M249.ToolName] = M249,
	[AWM.ToolName] = AWM,
	[KAR98K.ToolName] = KAR98K,
	[M14.ToolName] = M14,
	[P90.ToolName] = P90,
	[FAMAS.ToolName] = FAMAS,
	[AA12.ToolName] = AA12,
	[VSS.ToolName] = VSS,
	[MINIGUN.ToolName] = MINIGUN,
	[VECTOR.ToolName] = VECTOR,
	[PISTOL.ToolName] = PISTOL,
	[GLOCK18.ToolName] = GLOCK18,
	[M1911.ToolName] = M1911,
	[MAUSER_C96.ToolName] = MAUSER_C96,
	[MK23.ToolName] = MK23,
	[REVOLVER.ToolName] = REVOLVER,
	[SAWED_OFF.ToolName] = SAWED_OFF,
	[DESERT_EAGLE.ToolName] = DESERT_EAGLE,
	Shovel = SHOVEL,
	[HAMMER.ToolName] = HAMMER,
	[BINOCULARS.ToolName] = BINOCULARS,
	[MED_KIT.ToolName] = MED_KIT,
	[SHIELD_BOX.ToolName] = SHIELD_BOX,
	[DIRT_BOX.ToolName] = DIRT_BOX,
	[GRENADE.ToolName] = GRENADE,
	[SMOKE.ToolName] = SMOKE,
}

local ViewModelConfig = {
	Items = table.freeze(ITEMS),

	-- Até onde se veem girar os canos das armas dos outros jogadores (ver BarrelSpin), em studs da
	-- câmera
	BarrelSpinMaxDistance = 100,

	-- Campo de visão fora da mira
	NormalFieldOfView = 70,

	-- Quanto da mira (de 0 a 1) precisa estar completo para a luneta começar a aparecer, e para
	-- ela ficar opaca e a arma sair da tela
	ScopeFadeStart = 0.6,
	ScopeThreshold = 0.97,

	-- Zoom ajustável da luneta: scroll no PC e pinça no toque
	ScopeZoom = table.freeze({
		WheelStep = 1.2, -- quanto cada passo do scroll aproxima ou afasta
		Spring = table.freeze({ Frequency = 8, DampingRatio = 1 }),
	}),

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

	-- Manga do uniforme e faixa do time sobre o braço (studs)
	Sleeve = table.freeze({
		Thickness = 0.44,
		HandLength = 0.35, -- ponta do braço que fica sem manga
		-- Do começo da mão até o centro da faixa. Perto dela porque o resto do braço sai da tela
		BandDistance = 0.65,
		BandLength = 0.18,
		BandThickness = 0.48,
		-- Punho dourado do VIP, na ponta da manga
		CuffLength = 0.1,
		CuffThickness = 0.47,
	}),

	-- Recuo do tiro (só visual, não desloca a mira)
	Recoil = {
		Spring = { Frequency = 5, DampingRatio = 0.6 }, -- como o item volta após o coice
		KickImpulse = Vector3.new(0, 1.5, 22), -- empurrão a cada tiro (cima e para trás)
		PitchImpulse = 9, -- força com que o cano levanta
		YawImpulse = 2, -- força do desvio lateral, sorteado para os dois lados
		RollImpulse = 3, -- força do tombo, sorteado para os dois lados
		MaxKick = 0.6, -- deslocamento máximo, em studs; a Desert Eagle chega a 0,52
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
