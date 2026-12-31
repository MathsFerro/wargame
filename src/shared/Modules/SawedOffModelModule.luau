--!strict
-- Peças da escopeta de cano serrado: dois canos curtos e grossos lado a lado, guarda-mão e punho
-- curvo de madeira, sem coronha. Receita completa em docs/3d/models/sawedoff/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local WOOD = WeaponPartModule.Wood
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local parts: { WeaponPartModule.PartSpec } = {
	part("BarrelLeft", METAL, Vector3.new(0.15, 0.16, 0.98), Vector3.new(-0.077, 0.15, -0.61)),
	part("BarrelRight", METAL, Vector3.new(0.15, 0.16, 0.98), Vector3.new(0.077, 0.15, -0.61)),
	part("BarrelRib", DARK, Vector3.new(0.05, 0.04, 0.96), Vector3.new(0, 0.225, -0.61)),
	part("Forend", WOOD, Vector3.new(0.27, 0.13, 0.46), Vector3.new(0, 0.025, -0.5)),
	part("Receiver", DARK, Vector3.new(0.26, 0.26, 0.36), Vector3.new(0, 0.1, -0.02)),
	part("Grip", WOOD, Vector3.new(0.18, 0.36, 0.24), Vector3.new(0, -0.1, 0.18), -32),
	part("GripButt", WOOD, Vector3.new(0.19, 0.24, 0.23), Vector3.new(0, -0.31, 0.27), -10),
	part("HammerLeft", DARK, Vector3.new(0.05, 0.14, 0.06), Vector3.new(-0.08, 0.22, 0.15), 30),
	part("HammerRight", DARK, Vector3.new(0.05, 0.14, 0.06), Vector3.new(0.08, 0.22, 0.15), 30),
	part("Trigger", METAL, Vector3.new(0.05, 0.12, 0.05), Vector3.new(0, -0.08, -0.04)),
	part("TriggerGuard", METAL, Vector3.new(0.07, 0.04, 0.28), Vector3.new(0, -0.15, -0.03)),
	part("TriggerGuardFront", METAL, Vector3.new(0.07, 0.13, 0.04), Vector3.new(0, -0.09, -0.17)),
	part("FrontSight", DARK, Vector3.new(0.045, 0.13, 0.05), Vector3.new(0, 0.305, -1.05)),
	part("RearSightLeft", DARK, Vector3.new(0.045, 0.15, 0.06), Vector3.new(-0.06, 0.295, 0)),
	part("RearSightRight", DARK, Vector3.new(0.045, 0.15, 0.06), Vector3.new(0.06, 0.295, 0)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.15, -1.1),
	Parts = parts,
	-- O que dobra para baixo na recarga, e o ponto do eixo em que dobra
	HingedPartNames = table.freeze({
		"BarrelLeft",
		"BarrelRight",
		"BarrelRib",
		"Forend",
		"FrontSight",
	}),
	Hinge = Vector3.new(0, 0, -0.17),
})
