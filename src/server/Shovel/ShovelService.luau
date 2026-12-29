--!strict
-- Regra da pá: valida cada golpe, em um bloco, na pilha de terra, em uma caixa ou em um inimigo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local BlockInventoryService = require(script.Parent.Parent.BlockPlacement.BlockInventoryService)
local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local DeathCamService = require(script.Parent.Parent.DeathCam.DeathCamService)
local DeployableBoxModule = require(ReplicatedStorage.Shared.Modules.DeployableBoxModule)
local DeployableBoxService = require(script.Parent.Parent.DeployableBox.DeployableBoxService)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local DirtBoxService = require(script.Parent.Parent.DirtBox.DirtBoxService)
local DirtMoundService = require(script.Parent.Parent.DestructibleBlock.DirtMoundService)
local DirtPileModule = require(ReplicatedStorage.Shared.Modules.DirtPileModule)
local DirtPileService = require(script.Parent.Parent.DirtPile.DirtPileService)
local DirtStripModule = require(ReplicatedStorage.Shared.Modules.DirtStripModule)
local DrawService = require(script.Parent.Parent.Equipment.DrawService)
local KillFeedService = require(script.Parent.Parent.KillFeed.KillFeedService)
local MeleeRayModule = require(ReplicatedStorage.Shared.Modules.MeleeRayModule)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

export type Response = {
	Success: boolean,
	Message: string,
	Hit: CombatFeedbackService.Hit?, -- dano causado em um inimigo (bloco não conta)
}
export type SwingObserver = (player: Player) -> ()
export type SwingHitObserver = (player: Player) -> ()

type DirtPileSwing = {
	player: Player,
	character: Model,
	head: BasePart,
	part: BasePart,
	point: Vector3,
	pile: Model,
}

type BoxSwing = {
	player: Player,
	character: Model,
	head: BasePart,
	part: BasePart,
	point: Vector3,
	box: Model,
}

local MINIMUM_DRAW_AGE = ShovelConfig.DrawDuration - ShovelConfig.DrawTolerance

local nextSwingTimes: { [Player]: number } = {}
local swingHitObservers: { SwingHitObserver } = {}
local nextAirSwingTimes: { [Player]: number } = {}
local swingObservers: { SwingObserver } = {}

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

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

-- A primeira peça no caminho até o ponto. O raio passa por ele sem desviar, para não cair no
-- vizinho perto da divisa
local function castToPoint(character: Model, from: Vector3, point: Vector3): RaycastResult?
	raycastParams.FilterDescendantsInstances = { character }
	local toPoint = point - from
	-- O ponto fica na superfície, e o raio precisa passar dele para atingi-la
	local direction = toPoint + toPoint.Unit * ShovelConfig.AimRayOvershoot

	return MeleeRayModule.cast(raycastParams, from, direction)
end

local function findSeenPart(character: Model, from: Vector3, point: Vector3): BasePart?
	local result = castToPoint(character, from, point)

	return if result then result.Instance else nil
end

-- Só vale se o raio chegar ao próprio bloco: nada na frente e nenhum golpe no ar
local function canSee(character: Model, from: Vector3, point: Vector3, block: BasePart): boolean
	return findSeenPart(character, from, point) == block
end

local function isPointInReach(head: BasePart, part: BasePart, point: Vector3): boolean
	return isPointOnBlock(part, point)
		and (point - head.Position).Magnitude
			<= ShovelConfig.Range + ShovelConfig.RangeTolerance
end

-- O ponto visto pelo client fica para trás de um alvo em movimento: o alcance e a visão são
-- conferidos até onde a peça está no server
local function canReachCharacter(
	attacker: Model,
	head: BasePart,
	part: BasePart,
	target: Model
): boolean
	local toPart = part.Position - head.Position
	if toPart.Magnitude > ShovelConfig.Range + ShovelConfig.CharacterRangeTolerance then
		return false
	end

	raycastParams.FilterDescendantsInstances = { attacker }
	-- O arame em volta do alvo não pode fazer o golpe no corpo ser recusado
	local result = MeleeRayModule.cast(raycastParams, head.Position, toPart, true)

	return result ~= nil and result.Instance:IsDescendantOf(target)
