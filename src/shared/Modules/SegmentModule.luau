--!strict
-- Geometria de um segmento de reta, como o trajeto de um tiro.

local SegmentModule = {}

-- Distância do ponto até o trecho mais próximo do segmento
function SegmentModule.distanceTo(point: Vector3, from: Vector3, to: Vector3): number
	local segment = to - from
	local lengthSquared = segment:Dot(segment)
	if lengthSquared == 0 then
		return (point - from).Magnitude
	end

	local ratio = math.clamp((point - from):Dot(segment) / lengthSquared, 0, 1)

	return (point - (from + segment * ratio)).Magnitude
end

return table.freeze(SegmentModule)
