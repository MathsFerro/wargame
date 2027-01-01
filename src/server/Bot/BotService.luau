--!strict
-- Regra das vagas: cada time tem sempre o mesmo número de participantes, e os bots ocupam as que
-- não têm jogador. As contas partem sempre do estado atual, e não do aviso recebido, para entradas
-- e saídas seguidas nunca criarem nem tirarem bots a mais.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Teams = game:GetService("Teams")

local Bot = require(script.Parent.Bot)
local BotBodyFactory = require(script.Parent.BotBodyFactory)
local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local BotFlagConfig = require(ReplicatedStorage.Shared.BotFlagConfig)
local BotObjective = require(script.Parent.BotObjective)
local BotProximity = require(script.Parent.BotProximity)
local BotTerrainCosts = require(script.Parent.BotTerrainCosts)
local FlagService = require(script.Parent.Parent.Flag.FlagService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local EXIT = BotConfig.Exit

type Squad = {
	team: Team,
	firstId: number,
	objective: BotObjective.BotObjective,
	bots: { Bot.Bot }, -- inclusive os que estão saindo
	exits: { [Bot.Bot]: thread }, -- a espera de quem está saindo
}

local squads: { Squad } = {}
-- Só depois de o modelo do corpo chegar
local isReady = false
local isIntermission = false
local pendingAdjustment: thread? = nil
local random = Random.new()

local BotService = {}

function BotService.isEnabled(): boolean
	return BotConfig.IsEnabled and (RunService:IsStudio() or not BotConfig.IsStudioOnly)
end

-- Quantos bots há com o servidor sem jogadores
function BotService.getMaxCount(): number
	if not BotService.isEnabled() then
		return 0
	end

	return TeamConfig.MaxPlayersPerTeam * #TeamConfig.Teams
end

local function findFreeId(squad: Squad): number
	local used: { [number]: true } = {}
	for _, bot in squad.bots do
		used[bot:getId()] = true
	end

	local id = squad.firstId
	while used[id] do
		id -= 1
	end

	return id
end

local function pickFreeName(): string
	local used: { [string]: true } = {}
	for _, squad in squads do
		for _, bot in squad.bots do
			used[bot:getName()] = true
		end
	end

	local free: { string } = {}
	for _, name in BotConfig.Names do
		if not used[name] then
			table.insert(free, name)
		end
	end

	return free[random:NextInteger(1, #free)]
end

local function addBot(squad: Squad): Bot.Bot
	local bot = Bot.new({
		id = findFreeId(squad),
		name = pickFreeName(),
		team = squad.team,
		objective = squad.objective,
	})
	table.insert(squad.bots, bot)

	return bot
end

local function removeBot(squad: Squad, bot: Bot.Bot)
	local index = table.find(squad.bots, bot)
	if index then
		table.remove(squad.bots, index)
	end
	bot:Destroy()
end

-- Morto ou longe dos jogadores, ele não some no meio de um tiroteio
local function isGoodMoment(bot: Bot.Bot): boolean
	local position = bot:getPosition()

	return not position or BotProximity.getPlayerDistance(position) > EXIT.SafeDistance
end

-- Um bot morto ou, sem nenhum, o mais longe dos jogadores. O que carrega a bandeira, só sem outro
local function chooseLeaver(squad: Squad): Bot.Bot?
	local farthest: Bot.Bot? = nil
	local farthestDistance = -1
	local carrier: Bot.Bot? = nil
	for _, bot in squad.bots do
		if squad.exits[bot] then
			continue
		end

		if bot:isCarryingFlag() then
			carrier = bot
			continue
		end

		local position = bot:getPosition()
		if not position then
			return bot
		end

		local distance = BotProximity.getPlayerDistance(position)
		if distance > farthestDistance then
			farthest, farthestDistance = bot, distance
		end
	end

	return farthest or carrier
end

local function beginExit(squad: Squad)
	local bot = chooseLeaver(squad)
	if not bot then
		return
	end

	if isGoodMoment(bot) then
		removeBot(squad, bot)
		return
	end

	bot:setLeaving(true)
	local deadline = os.clock() + EXIT.MaxWait
	-- defer, para a thread já estar na lista quando rodar
	squad.exits[bot] = task.defer(function()
		while os.clock() < deadline and not isGoodMoment(bot) do
			task.wait(EXIT.CheckInterval)
		end
		squad.exits[bot] = nil
		removeBot(squad, bot)
	end)
end

-- O jogador desistiu da vaga durante a espera: quem ia sair fica. Retorna se havia alguém
local function cancelExit(squad: Squad): boolean
	local bot, waiting = next(squad.exits)
	if not bot or not waiting then
		return false
	end

	task.cancel(waiting)
	squad.exits[bot] = nil
	bot:setLeaving(false)

	return true
end

local function countStaying(squad: Squad): number
	local count = #squad.bots
	for _ in squad.exits do
		count -= 1
	end

	return count
end

local function adjust(squad: Squad)
	local needed = math.max(TeamConfig.MaxPlayersPerTeam - #squad.team:GetPlayers(), 0)
	local staying = countStaying(squad)
	squad.objective:setSize(needed)

	local spawnCount = 0
	for _ = staying + 1, needed do
		if not cancelExit(squad) then
			-- Espaçados, para muitos corpos não nascerem no mesmo frame
			addBot(squad):spawnAfter(spawnCount * BotConfig.SpawnInterval)
			spawnCount += 1
		end
	end
	for _ = needed + 1, staying do
		beginExit(squad)
	end
end

local function adjustAll()
	if not isReady or isIntermission then
		return
	end

	for _, squad in squads do
		adjust(squad)
	end
end

-- Adiado, para a lista do time já estar certa. Os avisos do mesmo instante viram uma conta só
local function scheduleAdjustment()
	if pendingAdjustment then
		return
	end

	pendingAdjustment = task.defer(function()
		pendingAdjustment = nil
		adjustAll()
	end)
end

-- Um time por vez, para as contas dos dois não caírem no mesmo frame
local function runObjectives()
	while true do
		for _, squad in squads do
			if not isIntermission then
				squad.objective:update()
			end
			task.wait(BotFlagConfig.UpdateInterval / #squads)
		end
	end
end

local function onFlagCaptured(participant: ParticipantModule.Participant)
	if not ParticipantModule.isBot(participant) then
		return
	end

	local team = ParticipantModule.getTeam(participant)
	for _, squad in squads do
		if squad.team == team then
			squad.objective:reportCapture()
		end
	end
end

function BotService.init()
	if not BotService.isEnabled() then
		return
	end

	BotTerrainCosts.init()
	for index, settings in TeamConfig.Teams do
		local team = Teams:WaitForChild(settings.Name) :: Team
		local squad: Squad = {
			team = team,
			objective = BotObjective.new(settings.Name),
			firstId = BotConfig.FirstId - (index - 1) * TeamConfig.MaxPlayersPerTeam,
			bots = {},
			exits = {},
		}
		table.insert(squads, squad)
		team.PlayerAdded:Connect(scheduleAdjustment)
		team.PlayerRemoved:Connect(scheduleAdjustment)
	end
	-- ChildRemoved, e não PlayerRemoving: quem saiu já não aparece na lista do time
	Players.ChildRemoved:Connect(scheduleAdjustment)
	FlagService.observeCaptures(onFlagCaptured)
	task.spawn(runObjectives)

	-- O modelo pausa a thread, e não deve atrasar o servidor
	task.spawn(function()
		BotBodyFactory.load()
		isReady = true
		adjustAll()
	end)
end

-- Recolhe os corpos e segura entradas e saídas até o "startRound". Quem fica mantém o placar, que
-- ainda aparece no intervalo
function BotService.endRound()
	isIntermission = true
	for _, squad in squads do
		for bot, waiting in table.clone(squad.exits) do
			task.cancel(waiting)
			squad.exits[bot] = nil
			removeBot(squad, bot)
		end
		for _, bot in squad.bots do
			bot:recall()
		end
	end
end

-- Chamar com os times já desfeitos e o mapa novo no Workspace
function BotService.startRound()
	isIntermission = false
	for _, squad in squads do
		squad.objective:startRound()
		for index, bot in squad.bots do
			bot:spawnAfter(index * BotConfig.SpawnInterval)
		end
	end
	adjustAll()
end

return table.freeze(BotService)
