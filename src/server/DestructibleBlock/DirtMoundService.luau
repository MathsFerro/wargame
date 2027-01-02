--!strict
-- O monte pré-montado no place. Recorta das faixas os blocos atingidos: cada um vira um bloco de
-- terra comum, e o resto da faixa continua em peças maiores. A própria faixa é o registro do que
-- está intacto. Quem chama já validou o golpe.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local DirtBlockFactory = require(script.Parent.DirtBlockFactory)
local DirtFloorBuilder = require(script.Parent.DirtFloorBuilder)
local DirtStripModule = require(ReplicatedStorage.Shared.Modules.DirtStripModule)
local MapConfig = require(ReplicatedStorage.Shared.MapConfig)

local SIZE = BlockConfig.BlockSize
local MOUND = BlockConfig.Mound
local GRID_TOLERANCE = 1e-3
-- Primeira e última célula da terra inteira, com a do chão, abaixo de Y = 0
local MOUND_FIRST =
	Vector3.new(-MOUND.BlockCount.X / 2, -BlockConfig.Floor.Layers, -MOUND.BlockCount.Z / 2)
local MOUND_LAST = Vector3.new(MOUND.BlockCount.X / 2, MOUND.BlockCount.Y, MOUND.BlockCount.Z / 2)
	- Vector3.one

-- Retângulo de células de uma camada, com as pontas incluídas
type Area = { first: Vector3, last: Vector3 }

-- Cópia do monte como foi carregado, guardada fora do mundo
local intactMound: Instance? = nil
-- Se alguma faixa já foi recortada desde a última cópia
local isCarved = false

local DirtMoundService = {}

local function getArea(strip: BasePart): Area
	local inset = Vector3.one * (SIZE / 2)

	return {
		first = BlockGridModule.toCell(strip.Position - strip.Size / 2 + inset),
		last = BlockGridModule.toCell(strip.Position + strip.Size / 2 - inset),
	}
end

local function isWholeCells(value: Vector3): boolean
	local cells = value / SIZE

	return (cells - (cells + Vector3.one / 2):Floor()).Magnitude <= GRID_TOLERANCE
end

local function isOnGrid(strip: BasePart): boolean
	if
		strip.CFrame.Rotation ~= CFrame.identity
		or math.abs(strip.Size.Y - SIZE) > GRID_TOLERANCE
	then
		return false
	end

	if not isWholeCells(strip.Size) or not isWholeCells(strip.Position - strip.Size / 2) then
		return false
	end

	local area = getArea(strip)

	return area.first:Max(MOUND_FIRST) == area.first and area.last:Min(MOUND_LAST) == area.last
end

-- O que sobra da área sem as células retiradas: as fileiras em Z são percorridas em trechos
-- contínuos em X, e trechos iguais em fileiras seguidas viram uma peça só
local function findLeftovers(area: Area, removed: { [Vector3]: boolean }): { Area }
	local leftovers: { Area } = {}
	local open: { [number]: Area } = {} -- pelo X inicial, as que chegaram à fileira anterior
	local layer = area.first.Y

	for z = area.first.Z, area.last.Z do
		local reached: { [number]: Area } = {}
		local x = area.first.X
		while x <= area.last.X do
			if removed[Vector3.new(x, layer, z)] then
				x += 1
				continue
			end

			local start = x
			while x <= area.last.X and not removed[Vector3.new(x, layer, z)] do
				x += 1
			end

			local piece = open[start]
			if piece and piece.last.X == x - 1 then
				piece.last = Vector3.new(x - 1, layer, z)
			else
				piece =
					{ first = Vector3.new(start, layer, z), last = Vector3.new(x - 1, layer, z) }
				table.insert(leftovers, piece)
			end
			reached[start] = piece
		end
		open = reached
	end

	return leftovers
end

local function createPiece(strip: BasePart, area: Area)
	local piece = strip:Clone()
	piece.Size = (area.last - area.first + Vector3.one) * SIZE
	piece.Position = (
		BlockGridModule.toPosition(area.first) + BlockGridModule.toPosition(area.last)
	) / 2
	piece.Parent = strip.Parent
end

local function createBlock(strip: BasePart, cell: Vector3, carvedAt: number): Part
	local block = DirtBlockFactory.create(BlockGridModule.toPosition(cell), strip)
	block:SetAttribute(MOUND.CarvedAtAttribute, carvedAt)
	block.Parent = strip.Parent

	return block
