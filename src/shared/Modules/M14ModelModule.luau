--!strict
-- Peças da M14. O corpo é a malha low poly "M14/Body" (modelo em tools/models/models/M14.js); em
-- Part ficam o ponto de pega, por onde a mão segura, e as miras de ferro: a alça de
-- abertura e a massa entre duas abas.

local IronSightModule = require(script.Parent.IronSightModule)
local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

-- Altura da linha de mira: o centro do aro e a ponta da massa
local SIGHT_HEIGHT = 0.37
local FRONT_SIGHT_Z = -1.84
-- Topo da base da massa, que faz parte da malha
local FRONT_BASE_TOP = 0.28

local gripOffset = CFrame.new(0, -0.045, 0.2) * CFrame.Angles(math.rad(-28), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("M14/Body"),
}
IronSightModule.addAperture(parts, Vector3.new(0, SIGHT_HEIGHT, 0.03), 0.058, 0.078)
IronSightModule.addGuardedPost(parts, {
	Tip = Vector3.new(0, SIGHT_HEIGHT, FRONT_SIGHT_Z),
	BaseTop = FRONT_BASE_TOP,
	PostWidth = 0.026,
	EarSpread = 0.058,
	EarRise = 0.04,
	EarRoll = 14,
})

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.16, -2.07),
	Parts = parts,
})
