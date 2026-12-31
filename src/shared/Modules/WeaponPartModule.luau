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
-- Aro de mira em segmentos retos
export type Ring = {
	Sides: number,
	InnerRadius: number,
	OuterRadius: number,
	Depth: number,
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

-- Comprimento de cada segmento, para os vizinhos se encontrarem por fora
function WeaponPartModule.getRingSegmentWidth(ring: Ring): number
	return 2 * ring.OuterRadius * math.tan(math.pi / ring.Sides)
end

-- index 0 é o segmento do topo, e os seguintes vão no sentido anti-horário de quem mira
function WeaponPartModule.createRingSegment(
	name: string,
	ring: Ring,
	center: Vector3,
	index: number
): PartSpec
	local thickness = ring.OuterRadius - ring.InnerRadius
	local offset = CFrame.new(center)
		* CFrame.Angles(0, 0, math.pi * 2 / ring.Sides * index)
		* CFrame.new(0, ring.InnerRadius + thickness / 2, 0)

	return {
		Name = name,
		Size = Vector3.new(WeaponPartModule.getRingSegmentWidth(ring), thickness, ring.Depth),
		Offset = offset,
		Color = WeaponPartModule.DarkMetal,
	}
end

return table.freeze(WeaponPartModule)
