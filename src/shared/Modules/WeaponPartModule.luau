--!strict
-- O que as peças em Part das armas têm em comum: as cores do guia 3D
-- (docs/refs/3d/modelos-low-poly.md) e o formato curto de uma peça. O corpo de cada arma é uma
-- malha (ver ItemMeshModule); em Part ficam o ponto de pega e as miras. Cada arma tem o
-- próprio módulo de peças, registrado no ViewModelConfig.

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
-- Prisma deitado no eixo Z, com uma face virada para cima
export type Prism = {
	Name: string, -- seguido do número do bloco
	Color: Color3,
	Sides: number, -- par: cada bloco cobre duas faces opostas
	Apothem: number, -- do eixo até o meio de cada face
	Length: number,
	Center: Vector3,
}

-- As cores wood, light, gun e dark da paleta (tools/models/lib/palette.js), já compensadas para a
-- luz do jogo como as das malhas (tools/models/lib/gamecolor.js), para as peças em Part não
-- destoarem do corpo
local WeaponPartModule = {
	Wood = Color3.fromRGB(130, 97, 49),
	LightMetal = Color3.fromRGB(89, 107, 103),
	Metal = Color3.fromRGB(65, 82, 80),
	DarkMetal = Color3.fromRGB(39, 48, 47),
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

-- Blocos cruzados que, juntos, formam o prisma. Girá-lo de uma face não muda o desenho
function WeaponPartModule.createPrism(prism: Prism): { PartSpec }
	local step = math.pi * 2 / prism.Sides
	local faceWidth = 2 * prism.Apothem * math.tan(step / 2)
	local size = Vector3.new(faceWidth, prism.Apothem * 2, prism.Length)

	local parts: { PartSpec } = {}
	for index = 1, prism.Sides / 2 do
		table.insert(parts, {
			Name = `{prism.Name}{index}`,
			Size = size,
			Offset = CFrame.new(prism.Center) * CFrame.Angles(0, 0, step * (index - 1)),
			Color = prism.Color,
		})
	end

	return parts
end

return table.freeze(WeaponPartModule)
