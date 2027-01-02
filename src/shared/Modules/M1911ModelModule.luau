--!strict
-- Peças da M1911. O corpo é a malha low poly "M1911/Body" e "M1911/Slide" (modelo em
-- tools/models/models/M1911.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- a alça e a massa, que a mira usa.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", CFrame.new(0, -0.26, 0.14) * CFrame.Angles(math.rad(-12), 0, 0)),
	ItemMeshModule.spec("M1911/Body"),
	ItemMeshModule.spec("M1911/Slide"),
	part("FrontSight", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(0, 0.295, -0.66)),
	part("RearSightLeft", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(-0.06, 0.295, 0.22)),
	part("RearSightRight", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(0.06, 0.295, 0.22)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.16, -0.76),
	Parts = parts,
	SlidePartNames = table.freeze({ "Slide", "FrontSight", "RearSightLeft", "RearSightRight" }),
})