end

-- Só partes do corpo de um inimigo vivo: acessórios e itens na mão não contam
local function findEnemy(player: Player, part: BasePart): (Humanoid?, Model?)
	local model = part.Parent
	if not model or not model:IsA("Model") or not model:IsDescendantOf(workspace) then
		return nil, nil
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or CharacterDamageModule.isAlly(player, model) then
		return nil, nil
	end

	return humanoid, model
end

-- Somar ao horário previsto impede que a tolerância aumente a cadência média
local function acceptSwingHit(player: Player)
	local now = os.clock()
	nextSwingTimes[player] = math.max(nextSwingTimes[player] or now, now)
		+ ShovelConfig.SwingInterval
	for _, observer in swingHitObservers do
		observer(player)
	end
end

-- O golpe já validado e contado na cadência
local function strikeBlock(player: Player, block: BasePart): Response
	-- A pá quebra o bloco de terra em um golpe; a construção perde um tanto por golpe
	local isConstruction = BlockHealthModule.isConstruction(block)
	local damage = if isConstruction then ConstructionConfig.ShovelDamage else BlockConfig.MaxHealth
	local response = DestructibleBlockService.applyDamage(block, damage, true, player)
	-- Só terra repõe o estoque; a construção devolve pelo ConstructionService
	if isConstruction then
		return response
	end

	if response.Success then
		BlockInventoryService.add(player, BlockPlacementConfig.BlocksPerDig)
	end
	if response.HasBroken then
		StatsService.reportBlockDestroyed(player)
	end

	return response
end

local function hitBlock(
	player: Player,
	character: Model,
	head: BasePart,
	block: BasePart,
	point: Vector3
): Response
	if not DestructibleBlockService.canBeDamaged(block) then
		return { Success = false, Message = "This block can't be damaged" }
	end

	if
		not isPointInReach(head, block, point)
		or not canSee(character, head.Position, point, block)
	then
		return { Success = false, Message = "Block out of reach" }
	end

	acceptSwingHit(player)

	return strikeBlock(player, block)
end

-- Terra do monte: vale o que o raio do server encontra no ponto. A faixa mirada pode já ter sido
-- recortada por outro jogador, e então a peça enviada nem chega
local function hitMound(player: Player, character: Model, head: BasePart, point: Vector3): Response
	local isInRange = (point - head.Position).Magnitude
		<= ShovelConfig.Range + ShovelConfig.RangeTolerance
	local result = if isInRange then castToPoint(character, head.Position, point) else nil
	if not result or (result.Position - point).Magnitude > ShovelConfig.HitPointTolerance then
		return { Success = false, Message = "Block out of reach" }
	end

	local part = result.Instance
	if DirtStripModule.isStrip(part) then
		acceptSwingHit(player)
		local block = DirtMoundService.carveStruck(part, result.Position, result.Normal)

		return strikeBlock(player, block)
	end

	if BlockHealthModule.isConstruction(part) then
		return { Success = false, Message = "Nothing to hit" }
	end

	return hitBlock(player, character, head, part, point)
end

-- A pilha não tem vida: o golpe só repõe o estoque
local function hitDirtPile(swing: DirtPileSwing): Response
	if not DirtPileService.canDig(swing.player, swing.pile) then
		return { Success = false, Message = "That's the enemy dirt pile" }
	end

	local seen = if isPointInReach(swing.head, swing.part, swing.point)
		then findSeenPart(swing.character, swing.head.Position, swing.point)
		else nil
	-- As peças se sobrepõem na vista: vale qualquer uma da mesma pilha
	if not seen or DirtPileModule.findPile(seen) ~= swing.pile then
		return { Success = false, Message = "Dirt pile out of reach" }
	end

	acceptSwingHit(swing.player)
	DirtPileService.dig(swing.player, swing.point)

	return { Success = true, Message = "Dirt collected" }
end

