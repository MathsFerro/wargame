--!strict
-- Peças da Mauser C96: cano fino e comprido, carregador fixo em caixa à frente do gatilho e cabo
-- de "vassoura" de madeira. O clipe da recarga fica escondido dentro da caixa.
-- Receita completa em docs/3d/models/mauserc96/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local WOOD = WeaponPartModule.Wood
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local BOLT = "Bolt"
local CLIP = "Clip"

local clip = part(CLIP, METAL, Vector3.new(0.07, 0.2, 0.16), Vector3.new(0, -0.02, -0.3))
clip.IsViewModelOnly = true

local parts: { WeaponPartModule.PartSpec } = {
	part("Barrel", METAL, Vector3.new(0.1, 0.1, 0.58), Vector3.new(0, 0.2, -0.66)),
	part("BarrelExtension", METAL, Vector3.new(0.16, 0.16, 0.62), Vector3.new(0, 0.2, -0.11)),
	part("Frame", DARK, Vector3.new(0.18, 0.18, 0.54), Vector3.new(0, 0.05, -0.02)),
	part("MagazineBox", DARK, Vector3.new(0.17, 0.36, 0.24), Vector3.new(0, -0.05, -0.3)),
	part(BOLT, DARK, Vector3.new(0.1, 0.09, 0.34), Vector3.new(0, 0.215, 0.11)),
	part("Hammer", DARK, Vector3.new(0.07, 0.13, 0.06), Vector3.new(0, 0.12, 0.27), 20),
	part("Grip", WOOD, Vector3.new(0.16, 0.44, 0.19), Vector3.new(0, -0.23, 0.15), -14),
	part("GripButt", WOOD, Vector3.new(0.2, 0.13, 0.25), Vector3.new(0, -0.45, 0.21), -14),
	part("Trigger", METAL, Vector3.new(0.05, 0.11, 0.05), Vector3.new(0, -0.08, -0.05)),
	part("TriggerGuard", DARK, Vector3.new(0.07, 0.04, 0.24), Vector3.new(0, -0.15, -0.08)),
	part("RearSightBase", METAL, Vector3.new(0.14, 0.05, 0.08), Vector3.new(0, 0.295, 0.06)),
	part("FrontSight", DARK, Vector3.new(0.045, 0.14, 0.06), Vector3.new(0, 0.3, -0.9)),
	part("RearSightLeft", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(-0.06, 0.33, 0.06)),
	part("RearSightRight", DARK, Vector3.new(0.045, 0.08, 0.06), Vector3.new(0.06, 0.33, 0.06)),
	clip,
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.2, -0.95),
	Parts = parts,
	BoltPartNames = table.freeze({ BOLT }),
	ClipPartName = CLIP,
})
