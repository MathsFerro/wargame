--!strict
-- Um bot: a identidade replicada, que dura enquanto ele ocupa a vaga, e o corpo de cada vida. Quem
-- entra e quem sai é o BotService que decide.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotBodyFactory = require(script.Parent.BotBodyFactory)
local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotNavigator = require(script.Parent.BotNavigator)
local BotProximity = require(script.Parent.BotProximity)
local BotSpawn = require(script.Parent.BotSpawn)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local GearService = require(script.Parent.Parent.Gear.GearService)
local HealthService = require(script.Parent.Parent.Health.HealthService)
local MapService = require(script.Parent.Parent.Map.MapService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local WaterService = require(script.Parent.Parent.Water.WaterService)
local WeaponToolFactory = require(script.Parent.Parent.Weapon.WeaponToolFactory)

local ATTRIBUTES = BotConfig.Attributes
local TRAPPED = BotNavigationConfig.Trapped

export type Options = { id: number, name: string, team: Team }

-- O corpo de uma vida, que fica até o nascimento seguinte
type Life = {
	character: Model,
	humanoid: Humanoid,
	connections: { RBXScriptConnection },
	hasDied: boolean,
	navigator: BotNavigator.BotNavigator?, -- só com o bot vivo
}

type State = {
	_id: number,
	_name: string,
	_team: Team,
	_identity: ObjectValue,
	_life: Life?,
	_spawnThread: thread?,
}

local random = Random.new()

local Bot = {}
Bot.__index = Bot

export type Bot = typeof(setmetatable({} :: State, Bot))

function Bot.new(options: Options): Bot
	local identity = Instance.new("ObjectValue")
	identity.Name = tostring(options.id)
	identity:SetAttribute(ATTRIBUTES.Id, options.id)
	identity:SetAttribute(ATTRIBUTES.Name, options.name)
	identity:SetAttribute(ATTRIBUTES.Team, options.team.Name)
	identity.Parent = ParticipantModule.getBotsFolder()

	return setmetatable({
		_id = options.id,
		_name = options.name,
		_team = options.team,
		_identity = identity,
		_life = nil :: Life?,
		_spawnThread = nil :: thread?,
	}, Bot)
end

local function cancelSpawn(self: Bot)
	if self._spawnThread then
		task.cancel(self._spawnThread)
		self._spawnThread = nil
	end
end

local function stopNavigator(life: Life)
	if life.navigator then
		life.navigator:Destroy()
		life.navigator = nil
	end
end

-- Tira o corpo e tudo o que os services guardam da vida dele
local function endLife(self: Bot)
	local life = self._life
	if not life then
		return
	end

	self._life = nil
	-- Antes do Destroy, que não pode contar como morte
	for _, connection in life.connections do
		connection:Disconnect()
	end
	-- Antes de a água soltar o corpo, para a velocidade dele não ficar pedida
	stopNavigator(life)
	HealthService.unwatchBot(self._identity)
	WaterService.forget(self._identity)
	StatsService.forgetDamage(self._identity)
	-- O equipamento volta ao pool antes de o corpo sumir
	GearService.recover(life.character)
	self._identity.Value = nil
	life.character:Destroy()
end

local function onDeath(self: Bot, life: Life)
	-- Died e a saída do corpo do mapa avisam a mesma morte
	if life.hasDied then
		return
	end

	life.hasDied = true
	stopNavigator(life)
	StatsService.reportDeath(self._identity)
	self:spawnAfter(TeamConfig.RespawnDelay)
end

local function watchDeath(self: Bot, life: Life)
	life.connections = {
		life.humanoid.Died:Connect(function()
			onDeath(self, life)
		end),
		-- Cobre o corpo destruído sem morte, como em uma queda do mapa
		life.character.AncestryChanged:Connect(function()
			if not life.character:IsDescendantOf(workspace) then
				onDeath(self, life)
			end
		end),
	}
end

local function protect(character: Model)
	local forceField = Instance.new("ForceField")
	forceField.Parent = character
	Debris:AddItem(forceField, TeamConfig.SpawnProtectionDuration)
end

-- Um bot preso nasce de novo na base, sem contar morte. Perto de um jogador ele sumiria na frente
-- dele, e ferido há pouco tempo apagaria a assistência de quem o feriu
local function tryReturnToBase(self: Bot): boolean
	local position = self:getPosition()
	if not position or BotProximity.getPlayerDistance(position) <= TRAPPED.SafeDistance then
		return false
	end

	local lastDamageTime = HealthService.getLastDamageTime(self._identity)
	if lastDamageTime and os.clock() - lastDamageTime < TRAPPED.DamageDelay then
		return false
	end

	-- Em outra thread: o nascimento destrói o navegador que chamou aqui
	self:spawnAfter(0)

	return true
end

-- direction é a do nascimento, da base para o centro
local function startNavigator(self: Bot, life: Life, direction: Vector3)
	local root = life.character:FindFirstChild("HumanoidRootPart") :: BasePart
	-- Senão o Roblox passaria a física ao client mais próximo
	root:SetNetworkOwner(nil)
	life.navigator = BotNavigator.new({
		botId = self._id,
		teamName = self._team.Name,
		mapId = MapService.getCurrent(),
		direction = direction,
		character = life.character,
		humanoid = life.humanoid,
		root = root,
		tryReturnToBase = function()
			return tryReturnToBase(self)
		end,
	})
end

-- Nada aqui pausa a thread: a partida não acaba com um corpo pela metade
local function startLife(self: Bot)
	endLife(self)

	local rootCFrame = BotSpawn.find(self._team)
	if not rootCFrame then
		warn(`[Bot] o mapa atual não tem SpawnLocation do time {self._team.Name}`)
		self:spawnAfter(TeamConfig.RespawnDelay)
		return
	end

	local character = BotBodyFactory.create(self._id, self._name, rootCFrame)
	local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local life: Life =
		{ character = character, humanoid = humanoid, connections = {}, hasDied = false }
	self._life = life

	protect(character)
	character.Parent = workspace
	self._identity.Value = character
	GearService.equip(character, self._team.Name)
	humanoid:EquipTool(
		WeaponToolFactory.create(BotConfig.Weapons[random:NextInteger(1, #BotConfig.Weapons)])
	)
	watchDeath(self, life)
	HealthService.watchBot(self._identity, humanoid)
	startNavigator(self, life, rootCFrame.LookVector)
end

-- Um novo pedido substitui o anterior
function Bot.spawnAfter(self: Bot, delay: number)
	cancelSpawn(self)
	self._spawnThread = task.delay(delay, function()
		-- Liberada antes, para o nascimento não cancelar a própria thread
		self._spawnThread = nil
		startLife(self)
	end)
end

-- Recolhe o corpo sem contar morte e sem agendar outro. A vaga e o placar ficam
function Bot.recall(self: Bot)
	cancelSpawn(self)
	local life = self._life
	-- Uma morte no mesmo frame pode não ter avisado ainda, e a kill já foi contada
	if life and not life.hasDied and life.humanoid.Health <= 0 then
		StatsService.reportDeath(self._identity)
	end
	endLife(self)
end

-- Quem está saindo some do Scoreboard, mas continua em jogo
function Bot.setLeaving(self: Bot, isLeaving: boolean)
	self._identity:SetAttribute(ATTRIBUTES.Leaving, if isLeaving then true else nil)
end

-- nil com o bot morto ou sem corpo
function Bot.getPosition(self: Bot): Vector3?
	local _, head = CharacterModule.findAlive(self._identity)

	return if head then head.Position else nil
end

function Bot.getId(self: Bot): number
	return self._id
end

function Bot.getName(self: Bot): string
	return self._name
end

function Bot.Destroy(self: Bot)
	cancelSpawn(self)
	endLife(self)
	self._identity:Destroy()
end

return Bot
