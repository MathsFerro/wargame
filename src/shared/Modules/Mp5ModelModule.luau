--!strict
-- Peças da MP5. O corpo é a malha low poly "MP5/Body" (modelo em tools/models/models/MP5.js); em
-- Part ficam o ponto de pega, por onde a mão segura, e as miras de ferro: a massa dentro
-- de um aro e os dois postes da alça.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

-- Altura da linha de mira: a ponta da massa, o centro do aro e o topo dos postes da alça
local SIGHT_HEIGHT = 0.41
local FRONT_SIGHT_Z = -1
local REAR_SIGHT_Z = 0.12

-- O nome das peças não pode começar por "SightRing", que o modelo no chão dispensa
-- (ver DroppedWeaponConfig)
local FRONT_RING = table.freeze({
	Sides = 8,
	InnerRadius = 0.045,
	OuterRadius = 0.057,
	Depth = 0.024,
})

-- O pé do aro faz parte da malha
local function addFrontSight(parts: { WeaponPartModule.PartSpec })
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

local gripOffset = CFrame.new(0, -0.13, 0.13) * CFrame.Angles(math.rad(-20), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("MP5/Body"),
	rearPost("RearSightLeft", -1),
	rearPost("RearSightRight", 1),
}
addFrontSight(parts)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.13, -1.14),
	Parts = parts,
})
