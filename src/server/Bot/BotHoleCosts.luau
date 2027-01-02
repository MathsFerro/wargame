--!strict
-- Marca onde o chão foi cavado, para os caminhos dos bots evitarem os buracos. Uma marca cobre vários
-- blocos, para não haver uma peça por bloco cavado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)

local HOLES = BotNavigationConfig.Holes
local MARK_LENGTH = HOLES.MarkBlocks * BlockConfig.BlockSize
local DEPTH = BlockConfig.Floor.Layers * BlockConfig.BlockSize

local BotHoleCosts = { Label = "BotHole" }

-- Dentro do monte: as marcas somem com ele quando a terra volta ou o mapa é trocado
local folder: Folder? = nil
local marked: { [Vector3]: boolean } = {}

local function getFolder(): Folder?
	local mound = Workspace:FindFirstChild(BlockConfig.Mound.ModelName)
	if folder and mound and folder.Parent == mound then
		return folder
	end

	marked = {}
	folder = nil
	if mound then
		local created = Instance.new("Folder")
		created.Name = "BotHoles"
		created.Parent = mound
		folder = created
	end

	return folder
end

-- Só abaixo da superfície: o chão em volta do buraco, na mesma marca, continua com o custo normal
local function createMark(mark: Vector3, parent: Instance)
	local height = DEPTH - HOLES.TopGap

	local part = Instance.new("Part")
	part.Name = "Hole"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(MARK_LENGTH, height, MARK_LENGTH)
	part.Position = (mark + Vector3.new(0.5, 0, 0.5)) * MARK_LENGTH
		- Vector3.yAxis * (HOLES.TopGap + height / 2)

	local modifier = Instance.new("PathfindingModifier")
	modifier.Label = BotHoleCosts.Label
	modifier.Parent = part
	part.Parent = parent
end

local function onBlockDestroyed(block: BasePart)
	if BlockHealthModule.isConstruction(block) then
		return
	end

	local cell = BlockGridModule.toCell(block.Position)
	if cell.Y ~= BlockConfig.Floor.TopCell then
		return
	end

	local parent = getFolder()
	local mark =
		Vector3.new(math.floor(cell.X / HOLES.MarkBlocks), 0, math.floor(cell.Z / HOLES.MarkBlocks))
	if not parent or marked[mark] then
		return
	end

	marked[mark] = true
	createMark(mark, parent)
end

function BotHoleCosts.init()
	DestructibleBlockService.observeDestroyed(onBlockDestroyed)
end

return table.freeze(BotHoleCosts)
