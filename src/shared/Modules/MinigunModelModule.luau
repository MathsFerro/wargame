--!strict
-- Peças da Minigun. O corpo é a malha low poly "Minigun/Body", com o feixe de canos em "Minigun/Barrels" (modelo em
-- tools/models/models/Minigun.js); em Part fica só o ponto de pega, por onde a mão
-- segura. Ela não tem mira.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local MUZZLE_Z = -2.05
-- Ponto do eixo (paralelo ao Z) em volta do qual os canos giram: a malha do feixe é centrada nele
local BARREL_CENTER = Vector3.new(0, 0.12, 0)
-- O feixe inteiro é uma peça só, com os canos em tons alternados para o giro aparecer
local BARRELS = "Barrels"

local gripOffset = CFrame.new(0, -0.22, 0.17) * CFrame.Angles(math.rad(-20), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("Minigun/Body"),
	ItemMeshModule.spec("Minigun/Barrels", { Name = BARRELS }),
}

return table.freeze({
	MuzzlePoint = BARREL_CENTER + Vector3.zAxis * MUZZLE_Z,
	BarrelCenter = BARREL_CENTER,
	SpinningPartNames = table.freeze({ BARRELS }),
	SpinRootName = BARRELS,
	Parts = parts,
})
