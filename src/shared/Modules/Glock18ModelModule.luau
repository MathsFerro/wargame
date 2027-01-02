--!strict
-- Peças da Glock 18. O corpo é a malha low poly "Glock18/Body" e "Glock18/Slide" (modelo em
-- tools/models/models/Glock18.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- a alça e a massa, que a mira usa.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", CFrame.new(0, -0.25, 0.12) * CFrame.Angles(math.rad(-10), 0, 0)),
	ItemMeshModule.spec("Glock18/Body"),
	ItemMeshModule.spec("Glock18/Slide"),
	part("FrontSight", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(0, 0.305, -0.64)),
	part("RearSightLeft", DARK, Vector3.new(0.05, 0.08, 0.06), Vector3.new(-0.065, 0.305, 0.24)),
	part("RearSightRight", DARK, Vector3.new(0.05, 0.08, 0.06), Vector3.new(0.065, 0.305, 0.24)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.16, -0.75),
	Parts = parts,
	SlidePartNames = table.freeze({ "Slide", "FrontSight", "RearSightLeft", "RearSightRight" }),
})
