--!strict
-- Interseção entre caixas giradas. As consultas de volume do Roblox comparam a caixa envolvente
-- alinhada aos eixos, que numa peça a 45 graus sobra muito: elas servem só de busca ampla, e
-- quem decide é este módulo.

export type Volume = {
	cframe: CFrame, -- o centro
	size: Vector3,
}

-- Abaixo disso, o produto de dois eixos quase paralelos não separa nada
local MINIMUM_AXIS = 1e-4

local VolumeModule = {}

local function getAxes(cframe: CFrame): { Vector3 }
	return { cframe.RightVector, cframe.UpVector, cframe.LookVector }
end

-- Metade da sombra da caixa sobre o eixo. A ordem dos tamanhos segue a de getAxes
local function getReach(axes: { Vector3 }, size: Vector3, axis: Vector3): number
	return (
		math.abs(axes[1]:Dot(axis)) * size.X
		+ math.abs(axes[2]:Dot(axis)) * size.Y
		+ math.abs(axes[3]:Dot(axis)) * size.Z
	) / 2
end

-- Teorema do eixo separador. Encostar, sem entrar, não conta
function VolumeModule.intersects(first: Volume, second: Volume): boolean
	local offset = second.cframe.Position - first.cframe.Position
	-- Longe demais até para as esferas em volta das duas: descarta sem montar os eixos
	if offset.Magnitude >= (first.size.Magnitude + second.size.Magnitude) / 2 then
		return false
	end

	local firstAxes = getAxes(first.cframe)
	local secondAxes = getAxes(second.cframe)

	local function separates(axis: Vector3): boolean
		local reach = getReach(firstAxes, first.size, axis)
			+ getReach(secondAxes, second.size, axis)

		return math.abs(offset:Dot(axis)) >= reach - MINIMUM_AXIS
	end

	for index = 1, 3 do
		if separates(firstAxes[index]) or separates(secondAxes[index]) then
			return false
		end
	end

	for _, firstAxis in firstAxes do
		for _, secondAxis in secondAxes do
			local cross = firstAxis:Cross(secondAxis)
			if cross.Magnitude > MINIMUM_AXIS and separates(cross.Unit) then
				return false
			end
		end
	end

	return true
end

-- margin soma de cada lado; negativo encolhe
function VolumeModule.expand(volume: Volume, margin: number): Volume
	local size = volume.size + Vector3.one * margin * 2

	return { cframe = volume.cframe, size = size:Max(Vector3.zero) }
end

function VolumeModule.fromPart(part: BasePart): Volume
	return { cframe = part.CFrame, size = part.Size }
end

return table.freeze(VolumeModule)
