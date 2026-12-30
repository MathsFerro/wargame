--!strict
-- Peças da M249: caixa de munição sob a arma, cano longo e tubo de gás, só com os dois metais.
-- Receita completa em docs/3d/models/m249/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local model: WeaponPartModule.Model = {
	MuzzlePoint = Vector3.new(0, 0.15, -2.3),
	Parts = {
		part("Receiver", METAL, Vector3.new(0.26, 0.28, 0.9), Vector3.new(0, 0.13, -0.17)),
		part("Grip", DARK, Vector3.new(0.2, 0.4, 0.22), Vector3.new(0, -0.14, 0.14), -20),
		part("TriggerGuard", METAL, Vector3.new(0.08, 0.05, 0.26), Vector3.new(0, -0.14, -0.07)),
		part("AmmoBox", DARK, Vector3.new(0.34, 0.4, 0.38), Vector3.new(0, -0.2, -0.36)),
		part("FeedCover", DARK, Vector3.new(0.2, 0.08, 0.44), Vector3.new(0, 0.3, -0.24)),
		part("StockNeck", METAL, Vector3.new(0.16, 0.14, 0.28), Vector3.new(0, 0.1, 0.41)),
		part("Stock", DARK, Vector3.new(0.2, 0.3, 0.42), Vector3.new(0, 0.02, 0.74)),
		part("Handguard", DARK, Vector3.new(0.3, 0.22, 0.56), Vector3.new(0, 0.07, -0.9)),
		part("GasTube", DARK, Vector3.new(0.08, 0.08, 0.6), Vector3.new(0, 0.06, -1.45)),
		part("Barrel", METAL, Vector3.new(0.11, 0.11, 1.06), Vector3.new(0, 0.15, -1.6)),
		part("Muzzle", DARK, Vector3.new(0.15, 0.15, 0.2), Vector3.new(0, 0.15, -2.2)),
		part("FrontSight", DARK, Vector3.new(0.06, 0.28, 0.08), Vector3.new(0, 0.3, -1.9)),
		part("RearSightBase", METAL, Vector3.new(0.18, 0.08, 0.12), Vector3.new(0, 0.3, 0.06)),
		part("RearSightLeft", DARK, Vector3.new(0.05, 0.1, 0.08), Vector3.new(-0.06, 0.39, 0.06)),
		part("RearSightRight", DARK, Vector3.new(0.05, 0.1, 0.08), Vector3.new(0.06, 0.39, 0.06)),
	},
}

return table.freeze(model)
