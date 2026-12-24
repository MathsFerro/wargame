--!strict
-- Regra da pá: entrega a ferramenta e valida cada golpe.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local ShovelFactory = require(script.Parent.ShovelFactory)

export type Response = { Success: boolean, Message: string }

local MINIMUM_DRAW_AGE = ShovelConfig.DrawDuration - ShovelConfig.DrawTolerance

local nextSwingTimes: { [Player]: number } = {}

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

local function giveToExistingPlayer(template: Tool, player: Player)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack or backpack:FindFirstChild(template.Name) then
		return
	end

	local character = player.Character
	if character and character:FindFirstChild(template.Name) then
		return
	end

	template:Clone().Parent = backpack
end

function ShovelService.init()
	-- O Roblox copia o StarterPack para a mochila a cada spawn
	local template = ShovelFactory.create()
	template.Parent = StarterPack

	for _, player in Players:GetPlayers() do
		giveToExistingPlayer(template, player)
	end

	Players.PlayerRemoving:Connect(function(player)
		nextSwingTimes[player] = nil
	end)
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

	-- A pá quebra o bloco em um golpe, qualquer que seja a vida que resta
	return DestructibleBlockService.applyDamage(block, BlockConfig.MaxHealth, true)
end

return table.freeze(ShovelService)
