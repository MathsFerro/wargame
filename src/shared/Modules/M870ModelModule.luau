--!strict
-- Peças da M870. O corpo é a malha low poly "M870/Body", com a bomba em "M870/Pump" (modelo em
-- tools/models/models/M870.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- a alça e a massa, que a mira usa.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local gripOffset = CFrame.new(0, -0.13, 0.14) * CFrame.Angles(math.rad(-20), 0, 0)

local model: WeaponPartModule.Model = {
	MuzzlePoint = Vector3.new(0, 0.17, -2),
	Parts = {
		ItemMeshModule.grip("Grip", gripOffset),
		ItemMeshModule.spec("M870/Body"),
		ItemMeshModule.spec("M870/Pump"),
		part("FrontSight", DARK, Vector3.new(0.05, 0.19, 0.06), Vector3.new(0, 0.305, -1.9)),
		part("RearSightLeft", DARK, Vector3.new(0.05, 0.08, 0.08), Vector3.new(-0.06, 0.36, 0.1)),
		part("RearSightRight", DARK, Vector3.new(0.05, 0.08, 0.08), Vector3.new(0.06, 0.36, 0.1)),
	},
}

return table.freeze(model)