end

-- Troca a faixa pelas peças que sobram sem as células retiradas
local function replaceStrip(strip: BasePart, removed: { [Vector3]: boolean })
	for _, area in findLeftovers(getArea(strip), removed) do
		createPiece(strip, area)
	end
	strip:Destroy()
end

-- cells precisam estar dentro da faixa. Os blocos e as sobras são criados antes de a faixa sumir,
-- para armas e caixas apoiadas nela não ficarem sem apoio
local function carve(strip: BasePart, cells: { Vector3 }): { Part }
	if #cells == 0 then
		return {}
	end

	-- Todo recorte passa por aqui: pá, tiro e granada
	isCarved = true
	local carvedAt = Workspace:GetServerTimeNow()
	local removed: { [Vector3]: boolean } = {}
	local blocks: { Part } = {}
	for _, cell in cells do
		removed[cell] = true
		table.insert(blocks, createBlock(strip, cell, carvedAt))
	end

	replaceStrip(strip, removed)

	return blocks
end

-- Recorta o bloco atingido por um raio do server
function DirtMoundService.carveStruck(strip: BasePart, point: Vector3, normal: Vector3): Part
	local area = getArea(strip)
	-- O limite cobre um acerto bem na quina
	local cell = BlockGridModule.toStruckCell(point, normal):Max(area.first):Min(area.last)

	return carve(strip, { cell })[1]
end

-- Recorta os blocos da faixa com o centro a até radius da posição
function DirtMoundService.carveSphere(strip: BasePart, center: Vector3, radius: number): { Part }
	local area = getArea(strip)
	local reach = Vector3.one * radius
	local first = BlockGridModule.toCell(center - reach):Max(area.first)
	local last = BlockGridModule.toCell(center + reach):Min(area.last)

	local cells = {}
	for x = first.X, last.X do
		for z = first.Z, last.Z do
			local cell = Vector3.new(x, area.first.Y, z)
			if (BlockGridModule.toPosition(cell) - center).Magnitude <= radius then
				table.insert(cells, cell)
			end
		end
	end

	return carve(strip, cells)
end

-- Troca o monte cavado, com os blocos recortados dentro dele, por uma cópia intacta
function DirtMoundService.restore()
	local template = intactMound
	if not template or not isCarved then
		return
	end
	isCarved = false

	local mound = Workspace:FindFirstChild(MOUND.ModelName)
	if mound then
		mound:Destroy()
	end
	template:Clone().Parent = Workspace
end

-- Adota o monte que está no Workspace, a cada mapa carregado. Uma faixa fora da grade perde a tag
-- e fica como cenário, sem poder ser cavada
function DirtMoundService.load()
	intactMound = nil
	isCarved = false

	local mound = Workspace:FindFirstChild(MOUND.ModelName)
	if not mound then
		warn(`[DirtMound] Workspace.{MOUND.ModelName} não existe: o jogo está sem o monte`)
		return
	end

	-- Antes da cópia, para o chão voltar inteiro junto com o monte
	local map = Workspace:FindFirstChild(MapConfig.FolderName)
	if map then
		DirtFloorBuilder.build(map, mound)
	end

	for _, strip in CollectionService:GetTagged(MOUND.StripTag) do
		-- Cópias guardadas fora do monte, como as de um mapa anterior, ficam como estão
		if not strip:IsDescendantOf(mound) then
			continue
		end

		if not strip:IsA("BasePart") or not isOnGrid(strip) then
			warn(`[DirtMound] faixa fora da grade: {strip:GetFullName()}`)
			strip:RemoveTag(MOUND.StripTag)
		end

		-- Como os blocos: a terra do mapa não faz sombra. As peças recortadas herdam
		if strip:IsA("BasePart") then
			strip.CastShadow = false
		end
	end

	for _, child in mound:GetChildren() do
		if child:IsA("BasePart") and not DirtStripModule.isStrip(child) then
			warn(`[DirtMound] peça sem a tag {MOUND.StripTag}: {child:GetFullName()}`)
		end
	end

	-- Depois das conferências, para a cópia já vir pronta
	intactMound = mound:Clone()
end

return table.freeze(DirtMoundService)
