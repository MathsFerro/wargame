--!strict
-- Peças da Desert Eagle. O corpo é a malha low poly "DesertEagle/Body" e "DesertEagle/Slide" (modelo em
-- tools/models/models/DesertEagle.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- a alça e a massa, que a mira usa.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", CFrame.new(0, -0.27, 0.13) * CFrame.Angles(math.rad(-12), 0, 0)),
	ItemMeshModule.spec("DesertEagle/Body"),
	ItemMeshModule.spec("DesertEagle/Slide"),
	part("FrontSight", DARK, Vector3.new(0.05, 0.1, 0.07), Vector3.new(0, 0.34, -0.85)),
	part("RearSightLeft", DARK, Vector3.new(0.055, 0.08, 0.07), Vector3.new(-0.07, 0.35, 0.28)),
	part("RearSightRight", DARK, Vector3.new(0.055, 0.08, 0.07), Vector3.new(0.07, 0.35, 0.28)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.18, -0.92),
	Parts = parts,
	SlidePartNames = table.freeze({ "Slide", "RearSightLeft", "RearSightRight" }),
})
