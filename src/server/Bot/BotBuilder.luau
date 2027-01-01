--!strict
-- As construções de um bot durante uma vida: de vez em quando, parado e sem nada que o chame, ele troca
-- a arma pelo martelo, posiciona uma obra à frente e bate nela até ficar pronta, uma peça depois da
-- outra. Quem o cria chama Destroy no fim da vida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local BlockPlacementService = require(script.Parent.Parent.BlockPlacement.BlockPlacementService)
local BlockToolFactory = require(script.Parent.Parent.BlockPlacement.BlockToolFactory)
local BotBuildConfig = require(ReplicatedStorage.Shared.BotBuildConfig)
local BotStructures = require(script.Parent.BotStructures)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteService =
	require(script.Parent.Parent.ConstructionSite.ConstructionSiteService)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

export type Options = {
	botId: number,
	teamName: string,
	character: Model,
	root: BasePart,
	head: BasePart,
	weaponTool: Tool,
	-- Chamado quando a arma volta à mão
	onWeaponDrawn: () -> (),
}

-- Uma construção em andamento
type Plan = {
	pieces: { BotBuildConfig.Piece },
	index: number, -- a peça atual
	base: CFrame, -- o pé da primeira peça, virado como ela
	yaw: number,
	site: BasePart, -- a obra da peça atual
	nextStrikeAt: number,
	deadline: number,
}

type State = {
	_options: Options,
	_hammer: Tool,
	_enemyDirection: Vector3,
	_plan: Plan?,
	_nextTryAt: number,
	_wasStopped: boolean, -- a parada atual já teve a chance dela
}

local HIT_INTERVAL = ConstructionSiteConfig.HitInterval
-- Do centro do HumanoidRootPart de um R6 até os pés
local ROOT_HEIGHT = 3

local random = Random.new()

local BotBuilder = {}
BotBuilder.__index = BotBuilder

export type BotBuilder = typeof(setmetatable({} :: State, BotBuilder))

local function pick(range: BotBuildConfig.Range): number
	return random:NextNumber(range.Min, range.Max)
end

local function findEnemyDirection(teamName: string): Vector3
	for _, team in TeamConfig.Teams do
		if team.Name == teamName then
			return team.SpawnDirection
		end
	end

	return Vector3.zAxis
end

