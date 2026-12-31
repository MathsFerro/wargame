--!strict
-- Peças da FAMAS: carregador atrás do punho, alça de transporte alta e comprida, com a abertura e
-- a massa em cima dela, só com os dois metais. Receita completa em docs/3d/models/famas/README.md

local IronSightModule = require(script.Parent.IronSightModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

-- Altura da linha de mira: o centro do aro e a ponta da massa. A folga até o topo da alça de
-- transporte a deixa abaixo do alvo na tela
local SIGHT_HEIGHT = 0.58
local HANDLE_TOP = 0.46
local REAR_SIGHT_Z = 0.2
local FRONT_SIGHT_Z = -0.66
local FRONT_BASE_TOP = 0.5

local function sightBase(name: string, width: number, top: number, z: number)
	local height = top - HANDLE_TOP

	return part(name, DARK, Vector3.new(width, height, 0.1), Vector3.new(0, top - height / 2, z))
end

local parts: { WeaponPartModule.PartSpec } = {
	part("Receiver", METAL, Vector3.new(0.22, 0.18, 1), Vector3.new(0, 0.12, -0.25)),
	part("Handguard", DARK, Vector3.new(0.2, 0.09, 0.62), Vector3.new(0, 0, -0.42)),
	part("Stock", METAL, Vector3.new(0.21, 0.26, 0.62), Vector3.new(0, 0.1, 0.55)),
	part("StockButt", METAL, Vector3.new(0.24, 0.38, 0.28), Vector3.new(0, 0.07, 0.99)),
	part("ButtPad", DARK, Vector3.new(0.22, 0.36, 0.05), Vector3.new(0, 0.07, 1.145)),
	part("Magazine", DARK, Vector3.new(0.15, 0.44, 0.24), Vector3.new(0, -0.2, 0.52), 3),
	part("Grip", DARK, Vector3.new(0.2, 0.4, 0.2), Vector3.new(0, -0.15, 0.12), -15),
	part("TriggerGuard", DARK, Vector3.new(0.08, 0.05, 0.28), Vector3.new(0, -0.11, -0.08)),
	part("HandleRear", METAL, Vector3.new(0.13, 0.26, 0.13), Vector3.new(0, 0.29, 0.19)),
	part("HandleFront", METAL, Vector3.new(0.13, 0.26, 0.13), Vector3.new(0, 0.29, -0.68)),
	part("HandleTop", METAL, Vector3.new(0.14, 0.08, 1), Vector3.new(0, HANDLE_TOP - 0.04, -0.245)),
	part("Barrel", DARK, Vector3.new(0.1, 0.1, 0.3), Vector3.new(0, 0.12, -0.88)),
	part("Muzzle", METAL, Vector3.new(0.14, 0.14, 0.14), Vector3.new(0, 0.12, -1.06)),
	sightBase("RearSightBase", 0.1, 0.52, REAR_SIGHT_Z),
	sightBase("FrontSightBase", 0.13, FRONT_BASE_TOP, FRONT_SIGHT_Z),
}
IronSightModule.addAperture(parts, Vector3.new(0, SIGHT_HEIGHT, REAR_SIGHT_Z), 0.05, 0.068)
IronSightModule.addGuardedPost(parts, {
	Tip = Vector3.new(0, SIGHT_HEIGHT, FRONT_SIGHT_Z),
	BaseTop = FRONT_BASE_TOP,
	PostWidth = 0.018,
	EarSpread = 0.05,
	EarRise = 0.03,
	EarRoll = 0,
})

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.12, -1.13),
	Parts = parts,
})
