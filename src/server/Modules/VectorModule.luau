--!strict
-- Validação de vetores recebidos do client.

local VectorModule = {}

function VectorModule.isFinite(value: Vector3): boolean
	-- Um componente NaN ou infinito contamina o tamanho do vetor
	local magnitude = value.Magnitude

	return magnitude == magnitude and magnitude < math.huge
end

return table.freeze(VectorModule)
