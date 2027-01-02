--!strict
-- O chão cavável. O place traz um chão maciço: ao carregar o mapa, ele é trocado por camadas de faixas
-- de terra até a bedrock, e o que não se pode cavar (spawns, bandeiras e laguinhos) continua fixo. A
-- ilha e as barreiras do limite descem junto, para nada ficar aberto embaixo.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local FlagConfig = require(ReplicatedStorage.Shared.FlagConfig)
local WaterConfig = require(ReplicatedStorage.Shared.WaterConfig)

local SIZE = BlockConfig.BlockSize
local FLOOR = BlockConfig.Floor
local MOUND = BlockConfig.Mound
local CHUNK_LENGTH = FLOOR.ChunkBlocks * SIZE
local DEPTH = FLOOR.Layers * SIZE
local GRID_TOLERANCE = 1e-3

-- Retângulo visto de cima: X e Z do mundo
type Rect = { min: Vector2, max: Vector2 }

local DirtFloorBuilder = {}

local function getRect(part: BasePart): Rect
	local center = Vector2.new(part.Position.X, part.Position.Z)
	local half = Vector2.new(part.Size.X, part.Size.Z) / 2

	return { min = center - half, max = center + half }
end

-- Aumenta até as bordas dos blocos, para a divisa nunca cortar um deles
local function snapOutward(rect: Rect, margin: number): Rect
	local reach = Vector2.one * margin

	return {
		min = ((rect.min - reach) / SIZE + Vector2.one * GRID_TOLERANCE):Floor() * SIZE,
		max = ((rect.max + reach) / SIZE - Vector2.one * GRID_TOLERANCE):Ceil() * SIZE,
	}
end

-- As divisas entre as peças do chão podem cair no meio de um bloco: cada borda vai para a divisa de
-- blocos mais próxima, a mesma para as duas vizinhas, sem vão nem sobra entre elas
local function snapNearest(rect: Rect): Rect
	local half = Vector2.one / 2

	return {
		min = (rect.min / SIZE + half):Floor() * SIZE,
		max = (rect.max / SIZE + half):Floor() * SIZE,
	}
end

local function getArea(rect: Rect): number
	local size = rect.max - rect.min

	return size.X * size.Y
end

local function findProtected(map: Instance): { Rect }
	local protected: { Rect } = {}

	local spawns = map:FindFirstChild(FLOOR.SpawnsName)
	for _, spawnPart in if spawns then spawns:GetChildren() else {} do
		if spawnPart:IsA("BasePart") then
			table.insert(protected, snapOutward(getRect(spawnPart), 0))
		end
	end
	for _, marker in CollectionService:GetTagged(FlagConfig.MarkerTag) do
		if marker:IsA("BasePart") and marker:IsDescendantOf(map) then
			local center = Vector2.new(marker.Position.X, marker.Position.Z)
			table.insert(protected, snapOutward({ min = center, max = center }, FLOOR.FlagHalfSize))
		end
	end
	for _, water in CollectionService:GetTagged(WaterConfig.Tag) do
		if water:IsA("BasePart") and water:IsDescendantOf(map) then
			table.insert(protected, snapOutward(getRect(water), FLOOR.WaterMargin))
		end
	end

	-- As maiores antes: as que ficam dentro delas não geram peças próprias
	table.sort(protected, function(a, b)
		return getArea(a) > getArea(b)
	end)

	return protected
end

local function intersect(a: Rect, b: Rect): Rect?
	local min, max = a.min:Max(b.min), a.max:Min(b.max)
	if max.X - min.X <= GRID_TOLERANCE or max.Y - min.Y <= GRID_TOLERANCE then
		return nil
	end

	return { min = min, max = max }
end

-- O que sobra do retângulo sem o trecho, que está dentro dele: no máximo quatro pedaços
local function subtract(rect: Rect, hole: Rect): { Rect }
	local candidates: { Rect } = {
		{ min = rect.min, max = Vector2.new(rect.max.X, hole.min.Y) },
		{ min = Vector2.new(rect.min.X, hole.max.Y), max = rect.max },
		{ min = Vector2.new(rect.min.X, hole.min.Y), max = Vector2.new(hole.min.X, hole.max.Y) },
		{ min = Vector2.new(hole.max.X, hole.min.Y), max = Vector2.new(rect.max.X, hole.max.Y) },
	}
	local pieces: { Rect } = {}
	for _, piece in candidates do
		if intersect(piece, rect) then
			table.insert(pieces, piece)
		end
	end

	return pieces
end

-- O chão sem as áreas protegidas
local function findDiggable(ground: Rect, protected: { Rect }): { Rect }
	local diggable = { ground }
	for _, area in protected do
		local remaining: { Rect } = {}
		for _, piece in diggable do
			local inside = intersect(piece, area)
			for _, rest in if inside then subtract(piece, inside) else { piece } do
				table.insert(remaining, rest)
			end
		end
		diggable = remaining
	end

	return diggable
end

-- O chão do place dentro das áreas protegidas, sem repetir trecho onde elas se sobrepõem
local function findFixed(ground: Rect, protected: { Rect }): { Rect }
	local fixed: { Rect } = {}
	local remaining = { ground }
	for _, area in protected do
		local outside: { Rect } = {}
		for _, piece in remaining do
			local inside = intersect(piece, area)
			if inside then
				table.insert(fixed, inside)
			end
			for _, rest in if inside then subtract(piece, inside) else { piece } do
				table.insert(outside, rest)
			end
		end
		remaining = outside
	end

	return fixed