local function pickBlueprint(): BotBuildConfig.Blueprint
	local blueprints = BotBuildConfig.Blueprints
	local total = 0
	for _, blueprint in blueprints do
		total += blueprint.Weight
	end

	local roll = random:NextNumber(0, total)
	for _, blueprint in blueprints do
		roll -= blueprint.Weight
		if roll <= 0 then
			return blueprint
		end
	end

	return blueprints[#blueprints]
end

-- O chão perto da altura dos pés: o alto de um morro ou o fundo de um buraco ali não servem
local function findGround(position: Vector3, feetHeight: number): Vector3?
	local probe = BotBuildConfig.GroundProbe
	local result = SceneryModule.castRay(
		Vector3.new(position.X, feetHeight + probe, position.Z),
		-Vector3.yAxis * probe * 2
	)

	return if result then result.Position else nil
end

-- Um lugar plano à frente do bot, de frente para a base inimiga, com um desvio sorteado. Retorna o pé
-- da peça, virado como ela
local function findBase(self: BotBuilder, width: number): (CFrame?, number)
	local root = self._options.root
	local turn = math.rad(random:NextNumber(-BotBuildConfig.MaxYaw, BotBuildConfig.MaxYaw))
	local direction = CFrame.Angles(0, turn, 0) * self._enemyDirection
	-- Com 0, a peça fica virada para -Z
	local yaw = math.atan2(-direction.X, -direction.Z)
	local feetHeight = root.Position.Y - ROOT_HEIGHT
	local ground = findGround(root.Position + direction * BotBuildConfig.Distance, feetHeight)
	if not ground or math.abs(ground.Y - feetHeight) > BotBuildConfig.MaxStep then
		return nil, yaw
	end

	local base = CFrame.new(ground) * CFrame.Angles(0, yaw, 0)
	local reach = width / 2 - BotBuildConfig.EdgeInset
	for _, side in { -reach, reach } do
		local edge = findGround(base * Vector3.new(side, 0, 0), feetHeight)
		if not edge or math.abs(edge.Y - ground.Y) > BotBuildConfig.MaxSlope then
			return nil, yaw
		end
	end

	return base, yaw
end

-- Onde fica o pé de uma peça do conjunto: ao lado ou em cima da primeira
local function getPoint(
	base: CFrame,
	first: BotBuildConfig.Piece,
	piece: BotBuildConfig.Piece
): Vector3
	local firstSize = ConstructionConfig.Catalog[first.Id].Size
	local size = ConstructionConfig.Catalog[piece.Id].Size
	local side = (piece.Side - first.Side) * (firstSize.X + size.X) / 2
	local rise = (piece.Level - first.Level) * firstSize.Y

	return base * Vector3.new(side, rise, 0)
end

-- nil se o lugar não vale: ocupado, sem apoio, fora do alcance ou com o teto do servidor cheio
local function placeSite(
	self: BotBuilder,
	piece: BotBuildConfig.Piece,
	point: Vector3,
	yaw: number
): BasePart?
	local options = self._options
	local site = BlockPlacementService.placeAs(
		{ userId = options.botId, teamName = options.teamName },
		{ character = options.character, head = options.head },
		{ construction = ConstructionConfig.Catalog[piece.Id], point = point, yaw = yaw }
	)
	if site then
		BotStructures.add(options.teamName, site)
	end

	return site
end

-- Prender um item à mão desfaz o dono da física que o navegador definiu
local function hold(self: BotBuilder, tool: Tool, other: Tool)
	local options = self._options
	other.Parent = nil
	tool.Parent = options.character
	options.root:SetNetworkOwner(nil)
end

local function finish(self: BotBuilder)
	self._plan = nil
	hold(self, self._options.weaponTool, self._hammer)
	self._options.onWeaponDrawn()
end

-- Uma tentativa por parada. Nada aqui pausa a thread
local function tryStart(self: BotBuilder, now: number): Plan?
	if now < self._nextTryAt or random:NextNumber() >= BotBuildConfig.Chance then
		return nil
	end

	self._nextTryAt = now + BotBuildConfig.RetryDelay
	local pieces = pickBlueprint().Pieces
	local first = pieces[1]
	local base, yaw = findBase(self, ConstructionConfig.Catalog[first.Id].Size.X)
	if not base or not BotStructures.hasRoom(self._options.teamName, base.Position, #pieces) then
		return nil
	end

	local site = placeSite(self, first, base.Position, yaw)
	if not site then
		return nil
	end

	self._nextTryAt = now + pick(BotBuildConfig.Cooldown)
	hold(self, self._hammer, self._options.weaponTool)
	local strikes = #pieces * (ConstructionSiteConfig.HitsRequired + 1)
	local drawDuration = BlockPlacementConfig.DrawDuration

	return {
		pieces = pieces,
		index = 1,
		base = base,
		yaw = yaw,
		site = site,
		nextStrikeAt = now + drawDuration + HIT_INTERVAL,
		deadline = now + drawDuration + strikes * HIT_INTERVAL + BotBuildConfig.Slack,
	}
end

-- Passa à peça seguinte do conjunto. Retorna se há mais uma e o lugar dela vale
local function placeNext(self: BotBuilder, plan: Plan): boolean
	local piece = plan.pieces[plan.index + 1]
	if not piece then
		return false
	end

	local site = placeSite(self, piece, getPoint(plan.base, plan.pieces[1], piece), plan.yaw)
	if not site then
		return false
	end

	plan.index += 1
	plan.site = site

	return true
end

-- Uma batida na obra atual. Retorna se a construção continua
local function strike(self: BotBuilder, plan: Plan, now: number): boolean
	plan.nextStrikeAt = now + HIT_INTERVAL
	local result, piece = ConstructionSiteService.strikeAs(plan.site, self._options.character)
	if result == "Gone" then
		return false
	end
	if not piece then
		return true
	end

	BotStructures.add(self._options.teamName, piece)

	return placeNext(self, plan)
end

function BotBuilder.new(options: Options): BotBuilder
	return setmetatable({
		_options = options,
		_hammer = BlockToolFactory.create(),
		_enemyDirection = findEnemyDirection(options.teamName),
		_plan = nil :: Plan?,
		_nextTryAt = os.clock() + pick(BotBuildConfig.FirstDelay),
		_wasStopped = false,
	}, BotBuilder)
end

-- Com o martelo na mão
function BotBuilder.isBuilding(self: BotBuilder): boolean
	return self._plan ~= nil
end

-- A cada decisão do bot, vivo. isCalm diz se nada o chama, e isStopped, se ele também está parado de
-- propósito: só então começa, e a obra é largada quando a calma acaba. Retorna para onde ele olha
-- enquanto constrói
function BotBuilder.update(self: BotBuilder, isCalm: boolean, isStopped: boolean): Vector3?
	local now = os.clock()
	local plan = self._plan
	if not plan then
		local isNewStop = isStopped and not self._wasStopped
		self._wasStopped = isStopped
		plan = if isNewStop then tryStart(self, now) else nil
		self._plan = plan

		return if plan then plan.site.Position else nil
	end

	local isOver = not isCalm
		or now >= plan.deadline
		or (now >= plan.nextStrikeAt and not strike(self, plan, now))
	if isOver then
		finish(self)
		return nil
	end

	return plan.site.Position
end

-- Com o corpo saindo do mapa: o item que não está na mão não iria junto
function BotBuilder.Destroy(self: BotBuilder)
	self._plan = nil
	self._hammer:Destroy()
	local weaponTool = self._options.weaponTool
	if not weaponTool.Parent then
		weaponTool:Destroy()
	end
end

return BotBuilder
