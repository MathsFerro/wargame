--!strict
-- Peças da VSS. O corpo é a malha low poly "VSS/Body", com a ocular da luneta em "VSS/ScopeEyepiece" (modelo em
-- tools/models/models/VSS.js); em Part fica só o ponto de pega, por onde a mão
-- segura: a mira é a luneta.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

-- A ponta de trás da luneta, que a mira leva ao centro da tela
local EYEPIECE = "ScopeEyepiece"

local gripOffset = CFrame.new(0, -0.08, 0.2) * CFrame.Angles(math.rad(-12), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("VSS/Body"),
	ItemMeshModule.spec("VSS/ScopeEyepiece", { Name = EYEPIECE }),
}

return table.freeze({
	EyepiecePartName = EYEPIECE,
	MuzzlePoint = Vector3.new(0, 0.14, -1.545),
	Parts = parts,
})
