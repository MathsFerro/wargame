--!strict
-- Peças da Vector: caixa inferior alta e inclinada, carregador reto à frente do gatilho, cano quase
-- sem sobra, coronha fina e uma janela pequena com um ponto vermelho, só com os dois metais.
-- Receita completa em docs/3d/models/vector/README.md

local HolographicSightModule = require(script.Parent.HolographicSightModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

-- Centro da janela, por onde passa a linha de mira
local SIGHT_CENTER = Vector3.new(0, 0.32, -0.12)
local DOT_SIZE = 0.01

local parts: { WeaponPartModule.PartSpec } = {
	part("Receiver", METAL, Vector3.new(0.2, 0.17, 0.98), Vector3.new(0, 0.13, -0.16)),
	part("LowerBody", DARK, Vector3.new(0.19, 0.42, 0.34), Vector3.new(0, -0.09, -0.4), -18),
	part("MagazineWell", METAL, Vector3.new(0.16, 0.12, 0.21), Vector3.new(0, -0.3, -0.3)),
	part("Magazine", DARK, Vector3.new(0.12, 0.36, 0.15), Vector3.new(0, -0.38, -0.3)),
	part("Grip", DARK, Vector3.new(0.19, 0.36, 0.2), Vector3.new(0, -0.13, 0.13), -15),
	part("TriggerGuard", METAL, Vector3.new(0.08, 0.05, 0.3), Vector3.new(0, -0.14, -0.08)),
	part("Barrel", DARK, Vector3.new(0.1, 0.1, 0.13), Vector3.new(0, 0.1, -0.685)),
	part("StockHinge", DARK, Vector3.new(0.16, 0.15, 0.12), Vector3.new(0, 0.125, 0.37)),
	part("StockTube", METAL, Vector3.new(0.1, 0.08, 0.6), Vector3.new(0, 0.12, 0.71)),
	part("StockStrut", METAL, Vector3.new(0.09, 0.07, 0.6), Vector3.new(0, -0.01, 0.72), 18),
	part("ButtPad", DARK, Vector3.new(0.14, 0.32, 0.06), Vector3.new(0, 0, 1.02)),
	part("OpticBase", DARK, Vector3.new(0.17, 0.05, 0.2), Vector3.new(0, 0.235, -0.12)),
	part("OpticLeft", DARK, Vector3.new(0.016, 0.14, 0.07), SIGHT_CENTER - Vector3.xAxis * 0.07),
	part("OpticRight", DARK, Vector3.new(0.016, 0.14, 0.07), SIGHT_CENTER + Vector3.xAxis * 0.07),
	part("OpticTop", DARK, Vector3.new(0.16, 0.014, 0.07), SIGHT_CENTER + Vector3.yAxis * 0.067),
}
HolographicSightModule.addDot(parts, SIGHT_CENTER, DOT_SIZE)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.1, -0.75),
	Parts = parts,
})
