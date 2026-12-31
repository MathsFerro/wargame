--!strict
-- O que há no mundo em volta do volume de uma construção: ocupação, apoio, spawns e bandeiras.

local CollectionService = game:GetService("CollectionService")

local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionModule = require(script.Parent.ConstructionModule)
local CrouchConfig = require(script.Parent.Parent.CrouchConfig)
local DeployableBoxModule = require(script.Parent.DeployableBoxModule)
local FlagConfig = require(script.Parent.Parent.FlagConfig)
local SlopeModule = require(script.Parent.SlopeModule)
local VolumeModule = require(script.Parent.VolumeModule)

type Volume = VolumeModule.Volume

-- A peça principal de uma construção é um pouco menor que o volume dela, e a busca precisa achá-la
local SEARCH_MARGIN = 2
-- Encostar na borda da área de uma bandeira não é entrar nela
local FLAG_AREA_MARGIN = 0.1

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

local flags: { [Instance]: true } = {}

local function trackFlag(flag: Instance)
	flags[flag] = true
end

CollectionService:GetInstanceAddedSignal(FlagConfig.Tag):Connect(trackFlag)
CollectionService:GetInstanceRemovedSignal(FlagConfig.Tag):Connect(function(flag)
	flags[flag] = nil
end)
for _, flag in CollectionService:GetTagged(FlagConfig.Tag) do
	trackFlag(flag)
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

-- Se algo sólido está embaixo da raiz, até a profundidade dada
local function hasGroundWithin(character: Model, root: BasePart, depth: number): boolean
	local size = BlockPlacementConfig.GroundProbeSize
	local distance = depth - size.Y / 2
	groundParams.FilterDescendantsInstances = { character }

	return workspace:Blockcast(root.CFrame, size, -Vector3.yAxis * distance, groundParams) ~= nil
end

-- Pela posição vista por quem chama, e não pelo estado do Humanoid, que o client controla
function BlockSpaceModule.isStanding(character: Model, root: BasePart): boolean
	local depth = getRootHeight(character) + BlockPlacementConfig.GroundProbeDepth

	return hasGroundWithin(character, root, depth)
end

-- Se há chão, construção ou outro apoio entre os pés e uma altura abaixo deles
function BlockSpaceModule.hasGroundAbove(character: Model, root: BasePart, height: number): boolean
	return hasGroundWithin(character, root, root.Position.Y - height)
end

-- Quem já está com os pés acima da peça não a ocupa. A tolerância só vale no ar
local function hasCleared(character: Model, top: number, tolerance: number): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end

	local feet = BlockSpaceModule.getFeetHeight(character, root)
	if feet >= top then
		return true
	end

	return feet >= top - tolerance and not BlockSpaceModule.isStanding(character, root)
end

-- Deitado, os braços se esticam à frente e não ocupam lugar, para dar para construir ali
local function isProneArm(part: BasePart): boolean
	if part.Name ~= "Right Arm" and part.Name ~= "Left Arm" then
		return false
	end

	local model = part.Parent

	return model ~= nil and model:GetAttribute(CrouchConfig.CrouchingAttribute) == true
end

-- As peças em volta do volume, ainda sem conferir o formato de cada uma
local function findAround(volume: Volume): { BasePart }
	local search = VolumeModule.expand(volume, SEARCH_MARGIN)

	return workspace:GetPartBoundsInBox(search.cframe, search.size)
end

-- Cenário e terra, pela superfície de verdade. Construções são conferidas pelo volume delas
local function touchesScenery(part: BasePart, volume: Volume): boolean
	return isSolid(part)
		and not part:HasTag(ConstructionConfig.Tag)
		and not BlockSpaceModule.isCharacterPart(part)
		and VolumeModule.intersects(volume, VolumeModule.fromPart(part))
		and SlopeModule.touches(part, volume.cframe, volume.size)
end

-- Quanto a peça entra no chão: a baixa, como o arame, no máximo metade dela
function BlockSpaceModule.getMaxEmbed(size: Vector3): number
	return math.min(BlockPlacementConfig.MaxEmbed, size.Y / 2)
end

export type Builder = {
	character: Model,
	jumpTolerance: number, -- quanto os pés, no ar, podem estar abaixo do topo
	drift: Vector3, -- quanto pode já ter andado além de onde é visto
	isIgnored: boolean?, -- a peça pode nascer onde ele está
}

-- Quem constrói andando para longe já pode ter saído dali
local function hasWalkedOut(part: BasePart, volume: Volume, builder: Builder): boolean
	if builder.drift == Vector3.zero or not part:IsDescendantOf(builder.character) then
		return false
	end

	local ahead = { cframe = part.CFrame + builder.drift, size = part.Size }

	return not VolumeModule.intersects(volume, ahead)
end

