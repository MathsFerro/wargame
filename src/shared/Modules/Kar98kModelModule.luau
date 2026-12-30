--!strict
-- Peças da Kar98k: coronha inteiriça de madeira, cano longo, sem carregador aparente, ferrolho com
-- a alavanca dobrada, alça com entalhe em V e massa dentro de um aro redondo.
-- Receita completa em docs/3d/models/kar98k/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal
local WOOD = Color3.fromRGB(86, 72, 63)

local BOLT = "Bolt"
local BOLT_HANDLE = "BoltHandle"
local BOLT_KNOB = "BoltKnob"
-- Eixo em volta do qual o ferrolho gira
local BOLT_AXIS = Vector3.new(0, 0.17, 0)

-- Altura da linha de mira: a ponta da massa, o centro do aro e o topo das abas da alça
local SIGHT_HEIGHT = 0.36
local FRONT_SIGHT_Z = -1.93
local REAR_SIGHT_Z = -0.36

-- Aro em segmentos retos. O lado de baixo é a base da massa. O nome das peças não pode começar
-- por "SightRing", que o modelo no chão dispensa (ver DroppedWeaponConfig)
local RING = table.freeze({
	Sides = 8,
	InnerRadius = 0.075,
	OuterRadius = 0.095,
	Depth = 0.04,
})

-- As duas abas da alça, tombadas para fora, formam o V
local LEAF = table.freeze({
	Size = Vector3.new(0.045, 0.09, 0.04),
	Spread = 0.065, -- do meio da arma até o centro de cada aba
	Roll = math.rad(50),
})

local BARREL_TOP = 0.19

-- side é -1 na aba esquerda e 1 na direita
local function rearLeaf(name: string, side: number): WeaponPartModule.PartSpec
	-- O centro fica abaixo da linha o bastante para o topo da aba, já tombada, parar nela
	local height = SIGHT_HEIGHT - LEAF.Size.Y / 2 * math.cos(LEAF.Roll)
	local position = Vector3.new(side * LEAF.Spread, height, REAR_SIGHT_Z)
	local offset = CFrame.new(position) * CFrame.Angles(0, 0, -side * LEAF.Roll)

	return { Name = name, Size = LEAF.Size, Offset = offset, Color = DARK }
end

local function addFrontSight(parts: { WeaponPartModule.PartSpec })
	local center = CFrame.new(0, SIGHT_HEIGHT, FRONT_SIGHT_Z)
	local step = math.pi * 2 / RING.Sides
	local width = 2 * RING.OuterRadius * math.tan(step / 2)
	local thickness = RING.OuterRadius - RING.InnerRadius

	local baseTop = SIGHT_HEIGHT - RING.InnerRadius
	local baseSize = Vector3.new(width, baseTop - BARREL_TOP, RING.Depth)
	local basePosition = Vector3.new(0, (baseTop + BARREL_TOP) / 2, FRONT_SIGHT_Z)
	table.insert(parts, part("FrontSightBase", DARK, baseSize, basePosition))

	local postSize = Vector3.new(0.022, RING.InnerRadius, 0.03)
	local postPosition = Vector3.new(0, SIGHT_HEIGHT - RING.InnerRadius / 2, FRONT_SIGHT_Z)
	table.insert(parts, part("FrontSight", DARK, postSize, postPosition))

	-- Do topo para os dois lados, sem o segmento de baixo
	local sidesPerHalf = RING.Sides / 2 - 1
	for index = -sidesPerHalf, sidesPerHalf do
		local offset = center
			* CFrame.Angles(0, 0, step * index)
			* CFrame.new(0, RING.InnerRadius + thickness / 2, 0)
		table.insert(parts, {
			Name = `FrontSightRing{index + sidesPerHalf + 1}`,
			Size = Vector3.new(width, thickness, RING.Depth),
			Offset = offset,
			Color = DARK,
		})
	end
end

-- A alavanca sai do ferrolho para a direita e para baixo
local handleOffset = CFrame.new(BOLT_AXIS + Vector3.new(0, 0, 0.13))
	* CFrame.Angles(0, 0, math.rad(-35))

local knob: WeaponPartModule.PartSpec = {
	Name = BOLT_KNOB,
	Size = Vector3.one * 0.07,
	Offset = handleOffset * CFrame.new(0.2, 0, 0),
	Color = DARK,
	Shape = Enum.PartType.Ball,
}

local parts: { WeaponPartModule.PartSpec } = {
	part("Receiver", METAL, Vector3.new(0.2, 0.18, 0.56), Vector3.new(0, 0.14, -0.12)),
	part("Forestock", WOOD, Vector3.new(0.2, 0.16, 1.6), Vector3.new(0, 0.04, -0.7)),
	part("Grip", WOOD, Vector3.new(0.17, 0.3, 0.24), Vector3.new(0, -0.05, 0.24), -35),
	part("Stock", WOOD, Vector3.new(0.18, 0.26, 0.6), Vector3.new(0, -0.03, 0.66), 6),
	part("TriggerGuard", DARK, Vector3.new(0.08, 0.05, 0.24), Vector3.new(0, -0.09, -0.02)),
	part("Barrel", METAL, Vector3.new(0.1, 0.1, 1.66), Vector3.new(0, 0.14, -1.21)),
	part(BOLT, METAL, Vector3.new(0.1, 0.1, 0.34), BOLT_AXIS + Vector3.new(0, 0, 0.17)),
	{
		Name = BOLT_HANDLE,
		Size = Vector3.new(0.14, 0.035, 0.035),
		Offset = handleOffset * CFrame.new(0.12, 0, 0),
		Color = DARK,
	},
	knob,
	part("RearSightBase", METAL, Vector3.new(0.16, 0.08, 0.1), Vector3.new(0, 0.27, REAR_SIGHT_Z)),
	rearLeaf("RearSightLeft", -1),
	rearLeaf("RearSightRight", 1),
}
addFrontSight(parts)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.14, -2.05),
	Parts = parts,
	BoltPartNames = table.freeze({ BOLT, BOLT_HANDLE, BOLT_KNOB }),
	BoltKnobPartName = BOLT_KNOB,
	BoltAxis = BOLT_AXIS,
})