-- Inimigo danifica a caixa; o time dono só golpeia a Caixa de Terra, para pegar terra
local function hitBox(swing: BoxSwing): Response
	local isEnemyBox = DeployableBoxService.canDamage(swing.box, swing.player)
	if not isEnemyBox and not DirtBoxService.canDig(swing.player, swing.box) then
		return { Success = false, Message = "That's your team's box" }
	end

	local seen = if isPointInReach(swing.head, swing.part, swing.point)
		then findSeenPart(swing.character, swing.head.Position, swing.point)
		else nil
	if not seen or DeployableBoxModule.find(seen) ~= swing.box then
		return { Success = false, Message = "Box out of reach" }
	end

	acceptSwingHit(swing.player)
	if not isEnemyBox then
		DirtBoxService.dig(swing.player, swing.box, swing.point)
		return { Success = true, Message = "Dirt collected" }
	end

	-- Como golpear um inimigo, encerra a proteção ao nascer
	CharacterDamageModule.endSpawnProtection(swing.character)
	DeployableBoxService.damage(swing.box, swing.player)

	return { Success = true, Message = "Box hit" }
end

local function hitEnemy(player: Player, character: Model, head: BasePart, part: BasePart): Response
	local humanoid, target = findEnemy(player, part)
	if not humanoid or not target then
		return { Success = false, Message = "Nothing to hit" }
	end

	if not canReachCharacter(character, head, part, target) then
		return { Success = false, Message = "Enemy out of reach" }
	end

	acceptSwingHit(player)
	-- Como o tiro, atacar um inimigo encerra a proteção ao nascer
	CharacterDamageModule.endSpawnProtection(character)

	local result = CharacterDamageModule.apply(humanoid, ShovelConfig.Damage)
	StatsService.reportDamage(player, target, result.Damage)
	if result.IsElimination then
		KillFeedService.reportKill(player, target, ShovelConfig.ToolName)
		StatsService.reportKill(player, target, ShovelConfig.ToolName, false) -- a pá não tem headshot
		DeathCamService.reportElimination(player, target)
	end

	local hit: CombatFeedbackService.Hit? = nil
	if result.HasHit then
		hit = {
			Target = target,
			-- A peça como está no server, e não o ponto enviado pelo client
			Position = part.Position,
			Damage = result.Damage,
			IsHeadshot = false, -- a pá não tem acerto na cabeça
			IsElimination = result.IsElimination,
			IsShielded = result.IsShielded,
			HasBrokenShield = result.HasBrokenShield,
		}
	end

	return { Success = true, Message = "Enemy hit", Hit = hit }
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

-- Cadência própria: o golpe que acerta algo chega à parte, por ShovelService.hit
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

-- part e point já chegam com tipo e valores validados pelo controller. part é nil se a peça mirada
-- já não existe no server
function ShovelService.hit(player: Player, part: BasePart?, point: Vector3): Response
	local character, head = findDigger(player)
	if not character or not head then
		return { Success = false, Message = "You can't dig right now" }
	end

	if not DrawService.isDrawn(player, character, MINIMUM_DRAW_AGE) then
		return { Success = false, Message = "Still drawing your shovel" }
	end

	local now = os.clock()
	if now < (nextSwingTimes[player] or now) - ShovelConfig.SwingIntervalTolerance then
		return { Success = false, Message = "Swinging too fast" }
	end

	if not part or DirtStripModule.isStrip(part) then
		return hitMound(player, character, head, point)
	end

	if CharacterDamageModule.findHumanoid(part) then
		return hitEnemy(player, character, head, part)
	end

	local box = DeployableBoxModule.find(part)
	if box then
		return hitBox({
			player = player,
			character = character,
			head = head,
			part = part,
			point = point,
			box = box,
		})
	end

	local pile = DirtPileModule.findPile(part)
	if pile then
		return hitDirtPile({
			player = player,
			character = character,
			head = head,
			part = part,
			point = point,
			pile = pile,
		})
	end

	return hitBlock(player, character, head, part, point)
end

return table.freeze(ShovelService)