-- Personagem, caixa solta ou cenário no lugar da peça. O cenário só conta acima do trecho que
-- pode ficar enterrado
function BlockSpaceModule.isOccupied(volume: Volume, builder: Builder): boolean
	local inner = VolumeModule.expand(volume, -BlockPlacementConfig.TouchTolerance)
	local embed = BlockSpaceModule.getMaxEmbed(volume.size)
	local aboveGround = {
		cframe = inner.cframe * CFrame.new(0, embed / 2, 0),
		size = (inner.size - Vector3.yAxis * embed):Max(Vector3.zero),
	}
	local top = volume.cframe.Position.Y + volume.size.Y / 2
	local character = builder.character
	local isBuilderIgnored = builder.isIgnored or hasCleared(character, top, builder.jumpTolerance)

	for _, part in findAround(volume) do
		if isBuilderIgnored and part:IsDescendantOf(character) or isProneArm(part) then
			continue
		end

		local isBody = BlockSpaceModule.isCharacterPart(part) or DeployableBoxModule.find(part)
		local isInside = isBody and VolumeModule.intersects(inner, VolumeModule.fromPart(part))
		if isInside and not hasWalkedOut(part, inner, builder) then
			return true
		end
		if not DeployableBoxModule.find(part) and touchesScenery(part, aboveGround) then
			return true
		end
	end

	return false
end

-- A peça sem as pontas, que podem entrar em outra. O que é fino demais para ter ponta fica inteiro
local function getCore(volume: Volume, endOverlap: number, heightOverlap: number): Volume
	local function trim(length: number): number
		return if length > endOverlap * 2 then length - endOverlap * 2 else length
	end

	local height = math.max(volume.size.Y - heightOverlap * 2, 0)
	local size = Vector3.new(trim(volume.size.X), height, trim(volume.size.Z))

	return { cframe = volume.cframe, size = size }
end

-- Se uma peça atravessa o miolo da outra. Basta uma das duas entrar só com a ponta: é o canto e o
-- T. O arame não se sobrepõe a nada
function BlockSpaceModule.crossesConstruction(volume: Volume, isPassable: boolean?): boolean
	for _, part in findAround(volume) do
		local other = ConstructionModule.findVolume(part)
		if not other or not part:HasTag(ConstructionConfig.Tag) then
			continue
		end

		local endOverlap, heightOverlap =
			BlockPlacementConfig.EndOverlap, BlockPlacementConfig.HeightOverlap
		if isPassable or ConstructionModule.isPassable(part) then
			endOverlap = BlockPlacementConfig.TouchTolerance
			heightOverlap = BlockPlacementConfig.TouchTolerance
		end
		if
			VolumeModule.intersects(getCore(volume, endOverlap, heightOverlap), other)
			and VolumeModule.intersects(getCore(other, endOverlap, heightOverlap), volume)
		then
			return true
		end
	end

	return false
end

-- Encostada no chão, na terra, no cenário ou em outra construção. O arame não sustenta nada
function BlockSpaceModule.isSupported(volume: Volume): boolean
	local reach = VolumeModule.expand(volume, BlockPlacementConfig.SupportReach)

	for _, part in findAround(volume) do
		if touchesScenery(part, reach) then
			return true
		end

		local other = ConstructionModule.findVolume(part)
		if
			other
			and part:HasTag(ConstructionConfig.Tag)
			and not ConstructionModule.isPassable(part)
			and VolumeModule.intersects(reach, other)
		then
			return true
		end
	end

	return false
end

-- Uma coluna com a base dada, na mesma altura do volume
local function intersectsColumn(volume: Volume, center: Vector3, halfSize: Vector3): boolean
	-- Longe na horizontal, nem precisa da conta completa: a maioria das colunas está
	local offset = volume.cframe.Position - center
	local limit = volume.size.Magnitude / 2 + Vector2.new(halfSize.X, halfSize.Z).Magnitude
	if Vector2.new(offset.X, offset.Z).Magnitude >= limit then
		return false
	end

	local position = Vector3.new(center.X, volume.cframe.Position.Y, center.Z)
	local size = Vector3.new(halfSize.X * 2, volume.size.Y, halfSize.Z * 2)

	return VolumeModule.intersects(volume, { cframe = CFrame.new(position), size = size })
end

-- Se a peça passa sobre a área da bandeira de uma base. Vale em qualquer altura
function BlockSpaceModule.isOverFlag(volume: Volume): boolean
	local reach = FlagConfig.ProtectedHalfSize - FLAG_AREA_MARGIN

	for flag in flags do
		local home = flag:GetAttribute(FlagConfig.HomeAttribute) :: Vector3
		if intersectsColumn(volume, home, Vector3.one * reach) then
			return true
		end
	end

	return false
end

-- A margem é medida na horizontal, da borda da peça à borda do spawn
function BlockSpaceModule.isNearSpawn(volume: Volume): boolean
	local margin = Vector3.one * BlockPlacementConfig.SpawnMargin

	for _, spawnLocation in spawns do
		local cframe, size = spawnLocation.CFrame, spawnLocation.Size
		-- Metade da largura ocupada no mundo, mesmo com o spawn girado
		local extent = (
			cframe.RightVector:Abs() * size.X
			+ cframe.UpVector:Abs() * size.Y
			+ cframe.LookVector:Abs() * size.Z
		) / 2
		if intersectsColumn(volume, cframe.Position, extent + margin) then
			return true
		end
	end

	return false
end

return table.freeze(BlockSpaceModule)
