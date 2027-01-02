--!strict
-- O que há no mundo em volta do volume de uma construção: ocupação, apoio, spawns e bandeiras.

local CollectionService = game:GetService("CollectionService")

local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionModule = require(script.Parent.ConstructionModule)
local ConstructionSiteModule = require(script.Parent.ConstructionSiteModule)
local CrouchConfig = require(script.Parent.Parent.CrouchConfig)
local CrouchPoseModule = require(script.Parent.CrouchPoseModule)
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

-- Deitado, a raiz fica mais perto da sola. Só o client do próprio personagem muda o HipHeight; para
-- os demais ele continua o de pé, e vale o atributo do server
local function getHipHeight(character: Model): number
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hipHeight = if humanoid then humanoid.HipHeight else CrouchConfig.StandingHipHeight
	if hipHeight == CrouchConfig.StandingHipHeight and CrouchPoseModule.isProne(character) then
		return CrouchConfig.StandingHipHeight - CrouchConfig.Drop
	end

	return hipHeight
end

local function getRootHeight(character: Model): number
	return BlockPlacementConfig.FeetBelowRoot + getHipHeight(character)
end

function BlockSpaceModule.getFeetHeight(character: Model, root: BasePart): number
	return root.Position.Y - getRootHeight(character)
end

-- Se algo sólido está embaixo da raiz, até a profundidade dada
local function hasGroundWithin(character: Model, probe: CFrame, depth: number): boolean
	local size = BlockPlacementConfig.GroundProbeSize
	local distance = depth - size.Y / 2
	groundParams.FilterDescendantsInstances = { character }

	return workspace:Blockcast(probe, size, -Vector3.yAxis * distance, groundParams) ~= nil
end

-- Pela posição vista por quem chama, e não pelo estado do Humanoid, que o client controla. A sonda é
-- mais larga que funda e gira com o personagem; facing a orienta por outra direção, na horizontal
function BlockSpaceModule.isStanding(character: Model, root: BasePart, facing: Vector3?): boolean
	local depth = getRootHeight(character) + BlockPlacementConfig.GroundProbeDepth

	local probe = if facing then CFrame.lookAlong(root.Position, facing) else root.CFrame

	return hasGroundWithin(character, probe, depth)
end

-- Se há chão, construção ou outro apoio entre os pés e uma altura abaixo deles
function BlockSpaceModule.hasGroundAbove(character: Model, root: BasePart, height: number): boolean
	return hasGroundWithin(character, root.CFrame, root.Position.Y - height)
end

-- Quem já está com os pés acima da peça, ou à altura de um passo do topo, não a ocupa. A tolerância
-- só vale no ar
local function hasCleared(character: Model, top: number, step: number, tolerance: number): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end

	local feet = BlockSpaceModule.getFeetHeight(character, root)
	if feet >= top - step then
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

-- As construções das peças dadas, uma vez cada, com o volume
local function findConstructions(parts: { BasePart }): { [BasePart]: Volume }
	local constructions: { [BasePart]: Volume } = {}
	for _, part in parts do
		local root = ConstructionModule.findRoot(part)
		if constructions[root] or not root:HasTag(ConstructionConfig.Tag) then
			continue
		end

		local volume = ConstructionModule.findVolume(root)
		if volume then
			constructions[root] = volume
		end
	end

	return constructions
end

-- Cenário e terra, pela superfície de verdade. Construções são conferidas pelo volume delas
local function touchesScenery(part: BasePart, volume: Volume): boolean
	return isSolid(part)
		and not ConstructionModule.isPiece(part)
		and not BlockSpaceModule.isCharacterPart(part)
		and VolumeModule.intersects(volume, VolumeModule.fromPart(part))
		and SlopeModule.touches(part, volume.cframe, volume.size)
end

-- Quanto uma peça comum entra no chão: a baixa, como o arame, no máximo metade dela
function BlockSpaceModule.getCommonEmbed(size: Vector3): number
	return math.min(BlockPlacementConfig.MaxEmbed, size.Y / 2)
