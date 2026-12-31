--!strict
-- Peças da Desert Eagle: ferrolho grande, cano grosso de topo chanfrado e punho largo, em metal
-- claro. O cano é fixo: só o ferrolho e a alça recuam.
-- Receita completa em docs/3d/models/deserteagle/README.md

local WeaponPartModule = require(script.Parent.WeaponPartModule)

local part = WeaponPartModule.create
local LIGHT = WeaponPartModule.LightMetal
local METAL = WeaponPartModule.Metal
local DARK = WeaponPartModule.DarkMetal

-- Bloco tombado a 45 graus entre a lateral e o topo do cano. side é -1 no esquerdo e 1 no direito
local function barrelChamfer(name: string, side: number): WeaponPartModule.PartSpec
	local offset = CFrame.new(side * 0.082, 0.252, -0.52)
		* CFrame.Angles(0, 0, math.rad(-45) * side)

	return { Name = name, Size = Vector3.new(0.085, 0.05, 0.8), Offset = offset, Color = LIGHT }
end

local parts: { WeaponPartModule.PartSpec } = {
	part("Slide", LIGHT, Vector3.new(0.3, 0.3, 0.52), Vector3.new(0, 0.18, 0.09)),
	part("BarrelBody", LIGHT, Vector3.new(0.26, 0.18, 0.8), Vector3.new(0, 0.15, -0.52)),
	part("BarrelTop", LIGHT, Vector3.new(0.14, 0.24, 0.8), Vector3.new(0, 0.18, -0.52)),
	barrelChamfer("BarrelChamferLeft", -1),
	barrelChamfer("BarrelChamferRight", 1),
	part("Frame", METAL, Vector3.new(0.27, 0.14, 1.06), Vector3.new(0, 0, -0.3)),
	part("Grip", DARK, Vector3.new(0.26, 0.54, 0.33), Vector3.new(0, -0.27, 0.13), -12),
	part("Hammer", DARK, Vector3.new(0.07, 0.14, 0.05), Vector3.new(0, 0.2, 0.34), 25),
	part("Trigger", DARK, Vector3.new(0.05, 0.13, 0.05), Vector3.new(0, -0.12, -0.13)),
	part("TriggerGuard", METAL, Vector3.new(0.08, 0.04, 0.32), Vector3.new(0, -0.21, -0.15)),
	part("TriggerGuardFront", METAL, Vector3.new(0.08, 0.17, 0.04), Vector3.new(0, -0.145, -0.32)),
	part("FrontSight", DARK, Vector3.new(0.05, 0.1, 0.07), Vector3.new(0, 0.34, -0.85)),
	part("RearSightLeft", DARK, Vector3.new(0.055, 0.08, 0.07), Vector3.new(-0.07, 0.35, 0.28)),
	part("RearSightRight", DARK, Vector3.new(0.055, 0.08, 0.07), Vector3.new(0.07, 0.35, 0.28)),
}

return table.freeze({
	MuzzlePoint = Vector3.new(0, 0.18, -0.92),
	Parts = parts,
	SlidePartNames = table.freeze({ "Slide", "RearSightLeft", "RearSightRight" }),
})
