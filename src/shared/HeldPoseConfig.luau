--!strict
-- Como o personagem R6 segura cada item, visto pelos outros. Só visual: o server não usa a
-- pose no acerto. A chave é o nome da Tool. Eixos do tronco: X = direita, Y = cima,
-- -Z = frente. Distâncias em studs e ângulos em radianos.

local BlockPlacementConfig = require(script.Parent.BlockPlacementConfig)
local GadgetConfig = require(script.Parent.GadgetConfig)
local ShovelConfig = require(script.Parent.ShovelConfig)
local ThrowableConfig = require(script.Parent.ThrowableConfig)
local WeaponConfig = require(script.Parent.WeaponConfig)

export type Arm = {
	Pitch: number, -- 0 = braço caído, 90 graus = esticado para a frente
	Yaw: number, -- quanto vira para dentro, em direção ao outro braço
	Extend: number, -- quanto sai do ombro, para a mão alcançar o item (o R6 não tem cotovelo)
}
export type Pose = {
	RightArm: Arm, -- a Tool sempre fica presa na mão direita
	LeftArm: Arm?, -- sem ele, o braço esquerdo segue a animação
	-- Do centro da ponta do braço direito até o ponto de pega do item. Não vale para o
	-- bloco, que tem Grip próprio
	GripOffset: Vector3,
	-- Inclinação dos braços com o item enquanto se corre, no lugar da inclinação da mira
	-- (negativa = para baixo)
	SprintPitch: number,
}

local TWO_HANDED_RIGHT: Arm = table.freeze({ Pitch = math.rad(90), Yaw = math.rad(22), Extend = 0 })
local TWO_HANDED_LEFT: Arm =
	table.freeze({ Pitch = math.rad(90), Yaw = math.rad(50), Extend = 0.45 })

local SPRINT_PITCH = math.rad(-45)

local WEAPON: Pose = table.freeze({
	RightArm = TWO_HANDED_RIGHT,
	LeftArm = TWO_HANDED_LEFT,
	-- Para dentro e para cima, para a arma não ficar enterrada no braço
	GripOffset = Vector3.new(-0.35, 0.12, 0.05),
	SprintPitch = SPRINT_PITCH,
})

local SHOVEL: Pose = table.freeze({
	RightArm = TWO_HANDED_RIGHT,
	LeftArm = TWO_HANDED_LEFT,
	GripOffset = Vector3.new(-0.35, 0, 0),
	SprintPitch = SPRINT_PITCH,
})

local HAMMER: Pose = table.freeze({
	RightArm = table.freeze({ Pitch = math.rad(80), Yaw = math.rad(10), Extend = 0 }),
	GripOffset = Vector3.zero,
	SprintPitch = SPRINT_PITCH,
})

local BINOCULARS: Pose = table.freeze({
	RightArm = TWO_HANDED_RIGHT,
	LeftArm = TWO_HANDED_LEFT,
	GripOffset = Vector3.new(-0.35, 0.2, 0),
	SprintPitch = SPRINT_PITCH,
})

local BOX: Pose = table.freeze({
	RightArm = HAMMER.RightArm,
	-- Apoiada em cima do braço, sem entrar nele
	GripOffset = Vector3.new(0, 0.68, 0.15),
	SprintPitch = SPRINT_PITCH,
})

local GRENADE: Pose = table.freeze({
	RightArm = HAMMER.RightArm,
	GripOffset = Vector3.new(0, 0.25, -0.2),
	SprintPitch = SPRINT_PITCH,
})

local POSES: { [string]: Pose } = {
	[WeaponConfig.Weapons.MP5.Id] = WEAPON,
	[WeaponConfig.Weapons.M870.Id] = WEAPON,
	[WeaponConfig.Weapons.Rifle.Id] = WEAPON,
	[WeaponConfig.Weapons.AK47.Id] = WEAPON,
	[WeaponConfig.Weapons.M249.Id] = WEAPON,
	[WeaponConfig.Weapons.AWM.Id] = WEAPON,
	[WeaponConfig.Weapons.Kar98k.Id] = WEAPON,
	[WeaponConfig.Weapons.M14.Id] = WEAPON,
	[WeaponConfig.Weapons.P90.Id] = WEAPON,
	[WeaponConfig.Weapons.FAMAS.Id] = WEAPON,
	[WeaponConfig.Weapons.AA12.Id] = WEAPON,
	[WeaponConfig.Weapons.VSS.Id] = WEAPON,
	[WeaponConfig.Weapons.Minigun.Id] = WEAPON,
	[WeaponConfig.Weapons.Vector.Id] = WEAPON,
	[WeaponConfig.Weapons.Pistol.Id] = WEAPON,
	[WeaponConfig.Weapons.Glock18.Id] = WEAPON,
	[WeaponConfig.Weapons.M1911.Id] = WEAPON,
	[WeaponConfig.Weapons.MauserC96.Id] = WEAPON,
	[WeaponConfig.Weapons.MK23.Id] = WEAPON,
	[WeaponConfig.Weapons.Revolver.Id] = WEAPON,
	[WeaponConfig.Weapons.SawedOff.Id] = WEAPON,
	[WeaponConfig.Weapons.DesertEagle.Id] = WEAPON,
	[ShovelConfig.ToolName] = SHOVEL,
	[BlockPlacementConfig.ToolName] = HAMMER,
	[GadgetConfig.Gadgets.Binoculars.Id] = BINOCULARS,
	[GadgetConfig.Gadgets.MedKit.Id] = BOX,
	[GadgetConfig.Gadgets.ShieldBox.Id] = BOX,
	[GadgetConfig.Gadgets.DirtBox.Id] = BOX,
	[ThrowableConfig.Throwables.Grenade.Id] = GRENADE,
	[ThrowableConfig.Throwables.Smoke.Id] = GRENADE,
}

return table.freeze({
	Poses = table.freeze(POSES),
	-- Como os braços abaixam na corrida e voltam
	SprintSpring = table.freeze({ Frequency = 3, DampingRatio = 1 }),
})
