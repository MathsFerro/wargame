--!strict
-- Peças da VSS: silenciador grosso no cano inteiro, luneta pequena e coronha vazada de madeira.
-- Receita completa em docs/3d/models/vss/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal
local WOOD = WeaponPartModule.Wood

-- A ponta de trás da luneta, que a mira leva ao centro da tela
local EYEPIECE = "ScopeEyepiece"

local parts: { WeaponPartModule.PartSpec } = {
	part("Receiver", METAL, Vector3.new(0.2, 0.26, 0.6), Vector3.new(0, 0.11, -0.1)),
	part("Handguard", DARK, Vector3.new(0.22, 0.21, 0.3), Vector3.new(0, 0.12, -0.53)),
	part("Magazine", DARK, Vector3.new(0.15, 0.28, 0.24), Vector3.new(0, -0.12, -0.28), 8),
	part("TriggerGuard", DARK, Vector3.new(0.08, 0.05, 0.22), Vector3.new(0, -0.1, -0.03)),
	part("Grip", WOOD, Vector3.new(0.18, 0.4, 0.17), Vector3.new(0, -0.08, 0.2), -12),
	part("StockTop", WOOD, Vector3.new(0.17, 0.12, 0.74), Vector3.new(0, 0.06, 0.58), 4),
	part("StockBottom", WOOD, Vector3.new(0.17, 0.1, 0.72), Vector3.new(0, -0.26, 0.6)),
	part("StockButt", WOOD, Vector3.new(0.18, 0.42, 0.13), Vector3.new(0, -0.1, 0.945)),
	part("ScopeMount", DARK, Vector3.new(0.08, 0.14, 0.3), Vector3.new(0, 0.29, -0.12)),
	part("ScopeTube", METAL, Vector3.new(0.13, 0.13, 0.5), Vector3.new(0, 0.4, -0.13)),
	part("ScopeObjective", DARK, Vector3.new(0.17, 0.17, 0.2), Vector3.new(0, 0.4, -0.45)),
	part(EYEPIECE, DARK, Vector3.new(0.17, 0.17, 0.26), Vector3.new(0, 0.4, 0.24)),
}
local suppressor = WeaponPartModule.createPrism({
	Name = "Suppressor",
	Color = METAL,
	Sides = 6,
	Apothem = 0.095,
	Length = 0.9,
	Center = Vector3.new(0, 0.14, -1.095),
})
table.move(suppressor, 1, #suppressor, #parts + 1, parts)

return table.freeze({
	EyepiecePartName = EYEPIECE,
	MuzzlePoint = Vector3.new(0, 0.14, -1.545),
	Parts = parts,
})
