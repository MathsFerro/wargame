--!strict
-- Peças da Vector. O corpo é a malha low poly "Vector/Body", que inclui a janela do ponto
-- vermelho (modelo em tools/models/models/Vector.js); em Part ficam o ponto de pega, por
-- onde a mão segura, e o ponto vermelho, que a mira leva ao centro da tela.

local HolographicSightModule = require(script.Parent.HolographicSightModule)
local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

-- Centro da janela, por onde passa a linha de mira
local SIGHT_CENTER = Vector3.new(0, 0.32, -0.12)
local DOT_SIZE = 0.01

local gripOffset = CFrame.new(0, -0.13, 0.13) * CFrame.Angles(math.rad(-15), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("Vector/Body"),
}
HolographicSightModule.addDot(parts, SIGHT_CENTER, DOT_SIZE)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.1, -0.75),
	Parts = parts,
})
