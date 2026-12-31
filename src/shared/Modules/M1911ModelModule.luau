--!strict
-- Peças da M1911: ferrolho longo e fino, placas de madeira no punho e cão aparente.
-- Receita completa em docs/3d/models/m1911/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local WOOD = WeaponPartModule.Wood
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local parts: { WeaponPartModule.PartSpec } = {
	part("Slide", METAL, Vector3.new(0.19, 0.2, 1.02), Vector3.new(0, 0.16, -0.22)),
	part("Barrel", DARK, Vector3.new(0.11, 0.11, 0.4), Vector3.new(0, 0.16, -0.56)),
	part("Frame", DARK, Vector3.new(0.18, 0.13, 0.78), Vector3.new(0, 0, -0.14)),
	part("Beavertail", DARK, Vector3.new(0.12, 0.04, 0.12), Vector3.new(0, 0.02, 0.27)),
	part("Grip", DARK, Vector3.new(0.17, 0.5, 0.26), Vector3.new(0, -0.26, 0.14), -12),
	part("GripPanelLeft", WOOD, Vector3.new(0.04, 0.4, 0.2), Vector3.new(-0.095, -0.26, 0.14), -12),
	part("GripPanelRight", WOOD, Vector3.new(0.04, 0.4, 0.2), Vector3.new(0.095, -0.26, 0.14), -12),
	part("Hammer", DARK, Vector3.new(0.06, 0.14, 0.05), Vector3.new(0, 0.17, 0.28), 30),
	part("Trigger", METAL, Vector3.new(0.05, 0.12, 0.05), Vector3.new(0, -0.11, -0.09)),
	part("TriggerGuard", DARK, Vector3.new(0.07, 0.04, 0.26), Vector3.new(0, -0.19, -0.11)),
	part("TriggerGuardFront", DARK, Vector3.new(0.07, 0.16, 0.04), Vector3.new(0, -0.13, -0.25)),
	part("FrontSight", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(0, 0.295, -0.66)),
	part("RearSightLeft", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(-0.06, 0.295, 0.22)),
	part("RearSightRight", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(0.06, 0.295, 0.22)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.16, -0.76),
	Parts = parts,
	SlidePartNames = table.freeze({ "Slide", "FrontSight", "RearSightLeft", "RearSightRight" }),
})
