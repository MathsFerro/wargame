--!strict
-- Peças da Revólver .357. O corpo é a malha low poly "Revolver/Body", com o tambor em "Revolver/Cylinder" (modelo em
-- tools/models/models/Revolver.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- a alça e a massa, que a mira usa.

local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

local CYLINDER = "Cylinder"
local CYLINDER_SIDES = 6
-- Eixo do tambor: a malha dele fica centrada aqui
local CYLINDER_CENTER = Vector3.new(0, 0.15, -0.11)

local gripOffset = CFrame.new(0, -0.12, 0.19) * CFrame.Angles(math.rad(-22), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("Revolver/Body"),
	ItemMeshModule.spec("Revolver/Cylinder", { Name = CYLINDER }),
	part("FrontSight", DARK, Vector3.new(0.05, 0.1, 0.12), Vector3.new(0, 0.38, -0.8)),
	part("RearSightLeft", DARK, Vector3.new(0.05, 0.1, 0.07), Vector3.new(-0.06, 0.38, 0.17)),
	part("RearSightRight", DARK, Vector3.new(0.05, 0.1, 0.07), Vector3.new(0.06, 0.38, 0.17)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.24, -0.9),
	Parts = parts,
	CylinderPartNames = table.freeze({ CYLINDER }),
	CylinderCenter = CYLINDER_CENTER,
	-- Uma bala do tambor, que também é uma face dele: depois do giro o desenho é o mesmo
	CylinderStep = math.pi * 2 / CYLINDER_SIDES,
	-- Embaixo e à esquerda, para o tambor sair inteiro da armação
	CylinderHinge = Vector3.new(-0.09, -0.04, 0),
})
