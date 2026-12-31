--!strict
-- Peças da AA-12: caixa reta e robusta que segue até a soleira, carregador grande e miras em
-- torres altas, só com os dois metais. Receita completa em docs/3d/models/aa12/README.md

local IronSightModule = require(script.Parent.IronSightModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

-- Altura da linha de mira: a ponta da massa e o topo dos postes da alça
local SIGHT_HEIGHT = 0.52
local REAR_SIGHT_Z = 0.1
local FRONT_SIGHT_Z = -1.08
local TOWER_TOP = 0.43

-- side é -1 no poste esquerdo e 1 no direito
local function rearPost(name: string, side: number): WeaponPartModule.PartSpec
	local position = Vector3.new(side * 0.066, SIGHT_HEIGHT - 0.05, REAR_SIGHT_Z)

	return part(name, DARK, Vector3.new(0.036, 0.1, 0.08), position)
end

local parts: { WeaponPartModule.PartSpec } = {
	part("Receiver", METAL, Vector3.new(0.26, 0.29, 1.3), Vector3.new(0, 0.155, -0.5)),
	part("Handguard", DARK, Vector3.new(0.28, 0.15, 0.52), Vector3.new(0, 0.15, -0.78)),
	part("Stock", METAL, Vector3.new(0.24, 0.24, 0.76), Vector3.new(0, 0.175, 0.52)),
	part("StockBelly", METAL, Vector3.new(0.22, 0.17, 0.6), Vector3.new(0, 0.02, 0.62), 12),
	part("ButtPad", DARK, Vector3.new(0.25, 0.4, 0.07), Vector3.new(0, 0.1, 0.915)),
	part("Grip", DARK, Vector3.new(0.2, 0.42, 0.22), Vector3.new(0, -0.17, 0.15), -20),
	part("TriggerGuard", DARK, Vector3.new(0.08, 0.05, 0.3), Vector3.new(0, -0.12, -0.02)),
	part("Magazine", DARK, Vector3.new(0.22, 0.52, 0.3), Vector3.new(0, -0.2, -0.32), 2),
	part("MagazineBase", METAL, Vector3.new(0.24, 0.06, 0.32), Vector3.new(0, -0.48, -0.33), 2),
	part("Barrel", METAL, Vector3.new(0.12, 0.12, 0.55), Vector3.new(0, 0.17, -1.375)),
	part(
		"RearSightBase",
		DARK,
		Vector3.new(0.18, TOWER_TOP - 0.29, 0.1),
		Vector3.new(0, (TOWER_TOP + 0.29) / 2, REAR_SIGHT_Z)
	),
	rearPost("RearSightLeft", -1),
	rearPost("RearSightRight", 1),
	part(
		"FrontSightBase",
		DARK,
		Vector3.new(0.14, TOWER_TOP - 0.29, 0.1),
		Vector3.new(0, (TOWER_TOP + 0.29) / 2, FRONT_SIGHT_Z)
	),
}
IronSightModule.addGuardedPost(parts, {
	Tip = Vector3.new(0, SIGHT_HEIGHT, FRONT_SIGHT_Z),
	BaseTop = TOWER_TOP,
	PostWidth = 0.028,
	EarSpread = 0.06,
	EarRise = 0.035,
	EarRoll = 0,
})

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.17, -1.65),
	Parts = parts,
})
