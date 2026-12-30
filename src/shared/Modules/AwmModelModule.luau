--!strict
-- Peças da AWM: cano longo com freio de boca, coronha cheia e luneta, só com os dois metais.
-- Receita completa em docs/3d/models/awm/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

-- A ponta de trás da luneta, que a mira leva ao centro da tela
local EYEPIECE = "ScopeEyepiece"

local model: WeaponPartModule.Model = {
	MuzzlePoint = Vector3.new(0, 0.14, -1.96),
	Parts = {
		part("Receiver", METAL, Vector3.new(0.22, 0.22, 0.7), Vector3.new(0, 0.12, -0.12)),
		part("Grip", DARK, Vector3.new(0.2, 0.4, 0.22), Vector3.new(0, -0.13, 0.15), -20),
		part("TriggerGuard", DARK, Vector3.new(0.08, 0.05, 0.24), Vector3.new(0, -0.12, -0.05)),
		part("Magazine", DARK, Vector3.new(0.16, 0.24, 0.22), Vector3.new(0, -0.1, -0.3)),
		part("Stock", METAL, Vector3.new(0.2, 0.2, 0.55), Vector3.new(0, 0.1, 0.5)),
		part("CheekRest", DARK, Vector3.new(0.16, 0.08, 0.34), Vector3.new(0, 0.22, 0.52)),
		part("StockButt", DARK, Vector3.new(0.2, 0.38, 0.12), Vector3.new(0, 0.04, 0.82)),
		part("Handguard", DARK, Vector3.new(0.24, 0.18, 0.6), Vector3.new(0, 0.09, -0.77)),
		part("Barrel", METAL, Vector3.new(0.1, 0.1, 0.75), Vector3.new(0, 0.14, -1.44)),
		part("MuzzleBrake", DARK, Vector3.new(0.14, 0.14, 0.16), Vector3.new(0, 0.14, -1.88)),
		part("ScopeMountRear", DARK, Vector3.new(0.08, 0.12, 0.1), Vector3.new(0, 0.28, 0)),
		part("ScopeMountFront", DARK, Vector3.new(0.08, 0.12, 0.1), Vector3.new(0, 0.28, -0.34)),
		part("ScopeTube", METAL, Vector3.new(0.14, 0.14, 0.62), Vector3.new(0, 0.4, -0.17)),
		part("ScopeObjective", DARK, Vector3.new(0.22, 0.22, 0.22), Vector3.new(0, 0.4, -0.57)),
		part(EYEPIECE, DARK, Vector3.new(0.19, 0.19, 0.16), Vector3.new(0, 0.4, 0.2)),
	},
}

return table.freeze({
	EyepiecePartName = EYEPIECE,
	MuzzlePoint = model.MuzzlePoint,
	Parts = model.Parts,
})
