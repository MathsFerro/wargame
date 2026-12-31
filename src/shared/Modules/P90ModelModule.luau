--!strict
-- Peças da P90: corpo compacto com a coronha cheia, carregador deitado em cima da caixa, dois
-- apoios de mão vazados e uma janela baixa com anel e ponto vermelhos, só com os dois metais.
-- Receita completa em docs/3d/models/p90/README.md

local HolographicSightModule = require(script.Parent.HolographicSightModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

-- Centro da janela, por onde passa a linha de mira: acima do carregador, que fica deitado entre
-- ela e o olho
local SIGHT_CENTER = Vector3.new(0, 0.43, -0.24)
local RETICLE_SCALE = 0.7

local parts: { WeaponPartModule.PartSpec } = {
	part("Frame", METAL, Vector3.new(0.2, 0.17, 1), Vector3.new(0, 0.095, 0.05)),
	part("Magazine", DARK, Vector3.new(0.16, 0.09, 1), Vector3.new(0, 0.22, 0.07)),
	part("Stock", METAL, Vector3.new(0.22, 0.42, 0.56), Vector3.new(0, 0.03, 0.8)),
	part("ButtPad", DARK, Vector3.new(0.23, 0.44, 0.05), Vector3.new(0, 0.03, 1.1)),
	part("Grip", DARK, Vector3.new(0.19, 0.3, 0.19), Vector3.new(0, -0.1, 0.1), -10),
	part("GripBridge", METAL, Vector3.new(0.18, 0.09, 0.5), Vector3.new(0, -0.21, 0.34), -8),
	part("ForeGrip", METAL, Vector3.new(0.19, 0.24, 0.14), Vector3.new(0, -0.08, -0.32), 12),
	part("ForeGripBase", METAL, Vector3.new(0.18, 0.08, 0.3), Vector3.new(0, -0.22, -0.18)),
	part("Barrel", DARK, Vector3.new(0.1, 0.1, 0.22), Vector3.new(0, 0.1, -0.515)),
	part("OpticLegRear", METAL, Vector3.new(0.21, 0.26, 0.09), Vector3.new(0, 0.21, 0.02), -24),
	part("OpticLegFront", METAL, Vector3.new(0.21, 0.28, 0.12), Vector3.new(0, 0.2, -0.42)),
	part("OpticBase", DARK, Vector3.new(0.21, 0.05, 0.42), Vector3.new(0, 0.335, -0.25)),
	part("OpticLeft", DARK, Vector3.new(0.018, 0.14, 0.12), SIGHT_CENTER - Vector3.xAxis * 0.095),
	part("OpticRight", DARK, Vector3.new(0.018, 0.14, 0.12), SIGHT_CENTER + Vector3.xAxis * 0.095),
	part("OpticTop", DARK, Vector3.new(0.208, 0.018, 0.12), SIGHT_CENTER + Vector3.yAxis * 0.075),
}
HolographicSightModule.addReticle(parts, SIGHT_CENTER, RETICLE_SCALE)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.1, -0.625),
	Parts = parts,
})
