--!strict
-- Peças da Minigun: seis canos em feixe que giram juntos, caixa do motor, caixa de munição embaixo
-- e alça de transporte em cima, só com os dois metais e sem mira. Receita completa em
-- docs/3d/models/minigun/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

local BARREL_COUNT = 6
local BARREL_RADIUS = 0.14 -- do eixo do feixe até o centro de cada cano
local BARREL_THICKNESS = 0.1
local BARREL_LENGTH = 1.25
local MUZZLE_Z = -2.05

-- Ponto do eixo (paralelo ao Z) em volta do qual os canos giram
local BARREL_CENTER = Vector3.new(0, 0.12, 0)
-- Na Tool, as outras peças que giram ficam presas a esta: girar uma só leva o feixe inteiro
local SPIN_ROOT_NAME = "Barrel1"

local parts: { WeaponPartModule.PartSpec } = {
	part("Receiver", METAL, Vector3.new(0.34, 0.36, 0.7), Vector3.new(0, 0.12, -0.2)),
	part("BarrelHousing", DARK, Vector3.new(0.42, 0.42, 0.3), Vector3.new(0, 0.12, -0.68)),
	part("Motor", DARK, Vector3.new(0.28, 0.3, 0.36), Vector3.new(0, 0.12, 0.32)),
	part("BackPlate", METAL, Vector3.new(0.32, 0.36, 0.07), Vector3.new(0, 0.12, 0.515)),
	part("Grip", DARK, Vector3.new(0.18, 0.42, 0.2), Vector3.new(0, -0.22, 0.17), -20),
	part("AmmoBox", DARK, Vector3.new(0.36, 0.42, 0.46), Vector3.new(0, -0.26, -0.36)),
	part("CarryHandlePost", METAL, Vector3.new(0.1, 0.22, 0.14), Vector3.new(0, 0.39, -0.42)),
	part("CarryHandle", DARK, Vector3.new(0.12, 0.1, 0.62), Vector3.new(0, 0.53, -0.24)),
}

local spinningPartNames: { string } = {}

local function addSpinning(spec: WeaponPartModule.PartSpec)
	if spec.Name ~= SPIN_ROOT_NAME then
		spec.AttachedTo = SPIN_ROOT_NAME
	end
	table.insert(parts, spec)
	table.insert(spinningPartNames, spec.Name)
end

for index = 1, BARREL_COUNT do
	local angle = math.pi * 2 / BARREL_COUNT * (index - 1)
	local position = BARREL_CENTER
		+ Vector3.new(math.sin(angle), math.cos(angle), 0) * BARREL_RADIUS
		+ Vector3.zAxis * (MUZZLE_Z + BARREL_LENGTH / 2)
	addSpinning(part(
		`Barrel{index}`,
		-- Tons alternados, para o giro aparecer
		if index % 2 == 0 then DARK else METAL,
		Vector3.new(BARREL_THICKNESS, BARREL_THICKNESS, BARREL_LENGTH),
		position
	))
end
addSpinning(
	part("BarrelClamp", DARK, Vector3.new(0.36, 0.36, 0.09), BARREL_CENTER + Vector3.zAxis * -1.8)
)

return table.freeze({
	MuzzlePoint = BARREL_CENTER + Vector3.zAxis * MUZZLE_Z,
	BarrelCenter = BARREL_CENTER,
	SpinningPartNames = spinningPartNames,
	SpinRootName = SPIN_ROOT_NAME,
	Parts = parts,
})
