--!strict
-- Peças da Glock 18: ferrolho retangular reto e carregador estendido abaixo do punho, só com os
-- dois metais. Receita completa em docs/3d/models/glock18/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local parts: { WeaponPartModule.PartSpec } = {
	part("Slide", METAL, Vector3.new(0.24, 0.22, 1), Vector3.new(0, 0.16, -0.2)),
	part("Barrel", DARK, Vector3.new(0.1, 0.1, 0.4), Vector3.new(0, 0.16, -0.55)),
	part("Frame", DARK, Vector3.new(0.22, 0.12, 0.88), Vector3.new(0, 0, -0.23)),
	part("Grip", DARK, Vector3.new(0.21, 0.5, 0.28), Vector3.new(0, -0.25, 0.12), -10),
	part("Magazine", METAL, Vector3.new(0.15, 0.3, 0.2), Vector3.new(0, -0.62, 0.18), -10),
	part("Trigger", METAL, Vector3.new(0.05, 0.13, 0.05), Vector3.new(0, -0.11, -0.1)),
	part("TriggerGuard", DARK, Vector3.new(0.07, 0.04, 0.28), Vector3.new(0, -0.2, -0.13)),
	part("TriggerGuardFront", DARK, Vector3.new(0.07, 0.17, 0.04), Vector3.new(0, -0.135, -0.28)),
	part("FrontSight", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(0, 0.305, -0.64)),
	part("RearSightLeft", DARK, Vector3.new(0.05, 0.08, 0.06), Vector3.new(-0.065, 0.305, 0.24)),
	part("RearSightRight", DARK, Vector3.new(0.05, 0.08, 0.06), Vector3.new(0.065, 0.305, 0.24)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.16, -0.75),
	Parts = parts,
	SlidePartNames = table.freeze({ "Slide", "FrontSight", "RearSightLeft", "RearSightRight" }),
})
