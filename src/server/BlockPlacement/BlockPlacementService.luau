--!strict
-- Regra da colocação: valida cada pedido e cria a construção.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockInventoryService = require(script.Parent.BlockInventoryService)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementModule = require(ReplicatedStorage.Shared.Modules.BlockPlacementModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionService = require(script.Parent.Parent.Construction.ConstructionService)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local MovementTrail = require(script.Parent.MovementTrail)

export type Response = { Success: boolean, Message: string }
-- A intenção do client, com tipos e valores já validados
export type Order = {
	construction: ConstructionConfig.Construction,
	point: Vector3,
	yaw: number,
	target: BasePart?,
}
export type BuildObserver = (player: Player, constructionId: ConstructionConfig.Id) -> ()

local MINIMUM_DRAW_AGE = BlockPlacementConfig.DrawDuration - BlockPlacementConfig.DrawTolerance
local MAXIMUM_DISTANCE = BlockPlacementConfig.Range + BlockPlacementConfig.RangeTolerance
-- A folga de um encaixe já feito vale sempre aqui
local SNAP_REACH = table.freeze({
	pull = BlockPlacementConfig.SnapPull + BlockPlacementConfig.SnapRelease,
	angle = BlockPlacementConfig.SnapAngle + BlockPlacementConfig.SnapAngleRelease,
})

local nextPlaceTimes: { [Player]: number } = {}
local placedFolder = Instance.new("Folder")
local placedCount = 0
local placedObserver: ((position: Vector3) -> ())? = nil
local buildObservers: { BuildObserver } = {}

local BlockPlacementService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

-- Retorna o personagem vivo que está com o martelo na mão, e a cabeça dele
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

local function addToWorld(block: BasePart, base: Vector3)
	setPlacedCount(placedCount + 1)
	block.Destroying:Once(function()
		setPlacedCount(placedCount - 1)
	end)
	block.Parent = placedFolder

	if placedObserver then
		placedObserver(base)
	end
end

function BlockPlacementService.init()
	placedFolder.Name = "PlacedBlocks"
	placedFolder.Parent = workspace
	setPlacedCount(placedCount)
	MovementTrail.init()

	Players.PlayerRemoving:Connect(function(player)
		nextPlaceTimes[player] = nil
	end)
end

function BlockPlacementService.observePlaced(observer: (position: Vector3) -> ())
	placedObserver = observer
end

-- Avisa quem construiu cada peça aceita
function BlockPlacementService.observeBuild(observer: BuildObserver)
	table.insert(buildObservers, observer)
end

-- Construções e arames. O contador do teto desce pelo Destroying de cada um
function BlockPlacementService.removeAll()
	for _, block in placedFolder:GetChildren() do
		block:Destroy()
	end
end

-- Nada aqui pode pausar a thread: o teto e o estoque são conferidos e gastos de uma vez
function BlockPlacementService.place(player: Player, order: Order): Response
	local character, head = findBuilder(player)
	if not character or not head then
		return reject("You can't build right now")
	end

	if not DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE) then
		return reject("Still drawing your hammer")
	end

	if not takeRequestSlot(player) then
		return reject("Building too fast")
	end

	if placedCount >= BlockPlacementConfig.MaxPlacedBlocks then
		return reject("Server block limit reached")
	end

	local construction = order.construction
	local cframe, problem = BlockPlacementModule.evaluate({
		character = character,
		head = head,
		construction = construction,
		point = order.point,
		yaw = order.yaw,
		target = order.target,
		reach = SNAP_REACH,
		maxDistance = MAXIMUM_DISTANCE,
		jumpTolerance = BlockPlacementConfig.JumpTolerance,
		drift = MovementTrail.getDrift(player),
	})
	if problem or not cframe then
		return reject(problem or "Out of reach")
	end

	if not BlockInventoryService.spend(player, construction.Cost) then
		return reject("Not enough dirt")
	end

	local block = ConstructionService.create(player, construction, cframe)
	-- A fumaça sai no pé da peça
	addToWorld(block, cframe.Position - Vector3.yAxis * construction.Size.Y / 2)
	for _, observer in buildObservers do
		observer(player, construction.Id)
	end

	return { Success = true, Message = "Built" }
end

return table.freeze(BlockPlacementService)
