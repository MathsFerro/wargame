--!strict
-- Regra da colocação: valida cada pedido e cria o bloco.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockGridModule = require(ReplicatedStorage.Shared.Modules.BlockGridModule)
local BlockInventoryService = require(script.Parent.BlockInventoryService)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementModule = require(ReplicatedStorage.Shared.Modules.BlockPlacementModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DirtBlockFactory = require(script.Parent.Parent.DestructibleBlock.DirtBlockFactory)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)

export type Response = { Success: boolean, Message: string }
export type BuildObserver = (player: Player) -> ()

local MINIMUM_DRAW_AGE = BlockPlacementConfig.DrawDuration - BlockPlacementConfig.DrawTolerance
local MAXIMUM_DISTANCE = BlockPlacementConfig.Range + BlockPlacementConfig.RangeTolerance

local nextPlaceTimes: { [Player]: number } = {}
local placedFolder = Instance.new("Folder")
local placedCount = 0
local placedObserver: ((position: Vector3) -> ())? = nil
local buildObservers: { BuildObserver } = {}

local BlockPlacementService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

-- Retorna o personagem vivo que está com o bloco na mão, e a cabeça dele
local function findBuilder(player: Player): (Model?, BasePart?)
	local character, head = CharacterModule.findAlive(player)
	if not character or not character:FindFirstChild(BlockPlacementConfig.ToolName) then
		return nil, nil
	end

	if CharacterModule.hasSeveralTools(character) then
		return nil, nil
	end

	return character, head
end

-- Vale para pedidos aceitos ou não, o que também limita o custo das consultas
local function takeRequestSlot(player: Player): boolean
	local now = os.clock()
	local nextPlaceTime = nextPlaceTimes[player] or now
	if now < nextPlaceTime - BlockPlacementConfig.IntervalTolerance then
		return false
	end

	-- Somar ao horário previsto impede que a tolerância aumente a cadência média
	nextPlaceTimes[player] = math.max(nextPlaceTime, now) + BlockPlacementConfig.PlaceInterval

	return true
end

-- O atributo só replica quando muda, ou seja, ao atingir ou sair do teto
local function setPlacedCount(count: number)
	placedCount = count
	local isLimitReached = count >= BlockPlacementConfig.MaxPlacedBlocks
	workspace:SetAttribute(BlockPlacementConfig.LimitReachedAttribute, isLimitReached)
end

local function createBlock(cell: Vector3)
	local block = DirtBlockFactory.create(BlockGridModule.toPosition(cell))
	setPlacedCount(placedCount + 1)
	block.Destroying:Once(function()
		setPlacedCount(placedCount - 1)
	end)
	block.Parent = placedFolder

	if placedObserver then
		placedObserver(block.Position)
	end
end

function BlockPlacementService.init()
	placedFolder.Name = "PlacedBlocks"
	placedFolder.Parent = workspace
	setPlacedCount(placedCount)

	Players.PlayerRemoving:Connect(function(player)
		nextPlaceTimes[player] = nil
	end)
end

function BlockPlacementService.observePlaced(observer: (position: Vector3) -> ())
	placedObserver = observer
end

-- Avisa quem colocou cada bloco aceito
function BlockPlacementService.observeBuild(observer: BuildObserver)
	table.insert(buildObservers, observer)
end

-- Tira o bloco da mão quando o estoque acaba, para todos que veem o personagem
function BlockPlacementService.setHeldBlockVisible(player: Player, isVisible: boolean)
	-- Guardada, a ferramenta fica na mochila; na mão, no personagem
	local containers: { Instance? } = { player.Character, player:FindFirstChildOfClass("Backpack") }
	for _, container in containers do
		local tool = container:FindFirstChild(BlockPlacementConfig.ToolName)
		local handle = if tool then tool:FindFirstChild("Handle") else nil
		if handle and handle:IsA("BasePart") then
			handle.Transparency = if isVisible then 0 else 1
		end
	end
end

-- cell e point já chegam com tipo e valores validados pelo controller.
-- Nada aqui pode pausar a thread: o teto e o estoque são conferidos e gastos de uma vez
function BlockPlacementService.place(player: Player, cell: Vector3, point: Vector3): Response
	local character, head = findBuilder(player)
	if not character or not head then
		return reject("You can't build right now")
	end

	if not DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE) then
		return reject("Still drawing your block")
	end

	if not takeRequestSlot(player) then
		return reject("Building too fast")
	end

	if placedCount >= BlockPlacementConfig.MaxPlacedBlocks then
		return reject("Server block limit reached")
	end

	local problem = BlockPlacementModule.findProblem({
		character = character,
		head = head,
		cell = cell,
		point = point,
		maxDistance = MAXIMUM_DISTANCE,
		jumpTolerance = BlockPlacementConfig.JumpTolerance,
	})
	if problem then
		return reject(problem)
	end

	if not BlockInventoryService.spend(player) then
		return reject("No blocks left")
	end

	createBlock(cell)
	for _, observer in buildObservers do
		observer(player)
	end

	return { Success = true, Message = "Block placed" }
end

return table.freeze(BlockPlacementService)
