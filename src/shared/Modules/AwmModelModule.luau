--!strict
-- Peças da AWM. O corpo é a malha low poly "AWM/Body", com a ocular da luneta em "AWM/ScopeEyepiece" (modelo em
-- tools/models/models/AWM.js); em Part fica só o ponto de pega, por onde a mão
-- segura: a mira é a luneta.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

-- A ponta de trás da luneta, que a mira leva ao centro da tela
local EYEPIECE = "ScopeEyepiece"

local gripOffset = CFrame.new(0, -0.13, 0.15) * CFrame.Angles(math.rad(-20), 0, 0)

local model: WeaponPartModule.Model = {
	MuzzlePoint = Vector3.new(0, 0.14, -1.96),
	Parts = {
		ItemMeshModule.grip("Grip", gripOffset),
		ItemMeshModule.spec("AWM/Body"),
		ItemMeshModule.spec("AWM/ScopeEyepiece", { Name = EYEPIECE }),
	},
}

return table.freeze({
	EyepiecePartName = EYEPIECE,
	MuzzlePoint = model.MuzzlePoint,
	Parts = model.Parts,
})
