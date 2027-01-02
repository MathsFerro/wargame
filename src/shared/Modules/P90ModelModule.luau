--!strict
-- Peças da P90. O corpo é a malha low poly "P90/Body", que inclui a janela óptica (modelo em
-- tools/models/models/P90.js); em Part ficam o ponto de pega, por onde a mão segura, e o
-- retículo vermelho da janela, que a mira leva ao centro da tela.

local HolographicSightModule = require(script.Parent.HolographicSightModule)
local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

-- Centro da janela, por onde passa a linha de mira: acima do carregador, que fica deitado entre
-- ela e o olho
local SIGHT_CENTER = Vector3.new(0, 0.43, -0.24)
local RETICLE_SCALE = 0.7

local gripOffset = CFrame.new(0, -0.1, 0.1) * CFrame.Angles(math.rad(-10), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("P90/Body"),
}
HolographicSightModule.addReticle(parts, SIGHT_CENTER, RETICLE_SCALE)

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.1, -0.625),
	Parts = parts,
})
