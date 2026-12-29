--!strict
-- O que há no mundo em volta de uma célula da grade: ocupação, apoio, spawns e bandeiras.

local CollectionService = game:GetService("CollectionService")

local BlockConfig = require(script.Parent.Parent.BlockConfig)
local BlockGridModule = require(script.Parent.BlockGridModule)
local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionModule = require(script.Parent.ConstructionModule)
local CrouchConfig = require(script.Parent.Parent.CrouchConfig)
local DeployableBoxModule = require(script.Parent.DeployableBoxModule)
local DirtStripModule = require(script.Parent.DirtStripModule)
local FlagConfig = require(script.Parent.Parent.FlagConfig)
local SlopeModule = require(script.Parent.SlopeModule)

local SIZE = BlockConfig.BlockSize
local INSET_SIZE = SIZE - BlockPlacementConfig.OccupancyInset * 2
local LINE_MARGIN = 0.5 -- descontada da largura e da altura de uma peça sobre a linha
-- Descontada da largura ao procurar outra peça de linha. Maior que a maior espessura, para a
-- ponta de uma perpendicular não impedir o canto
local CORNER_MARGIN = 1.6
local LINE_PROBE_DEPTH = 0.05
-- Sonda pequena no centro da célula vizinha: basta para achar o bloco que está nela
local NEIGHBOR_PROBE_SIZE = Vector3.one
-- Encostar na borda da área de uma bandeira não é entrar nela
local FLAG_AREA_MARGIN = 0.1
-- Ponto de uma célula que a encosta precisa cobrir para ocupá-la: um pouco acima do centro, para o
-- bloco poder encaixar na rampa meio enterrado
local SLOPE_EMBED = Vector3.yAxis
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

-- O HipHeight conta porque deitado a raiz fica mais perto da sola
local function getRootHeight(character: Model): number
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hipHeight = if humanoid then humanoid.HipHeight else 0

	return BlockPlacementConfig.FeetBelowRoot + hipHeight
end

function BlockSpaceModule.getFeetHeight(character: Model, root: BasePart): number
	return root.Position.Y - getRootHeight(character)
end

-- Pela posição vista por quem chama, e não pelo estado do Humanoid, que o client controla
function BlockSpaceModule.isStanding(character: Model, root: BasePart): boolean
	local size = BlockPlacementConfig.GroundProbeSize
	local distance = getRootHeight(character) + BlockPlacementConfig.GroundProbeDepth - size.Y / 2
	groundParams.FilterDescendantsInstances = { character }

	return workspace:Blockcast(root.CFrame, size, -Vector3.yAxis * distance, groundParams) ~= nil
end

-- Quem já está com os pés acima da célula não a ocupa. A tolerância só vale no ar
local function hasClearedCell(character: Model, cell: Vector3, tolerance: number): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end

	local feet = BlockSpaceModule.getFeetHeight(character, root)
	local top = (cell.Y + 1) * SIZE
	if feet >= top then
		return true
	end

	return feet >= top - tolerance and not BlockSpaceModule.isStanding(character, root)
end

-- Deitado, os braços se esticam à frente e não ocupam célula, para dar para construir ali
local function isProneArm(part: BasePart): boolean
	if part.Name ~= "Right Arm" and part.Name ~= "Left Arm" then
		return false
	end

	local model = part.Parent

	return model ~= nil and model:GetAttribute(CrouchConfig.CrouchingAttribute) == true
end

local function isOnGridLine(part: BasePart): boolean
	local construction = ConstructionModule.find(part)

	return construction ~= nil and construction.IsOnGridLine == true
end

-- A espessura de uma construção passa um pouco da borda das células: vale onde ela foi
-- construída, e não o volume da peça. As da linha da grade não ocupam célula
local function occupiesCell(part: BasePart, cell: Vector3): boolean
	local construction = ConstructionModule.find(part)
	if not construction then
		return true
	end
	if construction.IsOnGridLine then
		return false
	end

	local anchor = part:GetAttribute(ConstructionConfig.AnchorAttribute) :: Vector3
	local facing = part:GetAttribute(ConstructionConfig.FacingAttribute) :: number

	return table.find(ConstructionModule.getCells(construction, anchor, facing), cell) ~= nil
end

local function coversCell(part: BasePart, center: Vector3): boolean
	return SlopeModule.touches(part, CFrame.new(center + SLOPE_EMBED), Vector3.zero)
end

-- Os membros do R6 e as caixas soltas não colidem, mas também ocupam o lugar.
-- tolerance é quanto os pés de quem constrói, se estiver no ar, podem estar abaixo do topo
function BlockSpaceModule.isOccupied(
	cell: Vector3,
	builder: Model,
	tolerance: number,
	ignoresBuilder: boolean?
): boolean
	local center = CFrame.new(BlockGridModule.toPosition(cell))
	local isBuilderIgnored = ignoresBuilder or hasClearedCell(builder, cell, tolerance)

	for _, part in workspace:GetPartBoundsInBox(center, Vector3.one * INSET_SIZE) do
		if isBuilderIgnored and part:IsDescendantOf(builder) or isProneArm(part) then
			continue
		end
		if not occupiesCell(part, cell) or not coversCell(part, center.Position) then
			continue
		end
		if
			BlockSpaceModule.isCharacterPart(part)
			or isSolid(part)
			or ConstructionModule.isPassable(part)
			or DeployableBoxModule.find(part)
		then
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
		if
			isSolid(part)
			and not BlockSpaceModule.isCharacterPart(part)
			and SlopeModule.touches(part, CFrame.new(center), size)
		then
			return true
		end
	end

	return false
