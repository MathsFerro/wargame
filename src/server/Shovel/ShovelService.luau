--!strict
-- Regra da pá: valida cada golpe.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockInventoryService = require(script.Parent.Parent.BlockPlacement.BlockInventoryService)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

export type Response = { Success: boolean, Message: string }
export type SwingObserver = (player: Player) -> ()
export type SwingHitObserver = (player: Player) -> ()

local MINIMUM_DRAW_AGE = ShovelConfig.DrawDuration - ShovelConfig.DrawTolerance

local nextSwingTimes: { [Player]: number } = {}
local swingHitObservers: { SwingHitObserver } = {}
local nextAirSwingTimes: { [Player]: number } = {}
local swingObservers: { SwingObserver } = {}

-- RespectCanCollide atravessa acessórios, como o raio do client
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local ShovelService = {}

-- Retorna o personagem vivo que está com a pá na mão, e a cabeça dele
local function findDigger(player: Player): (Model?, BasePart?)
	local character, head = CharacterModule.findAlive(player)
	if not character or not character:FindFirstChild(ShovelConfig.ToolName) then
		return nil, nil
	end

	if CharacterModule.hasSeveralTools(character) then
		return nil, nil
	end

	return character, head
end

local function isPointOnBlock(block: BasePart, point: Vector3): boolean
	local offset = block.CFrame:PointToObjectSpace(point)
	local limit = block.Size / 2 + Vector3.one * ShovelConfig.HitPointTolerance

	return math.abs(offset.X) <= limit.X
		and math.abs(offset.Y) <= limit.Y
		and math.abs(offset.Z) <= limit.Z
end

-- Só vale se o raio chegar ao próprio bloco: nada na frente e nenhum golpe no ar.
-- Ele passa pelo ponto sem desviar, para não cair no vizinho perto da divisa
local function canSee(character: Model, from: Vector3, point: Vector3, block: BasePart): boolean
	raycastParams.FilterDescendantsInstances = { character }
	local toPoint = point - from
	-- O ponto fica na superfície, e o raio precisa passar dele para atingi-la
	local direction = toPoint + toPoint.Unit * ShovelConfig.AimRayOvershoot
	local result = workspace:Raycast(from, direction, raycastParams)

	return result ~= nil and result.Instance == block
end

-- Avisa cada golpe aceito
function ShovelService.observeSwingHit(observer: SwingHitObserver)
	table.insert(swingHitObservers, observer)
end

-- Avisa cada golpe dado, mesmo sem acertar nada
function ShovelService.observeSwing(observer: SwingObserver)
	table.insert(swingObservers, observer)
end

function ShovelService.init()
	Players.PlayerRemoving:Connect(function(player)
		nextSwingTimes[player] = nil
		nextAirSwingTimes[player] = nil
	end)
end

-- Cadência própria: o golpe no bloco chega à parte, por ShovelService.hit
function ShovelService.swing(player: Player)
	local character = findDigger(player)
	if not character or not DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE) then
		return
	end

	local now = os.clock()
	local nextSwingTime = nextAirSwingTimes[player] or now
	if now < nextSwingTime - ShovelConfig.SwingIntervalTolerance then
		return
	end

	nextAirSwingTimes[player] = math.max(nextSwingTime, now) + ShovelConfig.SwingInterval
	for _, observer in swingObservers do
		observer(player)
	end
end

-- block e point já chegam com tipo e valores validados pelo controller
function ShovelService.hit(player: Player, block: BasePart, point: Vector3): Response
	local character, head = findDigger(player)
	if not character or not head then
		return { Success = false, Message = "You can't dig right now" }
	end

	if not DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE) then
		return { Success = false, Message = "Still drawing your shovel" }
	end

	if not DestructibleBlockService.canBeDamaged(block) then
		return { Success = false, Message = "This block can't be damaged" }
	end

	local now = os.clock()
	local nextSwingTime = nextSwingTimes[player] or now
	if now < nextSwingTime - ShovelConfig.SwingIntervalTolerance then
		return { Success = false, Message = "Swinging too fast" }
	end

	if
		not isPointOnBlock(block, point)
		or (point - head.Position).Magnitude > ShovelConfig.Range + ShovelConfig.RangeTolerance
		or not canSee(character, head.Position, point, block)
	then
		return { Success = false, Message = "Block out of reach" }
	end

	-- Somar ao horário previsto impede que a tolerância aumente a cadência média
	nextSwingTimes[player] = math.max(nextSwingTime, now) + ShovelConfig.SwingInterval
	for _, observer in swingHitObservers do
		observer(player)
	end

	-- A pá quebra o bloco em um golpe, qualquer que seja a vida que resta
	local response = DestructibleBlockService.applyDamage(block, BlockConfig.MaxHealth, true)
	if response.Success then
		BlockInventoryService.add(player, BlockPlacementConfig.BlocksPerDig)
	end

	return response
end

return table.freeze(ShovelService)
