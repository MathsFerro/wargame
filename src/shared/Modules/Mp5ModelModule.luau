--!strict
-- Peças da MP5: caixa curta, carregador curvo e cano quase sem sobra, só com os dois metais.
-- Receita completa em docs/3d/models/mp5/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local model: WeaponPartModule.Model = {
	MuzzlePoint = Vector3.new(0, 0.13, -1.14),
	Parts = {
		part("Receiver", METAL, Vector3.new(0.22, 0.24, 0.72), Vector3.new(0, 0.13, -0.14)),
		part("Grip", DARK, Vector3.new(0.2, 0.4, 0.22), Vector3.new(0, -0.13, 0.13), -20),
		part("TriggerGuard", DARK, Vector3.new(0.08, 0.05, 0.24), Vector3.new(0, -0.12, -0.07)),
		part("MagazineTop", DARK, Vector3.new(0.15, 0.3, 0.18), Vector3.new(0, -0.11, -0.34), 8),
		part(
			"MagazineBottom",
			DARK,
			Vector3.new(0.14, 0.28, 0.18),
			Vector3.new(0, -0.36, -0.405),
			22
		),
		part("StockRail", DARK, Vector3.new(0.14, 0.08, 0.5), Vector3.new(0, 0.14, 0.47)),
		part("Stock", METAL, Vector3.new(0.18, 0.34, 0.12), Vector3.new(0, 0.07, 0.76)),
		part("Handguard", DARK, Vector3.new(0.26, 0.22, 0.44), Vector3.new(0, 0.11, -0.72)),
		part("CockingTube", METAL, Vector3.new(0.12, 0.12, 0.56), Vector3.new(0, 0.25, -0.78)),
		part("Barrel", METAL, Vector3.new(0.1, 0.1, 0.22), Vector3.new(0, 0.13, -1.03)),
		part("FrontSight", DARK, Vector3.new(0.05, 0.12, 0.06), Vector3.new(0, 0.36, -1)),
		part("RearSightBase", METAL, Vector3.new(0.18, 0.08, 0.12), Vector3.new(0, 0.28, 0.12)),
		part("RearSightLeft", DARK, Vector3.new(0.05, 0.1, 0.08), Vector3.new(-0.06, 0.37, 0.12)),
		part("RearSightRight", DARK, Vector3.new(0.05, 0.1, 0.08), Vector3.new(0.06, 0.37, 0.12)),
	},
}

return table.freeze(model)
