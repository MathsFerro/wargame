--!strict
-- Peças da AA-12. O corpo é a malha low poly "AA12/Body", que inclui as torres das miras (modelo
-- em tools/models/models/AA12.js); em Part ficam o ponto de pega, por onde a mão segura, e
-- as miras de ferro: os dois postes da alça e a massa protegida.

local IronSightModule = require(script.Parent.IronSightModule)
local ItemMeshModule = require(script.Parent.ItemMeshModule)
local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local DARK = WeaponPartModule.DarkMetal

-- Altura da linha de mira: a ponta da massa e o topo dos postes da alça
local SIGHT_HEIGHT = 0.52
local REAR_SIGHT_Z = 0.1
local FRONT_SIGHT_Z = -1.08
-- Topo das torres, que fazem parte da malha
local TOWER_TOP = 0.43

-- side é -1 no poste esquerdo e 1 no direito
local function rearPost(name: string, side: number): WeaponPartModule.PartSpec
	local position = Vector3.new(side * 0.066, SIGHT_HEIGHT - 0.05, REAR_SIGHT_Z)

	return part(name, DARK, Vector3.new(0.036, 0.1, 0.08), position)
end

local gripOffset = CFrame.new(0, -0.17, 0.15) * CFrame.Angles(math.rad(-20), 0, 0)

local parts: { WeaponPartModule.PartSpec } = {
	ItemMeshModule.grip("Grip", gripOffset),
	ItemMeshModule.spec("AA12/Body"),
	rearPost("RearSightLeft", -1),
	rearPost("RearSightRight", 1),
}
IronSightModule.addGuardedPost(parts, {
	Tip = Vector3.new(0, SIGHT_HEIGHT, FRONT_SIGHT_Z),
	BaseTop = TOWER_TOP,
	PostWidth = 0.028,
	EarSpread = 0.06,
	EarRise = 0.035,
	EarRoll = 0,
})

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.17, -1.65),
	Parts = parts,
})
