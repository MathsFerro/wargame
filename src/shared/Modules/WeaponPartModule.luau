--!strict
-- O que os modelos de arma em Parts têm em comum: os dois metais do guia 3D
-- (docs/refs/3d/armas-3d-ref.md) e o formato curto de uma peça. Cada arma tem o próprio módulo
-- de peças, registrado no ViewModelConfig.

local HolographicSightModule = require(script.Parent.HolographicSightModule)

export type PartSpec = HolographicSightModule.PartSpec
export type Model = {
	MuzzlePoint: Vector3, -- ponta do cano
	Parts: { PartSpec },
}

local WeaponPartModule = {
	Metal = Color3.fromRGB(55, 58, 60),
	DarkMetal = Color3.fromRGB(32, 34, 36),
}

-- Eixos a partir da mão: frente -Z, cima +Y. pitch, em graus, gira em X
function WeaponPartModule.create(
	name: string,
	color: Color3,
	size: Vector3,
	position: Vector3,
	pitch: number?
): PartSpec
	local offset = CFrame.new(position) * CFrame.Angles(math.rad(pitch or 0), 0, 0)

	return { Name = name, Size = size, Offset = offset, Color = color }
end

return table.freeze(WeaponPartModule)
