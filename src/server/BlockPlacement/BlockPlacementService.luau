--!strict
-- Regra da colocação: valida cada pedido e abre a obra, que só vira peça com os hits do martelo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockInventoryService = require(script.Parent.BlockInventoryService)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementModule = require(ReplicatedStorage.Shared.Modules.BlockPlacementModule)
local Builder = require(script.Parent.Builder)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionService = require(script.Parent.Parent.Construction.ConstructionService)
local ConstructionSiteService =
	require(script.Parent.Parent.ConstructionSite.ConstructionSiteService)
local MovementTrail = require(script.Parent.MovementTrail)
local PlacedRegistry = require(script.Parent.PlacedRegistry)
local RepairService = require(script.Parent.Parent.Repair.RepairService)

export type Response = { Success: boolean, Message: string }
-- A intenção do client, com tipos e valores já validados
export type Order = {
	construction: ConstructionConfig.Construction,
	point: Vector3,
	yaw: number,
	target: BasePart?,
}
export type BuildObserver = (player: Player, constructionId: ConstructionConfig.Id) -> ()
-- Quem posiciona sem ser jogador, como um bot
export type Stand = { character: Model, head: BasePart }

local MAXIMUM_DISTANCE = BlockPlacementConfig.Range + BlockPlacementConfig.RangeTolerance
-- A folga de um encaixe já feito vale sempre aqui
local SNAP_REACH = table.freeze({
	pull = BlockPlacementConfig.SnapPull + BlockPlacementConfig.SnapRelease,
	angle = BlockPlacementConfig.SnapAngle + BlockPlacementConfig.SnapAngleRelease,
	edge = BlockPlacementConfig.FloorEdgeReach + BlockPlacementConfig.SnapRelease,
})

local nextPlaceTimes: { [Player]: number } = {}
local buildObservers: { BuildObserver } = {}

local BlockPlacementService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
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

function BlockPlacementService.init()
	PlacedRegistry.init()
	MovementTrail.init()

	Players.PlayerRemoving:Connect(function(player)
		nextPlaceTimes[player] = nil
	end)
end

-- Avisa quem posicionou cada obra. A peça pronta é avisada pelo ConstructionSiteService
function BlockPlacementService.observeBuild(observer: BuildObserver)
	table.insert(buildObservers, observer)
end

-- Construções, arames e obras
function BlockPlacementService.removeAll()
	RepairService.stopAll()
	ConstructionSiteService.removeAll()
	PlacedRegistry.removeAll()
end

-- Nada aqui pode pausar a thread: o teto e o estoque são conferidos e gastos de uma vez
function BlockPlacementService.place(player: Player, order: Order): Response
	local character, head = Builder.find(player)
	if not character or not head then
		return reject("You can't build right now")
	end

	if not Builder.hasDrawn(player, character) then
		return reject("Still drawing your hammer")
	end

	if not takeRequestSlot(player) then
		return reject("Building too fast")
	end

	if PlacedRegistry.isFull() then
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

	ConstructionSiteService.open(player, {
		construction = construction,
		cframe = cframe,
		point = order.point,
	})
	for _, observer in buildObservers do
		observer(player, construction.Id)
	end

	return { Success = true, Message = "Placed" }
end

-- A obra de quem não é jogador, como um bot: o martelo, o intervalo e a terra ficam com quem chama, e o
-- lugar e o teto são conferidos aqui, pela mesma regra. Retorna a obra, ou nil se o pedido não vale
function BlockPlacementService.placeAs(
	owner: ConstructionService.Owner,
	stand: Stand,
	order: Order
): BasePart?
	if PlacedRegistry.isFull() then
		return nil
	end

	local cframe, problem = BlockPlacementModule.evaluate({
		character = stand.character,
		head = stand.head,
		construction = order.construction,
		point = order.point,
		yaw = order.yaw,
		target = order.target,
		reach = SNAP_REACH,
		maxDistance = MAXIMUM_DISTANCE,
	})
	if problem or not cframe then
		return nil
	end

	return ConstructionSiteService.openAs(owner, {
		construction = order.construction,
		cframe = cframe,
		point = order.point,
	})
end

return table.freeze(BlockPlacementService)