end

local function isDirt(part: BasePart): boolean
	if DirtStripModule.isStrip(part) then
		return true
	end

	return part:HasTag(BlockConfig.Tag) and not part:HasTag(ConstructionConfig.Tag)
end

-- Sem tag, vale qualquer bloco, inclusive uma faixa do monte. O que não colide não serve de apoio
local function hasBlock(cell: Vector3, tag: string?): boolean
	local center = CFrame.new(BlockGridModule.toPosition(cell))
	for _, part in workspace:GetPartBoundsInBox(center, NEIGHBOR_PROBE_SIZE) do
		local matches = if tag
			then part:HasTag(tag)
			else part:HasTag(BlockConfig.Tag) or DirtStripModule.isStrip(part)
		if matches and not ConstructionModule.isPassable(part) then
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

-- Uma construção na célula de baixo ao lado, encostada só pela aresta, como o degrau de uma
-- sequência de rampas
function BlockSpaceModule.touchesConstructionBelow(cell: Vector3): boolean
	for _, direction in SIDE_AND_TOP do
		if
			direction.Y == 0 and hasBlock(cell + direction - Vector3.yAxis, ConstructionConfig.Tag)
		then
			return true
		end
	end

	return false
end

local function hasDirtBlock(cell: Vector3): boolean
	local center = CFrame.new(BlockGridModule.toPosition(cell))
	for _, part in workspace:GetPartBoundsInBox(center, NEIGHBOR_PROBE_SIZE) do
		if isDirt(part) then
			return true
		end
	end

	return false
end

-- Terra dos dois lados: uma peça na linha ficaria enterrada
function BlockSpaceModule.isBuried(cell: Vector3, neighbor: Vector3): boolean
	return hasDirtBlock(cell) and hasDirtBlock(neighbor)
end

-- Personagem ou caixa solta em qualquer ponto do volume da peça
local function hasBodyInVolume(cframe: CFrame, volume: Vector3): boolean
	for _, part in workspace:GetPartBoundsInBox(cframe, volume) do
		if BlockSpaceModule.isCharacterPart(part) or DeployableBoxModule.find(part) then
			return true
		end
	end

	return false
end

local function crossesLinePiece(cframe: CFrame, size: Vector3): boolean
	local probe = Vector3.new(size.X - CORNER_MARGIN, size.Y - LINE_MARGIN, LINE_PROBE_DEPTH)

	for _, part in workspace:GetPartBoundsInBox(cframe, probe) do
		if isOnGridLine(part) then
			return true
		end
	end

	return false
end

-- Algo no lugar de uma peça sobre a linha: personagem, caixa, outra peça de linha ou cenário.
-- Blocos e rampas podem encostar nela. As folgas nas bordas deixam as peças formarem cantos
function BlockSpaceModule.isLineOccupied(cframe: CFrame, size: Vector3, thickness: number): boolean
	local width, height = size.X - LINE_MARGIN, size.Y - LINE_MARGIN
	if hasBodyInVolume(cframe, Vector3.new(width, height, thickness)) then
		return true
	end
	if crossesLinePiece(cframe, size) then
		return true
	end

	local plane = Vector3.new(width, height, LINE_PROBE_DEPTH)
	-- Numa encosta vale a célula de baixo da peça, como em isOccupied
	local bottomCell = cframe * Vector3.new(0, (SIZE - size.Y) / 2, 0)
	for _, part in workspace:GetPartBoundsInBox(cframe, plane) do
		local isBlock = part:HasTag(BlockConfig.Tag) or DirtStripModule.isStrip(part)
		if isSolid(part) and not isBlock and coversCell(part, bottomCell) then
			return true
		end
	end

	return false
end

-- Chão, bloco ou outra peça logo abaixo da borda de baixo
function BlockSpaceModule.isLineSupported(cframe: CFrame, size: Vector3): boolean
	local depth = BlockPlacementConfig.SupportDepth
	local center = cframe * CFrame.new(0, -(size.Y + depth) / 2, 0)
	local probe = Vector3.new(size.X - LINE_MARGIN, depth, LINE_PROBE_DEPTH)

	for _, part in workspace:GetPartBoundsInBox(center, probe) do
		if
			isSolid(part)
			and not BlockSpaceModule.isCharacterPart(part)
			and SlopeModule.touches(part, center, probe)
		then
			return true
		end
	end

	return false
end

-- Alguma construção em que se possa apoiar dentro do volume. O arame não sustenta nada
function BlockSpaceModule.touchesConstruction(cframe: CFrame, volume: Vector3): boolean
	for _, part in workspace:GetPartBoundsInBox(cframe, volume) do
		if part:HasTag(ConstructionConfig.Tag) and not ConstructionModule.isPassable(part) then
			return true
		end
	end

	return false
end

-- Se uma área horizontal, centrada em center e com metade das medidas em halfSize, passa sobre a
-- bandeira de uma base. Vale em qualquer altura
function BlockSpaceModule.isOverFlag(center: Vector3, halfSize: Vector3): boolean
	local reach = FlagConfig.ProtectedHalfSize - FLAG_AREA_MARGIN

	for _, flag in CollectionService:GetTagged(FlagConfig.Tag) do
		local home = flag:GetAttribute(FlagConfig.HomeAttribute) :: Vector3
		local offset = (center - home):Abs()
		if offset.X < reach + halfSize.X and offset.Z < reach + halfSize.Z then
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
