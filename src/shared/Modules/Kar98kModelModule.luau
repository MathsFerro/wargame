--!strict
-- Peças da Kar98k. O corpo é a malha low poly "Kar98k/Body", com o ferrolho e a alavanca em
-- "Kar98k/Bolt" e a bola da alavanca em "Kar98k/BoltKnob" (modelo em
-- tools/models/models/Kar98k.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- as miras de ferro: a alça com entalhe em V e a massa dentro de um aro redondo.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local BOLT = "Bolt"
-- A malha da bola é centrada na ponta da alavanca, onde a mão pega
local BOLT_KNOB = "BoltKnob"
-- Eixo em volta do qual o ferrolho gira
local BOLT_AXIS = Vector3.new(0, 0.17, 0)

-- Altura da linha de mira: a ponta da massa, o centro do aro e o topo das abas da alça
local SIGHT_HEIGHT = 0.36
local FRONT_SIGHT_Z = -1.93
local REAR_SIGHT_Z = -0.36

-- Aro em segmentos retos, sem o lado de baixo: o pé da massa faz parte da malha. O nome das peças
-- não pode começar por "SightRing", que o modelo no chão dispensa (ver DroppedWeaponConfig)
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

-- side é -1 na aba esquerda e 1 na direita
local function rearLeaf(name: string, side: number): WeaponPartModule.PartSpec
	-- O centro fica abaixo da linha o bastante para o topo da aba, já tombada, parar nela
	local height = SIGHT_HEIGHT - LEAF.Size.Y / 2 * math.cos(LEAF.Roll)
	local position = Vector3.new(side * LEAF.Spread, height, REAR_SIGHT_Z)
	local offset = CFrame.new(position) * CFrame.Angles(0, 0, -side * LEAF.Roll)

	return { Name = name, Size = LEAF.Size, Offset = offset, Color = DARK }
end

local function addFrontSight(parts: { WeaponPartModule.PartSpec })
	local center = Vector3.new(0, SIGHT_HEIGHT, FRONT_SIGHT_Z)

	local postSize = Vector3.new(0.022, RING.InnerRadius, 0.03)
	local postPosition = Vector3.new(0, SIGHT_HEIGHT - RING.InnerRadius / 2, FRONT_SIGHT_Z)
	table.insert(parts, part("FrontSight", DARK, postSize, postPosition))

	-- Do topo para os dois lados, sem o segmento de baixo
	local sidesPerHalf = RING.Sides / 2 - 1
	for index = -sidesPerHalf, sidesPerHalf do
		local name = `FrontSightRing{index + sidesPerHalf + 1}`
		table.insert(parts, WeaponPartModule.createRingSegment(name, RING, center, index))
	end
end

local gripOffset = CFrame.new(0, -0.05, 0.24) * CFrame.Angles(math.rad(-35), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("Kar98k/Body"),
	ItemMeshModule.spec("Kar98k/Bolt", { Name = BOLT }),
	ItemMeshModule.spec("Kar98k/BoltKnob", { Name = BOLT_KNOB }),
	rearLeaf("RearSightLeft", -1),
	rearLeaf("RearSightRight", 1),
}
addFrontSight(parts)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.14, -2.05),
	Parts = parts,
	BoltPartNames = table.freeze({ BOLT, BOLT_KNOB }),
	BoltKnobPartName = BOLT_KNOB,
	BoltAxis = BOLT_AXIS,
})
