--!strict
-- Peças da MK23: ferrolho alto, silenciador octogonal grosso e miras altas, que passam por cima
-- dele. Só com os dois metais. Receita completa em docs/3d/models/mk23/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local parts: { WeaponPartModule.PartSpec } = {
	part("Slide", METAL, Vector3.new(0.26, 0.28, 0.94), Vector3.new(0, 0.17, -0.13)),
	part("Barrel", METAL, Vector3.new(0.12, 0.12, 0.4), Vector3.new(0, 0.17, -0.55)),
	part("Frame", DARK, Vector3.new(0.24, 0.13, 0.84), Vector3.new(0, -0.02, -0.17)),
	part("Grip", DARK, Vector3.new(0.23, 0.54, 0.3), Vector3.new(0, -0.28, 0.13), -10),
	part("MagazineBase", METAL, Vector3.new(0.21, 0.06, 0.28), Vector3.new(0, -0.575, 0.18), -10),
	part("Trigger", METAL, Vector3.new(0.05, 0.13, 0.05), Vector3.new(0, -0.14, -0.11)),
	part("TriggerGuard", DARK, Vector3.new(0.08, 0.04, 0.3), Vector3.new(0, -0.23, -0.14)),
	part("TriggerGuardFront", DARK, Vector3.new(0.08, 0.18, 0.04), Vector3.new(0, -0.16, -0.3)),
	part("FrontSight", DARK, Vector3.new(0.05, 0.16, 0.06), Vector3.new(0, 0.37, -0.53)),
	part("RearSightLeft", DARK, Vector3.new(0.05, 0.16, 0.07), Vector3.new(-0.065, 0.37, 0.27)),
	part("RearSightRight", DARK, Vector3.new(0.05, 0.16, 0.07), Vector3.new(0.065, 0.37, 0.27)),
}
local suppressor = WeaponPartModule.createPrism({
	Name = "Suppressor",
	Color = DARK,
	Sides = 8,
	Apothem = 0.145,
	Length = 0.74,
	Center = Vector3.new(0, 0.17, -0.99),
})
table.move(suppressor, 1, #suppressor, #parts + 1, parts)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.17, -1.36),
	Parts = parts,
	SlidePartNames = table.freeze({ "Slide", "FrontSight", "RearSightLeft", "RearSightRight" }),
})
