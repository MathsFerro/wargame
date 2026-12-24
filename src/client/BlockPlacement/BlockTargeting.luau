--!strict
-- Mira do bloco: a célula que um toque preencheria agora. Vale para o pedido e o fantasma.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementModule = require(ReplicatedStorage.Shared.Modules.BlockPlacementModule)

-- RespectCanCollide atravessa acessórios, como o raio da regra de colocação
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local BlockTargeting = {}

-- Retorna a célula e o ponto mirado, ou nil se não der para colocar ali.
-- O terceiro valor é o diagnóstico da recusa, mostrado só no Studio
function BlockTargeting.findCell(character: Model): (Vector3?, Vector3?, string?)
	local camera = workspace.CurrentCamera
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not camera or not head or not head:IsA("BasePart") then
		return nil, nil
	end
	if not humanoid or humanoid.Health <= 0 then
		return nil, nil
	end

	local start, direction = AimRay.fromScreenCenter(camera, head)
	-- O raio sai ao lado da cabeça, mas o alcance é contado dela
	local length = (start - head.Position).Magnitude + BlockPlacementConfig.Range

	raycastParams.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(start, direction * length, raycastParams)
	if not result then
		return nil, nil, "Nothing under the crosshair"
	end

	local cell =
		BlockGridModule.toCell(result.Position + result.Normal * BlockPlacementConfig.FaceNudge)
	local problem = BlockPlacementModule.findProblem({
		character = character,
		head = head,
		cell = cell,
		point = result.Position,
		maxDistance = BlockPlacementConfig.Range,
	})
	if problem then
		local part = result.Instance :: BasePart
		local detail = `{part.Name} size {part.Size} at {part.Position} | cell {cell}`

		return nil, nil, `{problem}\n{detail}`
	end

	return cell, result.Position
end

return table.freeze(BlockTargeting)
