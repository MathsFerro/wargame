--!strict
-- Consultas ao cenário e aos blocos, para o que é solto no chão: personagens não contam.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockSpaceModule = require(ReplicatedStorage.Shared.Modules.BlockSpaceModule)

-- RespectCanCollide atravessa acessórios, efeitos e caixas soltas
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local SceneryModule = {}

-- O primeiro cenário ou bloco no caminho
local function castScenery(cast: () -> RaycastResult?): RaycastResult?
	raycastParams.FilterDescendantsInstances = {}

	while true do
		local result = cast()
		if not result or not BlockSpaceModule.isCharacterPart(result.Instance) then
			return result
		end

		raycastParams:AddToFilter(result.Instance.Parent :: Instance)
	end
end

-- O primeiro cenário ou bloco em que um raio bate
function SceneryModule.castRay(from: Vector3, displacement: Vector3): RaycastResult?
	return castScenery(function()
		return workspace:Raycast(from, displacement, raycastParams)
	end)
end

-- Se não há cenário nem bloco entre os dois pontos
function SceneryModule.isVisible(from: Vector3, to: Vector3): boolean
	return SceneryModule.castRay(from, to - from) == nil
end

-- O primeiro cenário ou bloco em que uma caixa bate ao se mover. O que já começa dentro dela
-- não conta
function SceneryModule.castBox(start: CFrame, size: Vector3, displacement: Vector3): RaycastResult?
	return castScenery(function()
		return workspace:Blockcast(start, size, displacement, raycastParams)
	end)
end

-- Onde uma base de tamanho sole assenta ao descer de point: no ponto mais alto que houver sob
-- ela. nil se não há nada a até maxDistance
function SceneryModule.findSupport(
	point: Vector3,
	forward: Vector3,
	sole: Vector3,
	maxDistance: number
): (Vector3?, BasePart?)
	local start = CFrame.lookAlong(point + Vector3.yAxis * sole.Y / 2, forward)
	local fall = -Vector3.yAxis * maxDistance
	local result = castScenery(function()
		return workspace:Blockcast(start, sole, fall, raycastParams)
	end)
	if not result then
		return nil, nil
	end

	return point - Vector3.yAxis * result.Distance, result.Instance :: BasePart
end

return table.freeze(SceneryModule)