end

-- Quanto esta peça entra no chão: o limite próprio ou o comum
function BlockSpaceModule.getMaxEmbed(construction: ConstructionConfig.Construction): number
	return construction.MaxEmbed or BlockSpaceModule.getCommonEmbed(construction.Size)
end

export type Builder = {
	character: Model,
	jumpTolerance: number, -- quanto os pés, no ar, podem estar abaixo do topo
	drift: Vector3, -- quanto pode já ter andado além de onde é visto
	isIgnored: boolean?, -- a peça pode nascer onde ele está
	step: number, -- com os pés até isto abaixo do topo, ele sobe na peça
}

-- O volume acima do trecho que pode ficar enterrado, um pouco menor porque encostar não é ocupar. O
-- limite próprio de uma peça é exato: o pé não ganha essa folga
local function getAboveGround(volume: Volume, construction: ConstructionConfig.Construction): Volume
	local tolerance = BlockPlacementConfig.TouchTolerance
	local inner = VolumeModule.expand(volume, -tolerance)
	local embed = BlockSpaceModule.getMaxEmbed(construction)
	if construction.MaxEmbed then
		embed -= tolerance
	end

	return {
		cframe = inner.cframe * CFrame.new(0, embed / 2, 0),
		size = (inner.size - Vector3.yAxis * embed):Max(Vector3.zero),
	}
end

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
function BlockSpaceModule.isOccupied(
	volume: Volume,
	construction: ConstructionConfig.Construction,
	builder: Builder
): boolean
	local inner = VolumeModule.expand(volume, -BlockPlacementConfig.TouchTolerance)
	local aboveGround = getAboveGround(volume, construction)
	local top = volume.cframe.Position.Y + volume.size.Y / 2
	local character = builder.character
	local isBuilderIgnored = builder.isIgnored
		or hasCleared(character, top, builder.step, builder.jumpTolerance)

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
local function crosses(volume: Volume, other: Volume, isPassable: boolean?): boolean
	local endOverlap, heightOverlap =
		BlockPlacementConfig.EndOverlap, BlockPlacementConfig.HeightOverlap
	if isPassable then
		endOverlap = BlockPlacementConfig.TouchTolerance
		heightOverlap = BlockPlacementConfig.TouchTolerance
	end

	return VolumeModule.intersects(getCore(volume, endOverlap, heightOverlap), other)
		and VolumeModule.intersects(getCore(other, endOverlap, heightOverlap), volume)
end

-- Longe demais até para as esferas em volta das duas: a maioria das obras do mapa está
local function isSiteFar(volume: Volume, site: BasePart): boolean
	local distance = (site.Position - volume.cframe.Position).Magnitude

	return distance >= (volume.size.Magnitude + site.Size.Magnitude) / 2
end

-- As obras também reservam o lugar delas
function BlockSpaceModule.crossesConstruction(volume: Volume, isPassable: boolean?): boolean
	for root, other in findConstructions(findAround(volume)) do
		if crosses(volume, other, isPassable or ConstructionModule.isPassable(root)) then
			return true
		end
	end

	for _, site in ConstructionSiteModule.getAll() do
		if isSiteFar(volume, site) then
			continue
		end

		local construction = ConstructionSiteModule.find(site)
		local isSitePassable = construction ~= nil and construction.IsPassable
		local other = ConstructionSiteModule.getVolume(site)
		if crosses(volume, other, isPassable or isSitePassable) then
			return true
		end
	end

	return false
end

-- Encostada no chão, na terra, no cenário ou em outra construção. O arame não sustenta nada
function BlockSpaceModule.isSupported(volume: Volume): boolean
	local reach = VolumeModule.expand(volume, BlockPlacementConfig.SupportReach)
	local around = findAround(volume)

	for _, part in around do
		if touchesScenery(part, reach) then
			return true
		end
	end

	for root, other in findConstructions(around) do
		if not ConstructionModule.isPassable(root) and VolumeModule.intersects(reach, other) then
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
