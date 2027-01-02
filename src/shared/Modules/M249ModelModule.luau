--!strict
-- Peças da M249. O corpo é a malha low poly "M249/Body" (modelo em
-- tools/models/models/M249.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- a alça e a massa, que a mira usa.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local gripOffset = CFrame.new(0, -0.14, 0.14) * CFrame.Angles(math.rad(-20), 0, 0)

local model: WeaponPartModule.Model = {
	MuzzlePoint = Vector3.new(0, 0.15, -2.3),
	Parts = {
		ItemMeshModule.grip("Grip", gripOffset),
		ItemMeshModule.spec("M249/Body"),
		part("FrontSight", DARK, Vector3.new(0.06, 0.28, 0.08), Vector3.new(0, 0.3, -1.9)),
		part("RearSightLeft", DARK, Vector3.new(0.05, 0.1, 0.08), Vector3.new(-0.06, 0.39, 0.06)),
		part("RearSightRight", DARK, Vector3.new(0.05, 0.1, 0.08), Vector3.new(0.06, 0.39, 0.06)),
	},
}

return table.freeze(model)
