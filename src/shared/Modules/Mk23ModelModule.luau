--!strict
-- Peças da MK23, com o silenciador fixo. O corpo é a malha low poly "MK23/Body" e "MK23/Slide" (modelo em
-- tools/models/models/MK23.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- a alça e a massa, que a mira usa.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", CFrame.new(0, -0.28, 0.13) * CFrame.Angles(math.rad(-10), 0, 0)),
	ItemMeshModule.spec("MK23/Body"),
	ItemMeshModule.spec("MK23/Slide"),
	part("FrontSight", DARK, Vector3.new(0.05, 0.16, 0.06), Vector3.new(0, 0.37, -0.53)),
	part("RearSightLeft", DARK, Vector3.new(0.05, 0.16, 0.07), Vector3.new(-0.065, 0.37, 0.27)),
	part("RearSightRight", DARK, Vector3.new(0.05, 0.16, 0.07), Vector3.new(0.065, 0.37, 0.27)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.17, -1.36),
	Parts = parts,
	SlidePartNames = table.freeze({ "Slide", "FrontSight", "RearSightLeft", "RearSightRight" }),
})
