--!strict
-- Peças da escopeta de cano serrado. O corpo é a malha low poly "SawedOff/Body", com os canos e o guarda-mão em "SawedOff/Barrels" (modelo em
-- tools/models/models/SawedOff.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- a alça e a massa, que a mira usa.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local BARRELS = "Barrels"

local gripOffset = CFrame.new(0, -0.1, 0.18) * CFrame.Angles(math.rad(-32), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("SawedOff/Body"),
	ItemMeshModule.spec("SawedOff/Barrels", { Name = BARRELS }),
	part("FrontSight", DARK, Vector3.new(0.045, 0.13, 0.05), Vector3.new(0, 0.305, -1.05)),
	part("RearSightLeft", DARK, Vector3.new(0.045, 0.15, 0.06), Vector3.new(-0.06, 0.295, 0)),
	part("RearSightRight", DARK, Vector3.new(0.045, 0.15, 0.06), Vector3.new(0.06, 0.295, 0)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.15, -1.1),
	Parts = parts,
	-- O que dobra para baixo na recarga, e o ponto do eixo em que dobra
	HingedPartNames = table.freeze({ BARRELS, "FrontSight" }),
	Hinge = Vector3.new(0, 0, -0.17),
})
