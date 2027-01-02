--!strict
-- Peças da FAMAS. O corpo é a malha low poly "FAMAS/Body", que inclui a alça de transporte e as
-- bases das miras (modelo em tools/models/models/FAMAS.js); em Part ficam o ponto de pega,
-- por onde a mão segura, e as miras de ferro: a abertura e a massa protegida.

local IronSightModule = require(script.Parent.IronSightModule)
local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

-- Altura da linha de mira: o centro do aro e a ponta da massa. A folga até o topo da alça de
-- transporte a deixa abaixo do alvo na tela
local SIGHT_HEIGHT = 0.58
local REAR_SIGHT_Z = 0.2
local FRONT_SIGHT_Z = -0.66
-- Topo da base da massa, que faz parte da malha
local FRONT_BASE_TOP = 0.5

local gripOffset = CFrame.new(0, -0.15, 0.12) * CFrame.Angles(math.rad(-15), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("FAMAS/Body"),
}
IronSightModule.addAperture(parts, Vector3.new(0, SIGHT_HEIGHT, REAR_SIGHT_Z), 0.05, 0.068)
IronSightModule.addGuardedPost(parts, {
	Tip = Vector3.new(0, SIGHT_HEIGHT, FRONT_SIGHT_Z),
	BaseTop = FRONT_BASE_TOP,
	PostWidth = 0.018,
	EarSpread = 0.05,
	EarRise = 0.03,
	EarRoll = 0,
})

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.12, -1.13),
	Parts = parts,
})
