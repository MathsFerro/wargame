--!strict
-- Mira do bloco: a célula que um toque preencheria agora. Vale para o pedido e o fantasma.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementModule = require(ReplicatedStorage.Shared.Modules.BlockPlacementModule)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)

-- RespectCanCollide atravessa acessórios, como o raio da regra de colocação
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local FEET_REACH = 6 -- do HumanoidRootPart para baixo

local BlockTargeting = {}

export type Target = {
	cell: Vector3,
	point: Vector3,
	facing: number,
}

-- O que está no centro da tela ao alcance. Olhando para o vazio, vale a construção em que se
-- está pisando, para continuar subindo sem precisar mirar nela
local function findAim(camera: Camera, character: Model, head: BasePart): RaycastResult?
	local start, direction = AimRay.fromScreenCenter(camera, head)
	-- O raio sai ao lado da cabeça, mas o alcance é contado dela
	local length = (start - head.Position).Magnitude + BlockPlacementConfig.Range

	raycastParams.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(start, direction * length, raycastParams)
	if result then
		return result
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return nil
	end
	local below = workspace:Raycast(root.Position, -Vector3.yAxis * FEET_REACH, raycastParams)

	return if below and below.Instance:HasTag(ConstructionConfig.Tag) then below else nil
end

-- As âncoras possíveis, a preferida primeiro. No encaixe há uma só. Fora dele, qualquer coluna
-- da peça pode ficar na célula mirada, para dar para construir encostado em outra dos dois lados
local function findAnchors(
	construction: ConstructionConfig.Construction,
	look: number,
	result: RaycastResult
): ({ Vector3 }, number)
	local snap, facing = ConstructionModule.findSnap(construction, look, result.Instance)
	if snap then
		return { snap }, facing
	end

	local aimed =
		BlockGridModule.toCell(result.Position + result.Normal * BlockPlacementConfig.FaceNudge)
	local anchors = {}
	for _, side in ConstructionModule.getSideOffsets(construction, facing) do
		table.insert(anchors, aimed - side)
	end

	return anchors, facing
end

-- Retorna onde a construção ficaria, ou nil se não der para construir ali
function BlockTargeting.find(
	character: Model,
	construction: ConstructionConfig.Construction
): Target?
	local camera = workspace.CurrentCamera
	local head = character:FindFirstChild("Head")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not camera or not head or not head:IsA("BasePart") then
		return nil
	end
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end

	local result = findAim(camera, character, head)
	if not result then
		return nil
	end

	local look = ConstructionModule.toFacing(camera.CFrame.LookVector)
	local anchors, facing = findAnchors(construction, look, result)
	for _, cell in anchors do
		local problem = BlockPlacementModule.findProblem({
			character = character,
			head = head,
			cell = cell,
			construction = construction,
			facing = facing,
			point = result.Position,
			maxDistance = BlockPlacementConfig.Range,
		})
		if not problem then
			return { cell = cell, point = result.Position, facing = facing }
		end
	end

	return nil
end

return table.freeze(BlockTargeting)
