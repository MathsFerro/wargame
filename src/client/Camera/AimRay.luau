--!strict
-- Raio sob o centro da tela, começando ao lado da cabeça: o que está entre a câmera e o
-- personagem não entra na mira.

local AimRay = {}

-- Retorna o início e a direção unitária do raio
function AimRay.fromScreenCenter(camera: Camera, head: BasePart): (Vector3, Vector3)
	local viewportCenter = camera.ViewportSize / 2
	local ray = camera:ViewportPointToRay(viewportCenter.X, viewportCenter.Y)
	local direction = ray.Direction.Unit
	local distanceToHead = math.max((head.Position - ray.Origin):Dot(direction), 0)

	return ray.Origin + direction * distanceToHead, direction
end

return table.freeze(AimRay)