end

local function createPart(name: string, rect: Rect, top: number, height: number): Part
	local center = (rect.min + rect.max) / 2
	local size = rect.max - rect.min

	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = Vector3.new(size.X, height, size.Y)
	part.Position = Vector3.new(center.X, top - height / 2, center.Y)

	return part
end

-- Pedaços alinhados à grade do mapa, e não ao retângulo, todos dentro dele
local function splitChunks(rect: Rect): { Rect }
	local chunks: { Rect } = {}
	local first = (rect.min / CHUNK_LENGTH):Floor()
	local last = (rect.max / CHUNK_LENGTH):Ceil() - Vector2.one
	for x = first.X, last.X do
		for z = first.Y, last.Y do
			local corner = Vector2.new(x, z) * CHUNK_LENGTH
			local chunk =
				intersect(rect, { min = corner, max = corner + Vector2.one * CHUNK_LENGTH })
			if chunk then
				table.insert(chunks, chunk)
			end
		end
	end

	return chunks
end

-- A camada de cima tem a aparência do chão que estava ali; as outras são de terra
local function createStrips(ground: BasePart, rect: Rect, mound: Instance)
	for _, chunk in splitChunks(rect) do
		for layer = 0, FLOOR.Layers - 1 do
			local strip = createPart("DirtStrip", chunk, -layer * SIZE, SIZE)
			strip.Color = if layer == 0 then ground.Color else MOUND.Color
			strip.Material = if layer == 0 then ground.Material else MOUND.Material
			strip:AddTag(MOUND.StripTag)
			strip:AddTag(FLOOR.Tag)
			strip.Parent = mound
		end
	end
end

-- Como as faixas: a aparência do chão só no primeiro bloco, porque a lateral pode ficar à vista
local function createFixed(ground: BasePart, rect: Rect, parent: Instance)
	local top = createPart("FixedGround", rect, 0, SIZE)
	top.Color = ground.Color
	top.Material = ground.Material
	top.Parent = parent

	local body = createPart("FixedGround", rect, -SIZE, DEPTH - SIZE)
	body.Color = MOUND.Color
	body.Material = MOUND.Material
	body.Parent = parent
end

-- Só embaixo do chão: um mapa pode ter o vazio em volta dele
local function createBedrock(rect: Rect, parent: Instance)
	local bedrock = createPart("Bedrock", rect, -DEPTH, FLOOR.BedrockThickness)
	bedrock.Color = FLOOR.BedrockColor
	bedrock.Material = FLOOR.BedrockMaterial
	bedrock.Parent = parent
end

-- Leva o pé da peça até bottom, sem mexer no topo
local function stretchDown(part: BasePart, bottom: number)
	local top = part.Position.Y + part.Size.Y / 2
	part.Size = Vector3.new(part.Size.X, top - bottom, part.Size.Z)
	part.Position = Vector3.new(part.Position.X, (top + bottom) / 2, part.Position.Z)
end

-- O fundo da ilha vai para baixo da bedrock; as laterais dela e as barreiras, até o pé
local function lowerSurroundings(map: Instance, groundBottom: number)
	local bottom = -DEPTH - FLOOR.BedrockThickness

	local barriers = map:FindFirstChild(FLOOR.BarriersName)
	for _, barrier in if barriers then barriers:GetChildren() else {} do
		if barrier:IsA("BasePart") then
			stretchDown(barrier, bottom)
		end
	end

	local island = map:FindFirstChild(FLOOR.IslandName)
	for _, part in if island then island:GetChildren() else {} do
		if not part:IsA("BasePart") then
			continue
		end
		if part.Name == FLOOR.IslandEdgeName then
			stretchDown(part, bottom)
		else
			part.Position += Vector3.yAxis * (bottom - groundBottom)
		end
	end
end

local function findGrounds(ground: Instance): { BasePart }
	if ground:IsA("BasePart") then
		return { ground }
	end

	local parts: { BasePart } = {}
	for _, part in ground:GetChildren() do
		if part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end

	return parts
end

-- Chamado uma vez por mapa carregado. As faixas vão para o monte, e voltam com ele no fim da partida
function DirtFloorBuilder.build(map: Instance, mound: Instance)
	local ground = map:FindFirstChild(FLOOR.GroundName)
	local grounds: { BasePart } = if ground then findGrounds(ground) else {}
	if not ground or #grounds == 0 then
		warn(`[DirtFloor] o mapa está sem {FLOOR.GroundName}: o chão não pode ser cavado`)
		return
	end

	-- Persistent, como o monte: quem está longe também precisa do apoio
	local base = Instance.new("Model")
	base.Name = "FloorBase"
	base.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

	local protected = findProtected(map)
	for _, part in grounds do
		local area = getRect(part)
		createBedrock(area, base)
		for _, rect in findFixed(area, protected) do
			createFixed(part, rect, base)
		end
		-- Nos laguinhos, a borda arredondada cai dentro da área protegida
		for _, rect in findDiggable(snapNearest(area), protected) do
			createStrips(part, rect, mound)
		end
	end
	base.Parent = map

	lowerSurroundings(map, grounds[1].Position.Y - grounds[1].Size.Y / 2)
	-- Só agora, para o jogo nunca ficar sem chão
	ground:Destroy()
end

return table.freeze(DirtFloorBuilder)
