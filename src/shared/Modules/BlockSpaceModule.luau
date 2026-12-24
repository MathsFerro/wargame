--!strict
-- O que há no mundo em volta de uma célula da grade: ocupação, apoio e spawns.

local BlockConfig = require(script.Parent.Parent.BlockConfig)
local BlockGridModule = require(script.Parent.BlockGridModule)
local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)

local SIZE = BlockConfig.BlockSize
local INSET_SIZE = SIZE - BlockPlacementConfig.OccupancyInset * 2
-- Sonda pequena no centro da célula vizinha: basta para achar o bloco que está nela
local NEIGHBOR_PROBE_SIZE = Vector3.one
-- Embaixo não entra: o apoio de baixo vale para qualquer chão, não só para blocos
local SIDE_AND_TOP = {
	Vector3.xAxis,
	-Vector3.xAxis,
	Vector3.zAxis,
	-Vector3.zAxis,
	Vector3.yAxis,
}

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Exclude
groundParams.RespectCanCollide = true

local spawns: { [Instance]: SpawnLocation } = {}

local function trackSpawn(instance: Instance)
	if instance:IsA("SpawnLocation") then
		spawns[instance] = instance
	end
end

workspace.DescendantAdded:Connect(trackSpawn)
workspace.DescendantRemoving:Connect(function(instance)
	spawns[instance] = nil
end)
for _, descendant in workspace:GetDescendants() do
	trackSpawn(descendant)
end

local BlockSpaceModule = {}

function BlockSpaceModule.isCharacterPart(part: Instance): boolean
	local model = part.Parent

	return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
end

-- Acessórios não contam como obstáculo
local function isSolid(part: BasePart): boolean
	return part.CanCollide and not part:FindFirstAncestorWhichIsA("Accoutrement")
end

-- Pela posição vista por quem chama, e não pelo estado do Humanoid, que o client controla
local function isStanding(character: Model, root: BasePart): boolean
	local size = BlockPlacementConfig.GroundProbeSize
	local distance = BlockPlacementConfig.FeetBelowRoot
		+ BlockPlacementConfig.GroundProbeDepth
		- size.Y / 2
	groundParams.FilterDescendantsInstances = { character }

	return workspace:Blockcast(root.CFrame, size, -Vector3.yAxis * distance, groundParams) ~= nil
end

-- Quem já está com os pés acima da célula não a ocupa. A tolerância só vale no ar
local function hasClearedCell(character: Model, cell: Vector3, tolerance: number): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end

	local feet = root.Position.Y - BlockPlacementConfig.FeetBelowRoot
	local top = (cell.Y + 1) * SIZE
	if feet >= top then
		return true
	end

	return feet >= top - tolerance and not isStanding(character, root)
end

-- Os membros do R6 não colidem, mas também ocupam o lugar.
-- tolerance é quanto os pés de quem constrói, se estiver no ar, podem estar abaixo do topo
function BlockSpaceModule.isOccupied(cell: Vector3, builder: Model, tolerance: number): boolean
	local center = CFrame.new(BlockGridModule.toPosition(cell))
	local isBuilderAbove = hasClearedCell(builder, cell, tolerance)

	for _, part in workspace:GetPartBoundsInBox(center, Vector3.one * INSET_SIZE) do
		if isBuilderAbove and part:IsDescendantOf(builder) then
			continue
		end
		if BlockSpaceModule.isCharacterPart(part) or isSolid(part) then
			return true
		end
	end

	return false
end

local function hasGroundBelow(cell: Vector3): boolean
	local depth = BlockPlacementConfig.SupportDepth
	local center = BlockGridModule.toPosition(cell) - Vector3.yAxis * (SIZE + depth) / 2
	local size = Vector3.new(INSET_SIZE, depth, INSET_SIZE)

	for _, part in workspace:GetPartBoundsInBox(CFrame.new(center), size) do
		if isSolid(part) and not BlockSpaceModule.isCharacterPart(part) then
			return true
		end
	end

	return false
end

local function hasBlock(cell: Vector3): boolean
	local center = CFrame.new(BlockGridModule.toPosition(cell))
	for _, part in workspace:GetPartBoundsInBox(center, NEIGHBOR_PROBE_SIZE) do
		if part:HasTag(BlockConfig.Tag) then
			return true
		end
	end

	return false
end

-- Encostada no chão ou na face de um bloco
function BlockSpaceModule.isSupported(cell: Vector3): boolean
	if hasGroundBelow(cell) then
		return true
	end

	for _, direction in SIDE_AND_TOP do
		if hasBlock(cell + direction) then
			return true
		end
	end

	return false
end

-- A margem é medida na horizontal, da borda da célula à borda do spawn
function BlockSpaceModule.isNearSpawn(cell: Vector3): boolean
	local center = BlockGridModule.toPosition(cell)
	local reach = SIZE / 2 + BlockPlacementConfig.SpawnMargin

	for _, spawnLocation in spawns do
		local cframe, size = spawnLocation.CFrame, spawnLocation.Size
		-- Metade da largura ocupada no mundo, mesmo com o spawn girado
		local extent = (
			cframe.RightVector:Abs() * size.X
			+ cframe.UpVector:Abs() * size.Y
			+ cframe.LookVector:Abs() * size.Z
		) / 2
		local offset = (center - cframe.Position):Abs()

		if offset.X < extent.X + reach and offset.Z < extent.Z + reach then
			return true
		end
	end

	return false
end

return table.freeze(BlockSpaceModule)
