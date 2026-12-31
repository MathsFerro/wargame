--!strict
-- Peças da M14: coronha inteiriça de madeira, cano longo com quebra-chama, carregador curto e reto,
-- alça de abertura perto do olho e massa entre duas abas.
-- Receita completa em docs/3d/models/m14/README.md

local IronSightModule = require(script.Parent.IronSightModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal
local WOOD = WeaponPartModule.Wood

-- Altura da linha de mira: o centro do aro e a ponta da massa
local SIGHT_HEIGHT = 0.37
local FRONT_SIGHT_Z = -1.84
local FRONT_BASE_TOP = 0.28

local parts: { WeaponPartModule.PartSpec } = {
	part("Receiver", METAL, Vector3.new(0.19, 0.16, 0.62), Vector3.new(0, 0.19, -0.2)),
	part("Forestock", WOOD, Vector3.new(0.22, 0.19, 1.36), Vector3.new(0, 0.045, -0.6)),
	part("Handguard", DARK, Vector3.new(0.17, 0.09, 0.8), Vector3.new(0, 0.18, -0.9)),
	part("Grip", WOOD, Vector3.new(0.17, 0.24, 0.36), Vector3.new(0, -0.045, 0.2), -28),
	part("Stock", WOOD, Vector3.new(0.18, 0.27, 0.66), Vector3.new(0, -0.05, 0.62), 7),
	part("ButtPlate", DARK, Vector3.new(0.19, 0.34, 0.05), Vector3.new(0, -0.08, 0.955)),
	part("Magazine", DARK, Vector3.new(0.15, 0.32, 0.24), Vector3.new(0, -0.18, -0.3)),
	part("TriggerGuard", DARK, Vector3.new(0.08, 0.05, 0.24), Vector3.new(0, -0.1, -0.05)),
	part("Barrel", METAL, Vector3.new(0.1, 0.1, 0.9), Vector3.new(0, 0.16, -1.5)),
	part("GasCylinder", DARK, Vector3.new(0.1, 0.09, 0.36), Vector3.new(0, 0.07, -1.44)),
	part("FlashHider", DARK, Vector3.new(0.13, 0.13, 0.22), Vector3.new(0, 0.16, -1.96)),
	part("RearSightBase", METAL, Vector3.new(0.17, 0.05, 0.13), Vector3.new(0, 0.28, 0.03)),
	part("FrontSightBase", DARK, Vector3.new(0.15, 0.08, 0.1), Vector3.new(0, 0.24, FRONT_SIGHT_Z)),
}
IronSightModule.addAperture(parts, Vector3.new(0, SIGHT_HEIGHT, 0.03), 0.058, 0.078)
IronSightModule.addGuardedPost(parts, {
	Tip = Vector3.new(0, SIGHT_HEIGHT, FRONT_SIGHT_Z),
	BaseTop = FRONT_BASE_TOP,
	PostWidth = 0.026,
	EarSpread = 0.058,
	EarRise = 0.04,
	EarRoll = 14,
})

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.16, -2.07),
	Parts = parts,
})
