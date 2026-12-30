--!strict
-- Peças da M870: dois tubos (cano e carregador), bomba e coronha, sem carregador destacável, só
-- com os dois metais. Receita completa em docs/3d/models/m870/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local model: WeaponPartModule.Model = {
	MuzzlePoint = Vector3.new(0, 0.17, -2),
	Parts = {
		part("Receiver", METAL, Vector3.new(0.24, 0.3, 0.74), Vector3.new(0, 0.11, -0.14)),
		part("Grip", DARK, Vector3.new(0.2, 0.4, 0.22), Vector3.new(0, -0.13, 0.14), -20),
		part("TriggerGuard", METAL, Vector3.new(0.08, 0.05, 0.24), Vector3.new(0, -0.12, -0.07)),
		part("StockNeck", DARK, Vector3.new(0.18, 0.18, 0.36), Vector3.new(0, 0.07, 0.4), 8),
		part("Stock", DARK, Vector3.new(0.2, 0.3, 0.44), Vector3.new(0, 0, 0.76)),
		part("ButtPad", METAL, Vector3.new(0.22, 0.32, 0.06), Vector3.new(0, 0, 1)),
		part("Barrel", METAL, Vector3.new(0.12, 0.12, 1.5), Vector3.new(0, 0.17, -1.25)),
		part("MagazineTube", DARK, Vector3.new(0.1, 0.1, 1.16), Vector3.new(0, 0.04, -1.09)),
		part("BarrelClamp", DARK, Vector3.new(0.14, 0.24, 0.08), Vector3.new(0, 0.105, -1.63)),
		part("Pump", DARK, Vector3.new(0.24, 0.2, 0.44), Vector3.new(0, 0.03, -1)),
		part("FrontSight", DARK, Vector3.new(0.05, 0.19, 0.06), Vector3.new(0, 0.305, -1.9)),
		part("RearSightBase", METAL, Vector3.new(0.18, 0.06, 0.1), Vector3.new(0, 0.29, 0.1)),
		part("RearSightLeft", DARK, Vector3.new(0.05, 0.08, 0.08), Vector3.new(-0.06, 0.36, 0.1)),
		part("RearSightRight", DARK, Vector3.new(0.05, 0.08, 0.08), Vector3.new(0.06, 0.36, 0.1)),
	},
}

return table.freeze(model)
