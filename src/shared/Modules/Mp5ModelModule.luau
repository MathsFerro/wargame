--!strict
-- Peças da MP5: caixa curta, carregador curvo, cano quase sem sobra, massa dentro de um aro, só
-- com os dois metais.
-- Receita completa em docs/3d/models/mp5/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

-- Altura da linha de mira: a ponta da massa, o centro do aro e o topo dos postes da alça
local SIGHT_HEIGHT = 0.41
local FRONT_SIGHT_Z = -1
local REAR_SIGHT_Z = 0.12
local COCKING_TUBE_TOP = 0.31

-- O nome das peças não pode começar por "SightRing", que o modelo no chão dispensa
-- (ver DroppedWeaponConfig)
local FRONT_RING = table.freeze({
	Sides = 8,
	InnerRadius = 0.045,
	OuterRadius = 0.057,
	Depth = 0.024,
})

local function addFrontSight(parts: { WeaponPartModule.PartSpec })
	local baseTop = SIGHT_HEIGHT - FRONT_RING.InnerRadius
	local width = WeaponPartModule.getRingSegmentWidth(FRONT_RING)
	local baseSize = Vector3.new(width, baseTop - COCKING_TUBE_TOP, FRONT_RING.Depth)
	local basePosition = Vector3.new(0, (baseTop + COCKING_TUBE_TOP) / 2, FRONT_SIGHT_Z)
	table.insert(parts, part("FrontSightBase", DARK, baseSize, basePosition))

	local postSize = Vector3.new(0.013, FRONT_RING.InnerRadius, 0.018)
	local postHeight = SIGHT_HEIGHT - FRONT_RING.InnerRadius / 2
	local postPosition = Vector3.new(0, postHeight, FRONT_SIGHT_Z)
	table.insert(parts, part("FrontSight", DARK, postSize, postPosition))

	local center = Vector3.new(0, SIGHT_HEIGHT, FRONT_SIGHT_Z)
	for index = 0, FRONT_RING.Sides - 1 do
		local name = `FrontSightRing{index + 1}`
		table.insert(parts, WeaponPartModule.createRingSegment(name, FRONT_RING, center, index))
	end
end

-- Os postes ficam por fora do aro visto na mira, para não o cobrirem
local function rearPost(name: string, side: number): WeaponPartModule.PartSpec
	local position = Vector3.new(side * 0.07, SIGHT_HEIGHT - 0.045, REAR_SIGHT_Z)

	return part(name, DARK, Vector3.new(0.035, 0.09, 0.08), position)
end

local parts: { WeaponPartModule.PartSpec } = {
	part("Receiver", METAL, Vector3.new(0.22, 0.24, 0.72), Vector3.new(0, 0.13, -0.14)),
	part("Grip", DARK, Vector3.new(0.2, 0.4, 0.22), Vector3.new(0, -0.13, 0.13), -20),
	part("TriggerGuard", DARK, Vector3.new(0.08, 0.05, 0.24), Vector3.new(0, -0.12, -0.07)),
	part("MagazineTop", DARK, Vector3.new(0.15, 0.3, 0.18), Vector3.new(0, -0.11, -0.34), 8),
	part("MagazineBottom", DARK, Vector3.new(0.14, 0.28, 0.18), Vector3.new(0, -0.36, -0.405), 22),
	part("StockRail", DARK, Vector3.new(0.14, 0.08, 0.5), Vector3.new(0, 0.14, 0.47)),
	part("Stock", METAL, Vector3.new(0.18, 0.34, 0.12), Vector3.new(0, 0.07, 0.76)),
	part("Handguard", DARK, Vector3.new(0.26, 0.22, 0.44), Vector3.new(0, 0.11, -0.72)),
	part("CockingTube", METAL, Vector3.new(0.12, 0.12, 0.56), Vector3.new(0, 0.25, -0.78)),
	part("Barrel", METAL, Vector3.new(0.1, 0.1, 0.22), Vector3.new(0, 0.13, -1.03)),
	part("RearSightBase", METAL, Vector3.new(0.18, 0.08, 0.12), Vector3.new(0, 0.28, REAR_SIGHT_Z)),
	rearPost("RearSightLeft", -1),
	rearPost("RearSightRight", 1),
}
addFrontSight(parts)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.13, -1.14),
	Parts = parts,
})
