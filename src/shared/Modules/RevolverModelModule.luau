--!strict
-- Peças do revólver .357: cano longo e grosso, tambor saliente de 6 lados, cão aparente e punho
-- curvo de madeira. Receita completa em docs/3d/models/revolver/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local WOOD = WeaponPartModule.Wood
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local CYLINDER_SIDES = 6
local CYLINDER_CENTER = Vector3.new(0, 0.15, -0.11)

local parts: { WeaponPartModule.PartSpec } = {
	part("Barrel", METAL, Vector3.new(0.15, 0.31, 0.62), Vector3.new(0, 0.19, -0.59)),
	part("TopStrap", METAL, Vector3.new(0.13, 0.06, 0.4), Vector3.new(0, 0.315, -0.11)),
	part("FrameRear", METAL, Vector3.new(0.18, 0.36, 0.2), Vector3.new(0, 0.155, 0.14)),
	part("FrameLower", METAL, Vector3.new(0.14, 0.12, 0.52), Vector3.new(0, -0.03, -0.12)),
	part("Grip", WOOD, Vector3.new(0.17, 0.34, 0.24), Vector3.new(0, -0.12, 0.19), -22),
	part("GripButt", WOOD, Vector3.new(0.19, 0.26, 0.25), Vector3.new(0, -0.35, 0.265), -6),
	part("Hammer", DARK, Vector3.new(0.06, 0.16, 0.06), Vector3.new(0, 0.26, 0.27), 30),
	part("Trigger", DARK, Vector3.new(0.05, 0.12, 0.05), Vector3.new(0, -0.14, -0.06)),
	part("TriggerGuard", METAL, Vector3.new(0.07, 0.04, 0.3), Vector3.new(0, -0.2, -0.08)),
	part("FrontSight", DARK, Vector3.new(0.05, 0.1, 0.12), Vector3.new(0, 0.38, -0.8)),
	part("RearSightLeft", DARK, Vector3.new(0.05, 0.1, 0.07), Vector3.new(-0.06, 0.38, 0.17)),
	part("RearSightRight", DARK, Vector3.new(0.05, 0.1, 0.07), Vector3.new(0.06, 0.38, 0.17)),
}
local cylinder = WeaponPartModule.createPrism({
	Name = "Cylinder",
	Color = DARK,
	Sides = CYLINDER_SIDES,
	Apothem = 0.155,
	Length = 0.3,
	Center = CYLINDER_CENTER,
})
table.move(cylinder, 1, #cylinder, #parts + 1, parts)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.24, -0.9),
	Parts = parts,
	CylinderPartNames = table.freeze({ "Cylinder1", "Cylinder2", "Cylinder3" }),
	CylinderCenter = CYLINDER_CENTER,
	-- Uma bala do tambor, que também é uma face dele: depois do giro o desenho é o mesmo
	CylinderStep = math.pi * 2 / CYLINDER_SIDES,
	-- Embaixo e à esquerda, para o tambor sair inteiro da armação
	CylinderHinge = Vector3.new(-0.09, -0.04, 0),
})
