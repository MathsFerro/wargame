--!strict
-- Como o personagem R6 segura cada item, visto pelos outros. Só visual: o server não usa a
-- pose no acerto. A chave é o nome da Tool. Eixos do tronco: X = direita, Y = cima,
-- -Z = frente. Distâncias em studs e ângulos em radianos.

local BlockPlacementConfig = require(script.Parent.BlockPlacementConfig)
local ShovelConfig = require(script.Parent.ShovelConfig)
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
}

local TWO_HANDED_RIGHT: Arm = table.freeze({ Pitch = math.rad(90), Yaw = math.rad(22), Extend = 0 })
local TWO_HANDED_LEFT: Arm =
	table.freeze({ Pitch = math.rad(90), Yaw = math.rad(50), Extend = 0.45 })

local WEAPON: Pose = table.freeze({
	RightArm = TWO_HANDED_RIGHT,
	LeftArm = TWO_HANDED_LEFT,
	-- Para dentro e para cima, para a arma não ficar enterrada no braço
	GripOffset = Vector3.new(-0.35, 0.12, 0.05),
})

local SHOVEL: Pose = table.freeze({
	RightArm = TWO_HANDED_RIGHT,
	LeftArm = TWO_HANDED_LEFT,
	GripOffset = Vector3.new(-0.35, 0, 0),
})

local BLOCK: Pose = table.freeze({
	RightArm = table.freeze({ Pitch = math.rad(80), Yaw = math.rad(10), Extend = 0 }),
	GripOffset = Vector3.zero,
})

local POSES: { [string]: Pose } = {
	[WeaponConfig.Weapons.Rifle.Id] = WEAPON,
	[WeaponConfig.Weapons.AK47.Id] = WEAPON,
	[WeaponConfig.Weapons.Pistol.Id] = WEAPON,
	[ShovelConfig.ToolName] = SHOVEL,
	[BlockPlacementConfig.ToolName] = BLOCK,
}

return table.freeze({ Poses = table.freeze(POSES) })
