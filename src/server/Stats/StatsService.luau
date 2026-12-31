--!strict
-- Regra das estatísticas: kills, mortes, assistências, headshots, sequência, blocos, bandeiras e
-- resultados de partida.
-- Como vítima, só jogadores contam nas estatísticas salvas. Bots avisam os observadores, sem salvar
-- nada, e bonecos de teste são ignorados.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteService =
	require(script.Parent.Parent.ConstructionSite.ConstructionSiteService)
local DataService = require(script.Parent.Parent.Data.DataService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local StatsConfig = require(ReplicatedStorage.Shared.StatsConfig)

type Participant = ParticipantModule.Participant
type DamageEntry = { attacker: Player, amount: number, dealtAt: number }
type KillObserver = (
	killer: Player,
	victim: Participant,
	isHeadshot: boolean,
	weaponId: string
) -> ()
type AssistObserver = (assister: Player, victim: Participant) -> ()
type DeathObserver = (victim: Participant) -> ()
type DummyKillObserver = (killer: Player, isHeadshot: boolean) -> ()

-- Dano que cada jogador ou bot levou na vida atual, do mais antigo para o mais novo
local damageTaken: { [Participant]: { DamageEntry } } = {}
local killStreaks: { [Player]: number } = {}
local characterConnections: { [Player]: RBXScriptConnection } = {}
local killObservers: { KillObserver } = {}
local assistObservers: { AssistObserver } = {}
local deathObservers: { DeathObserver } = {}
local dummyKillObservers: { DummyKillObserver } = {}

local StatsService = {}

-- Eliminação de boneco de teste: fica fora das estatísticas, dos pontos e da sequência
function StatsService.observeDummyKills(observer: DummyKillObserver)
	table.insert(dummyKillObservers, observer)
end

-- Mortes e eliminações de jogadores e de bots chegam aos observadores; as de bonecos, não
function StatsService.observeKills(observer: KillObserver)
	table.insert(killObservers, observer)
end

function StatsService.observeAssists(observer: AssistObserver)
	table.insert(assistObservers, observer)
end

function StatsService.observeDeaths(observer: DeathObserver)
	table.insert(deathObservers, observer)
end

local function pruneOldDamage(entries: { DamageEntry }, now: number)
	while entries[1] and now - entries[1].dealtAt > StatsConfig.AssistWindow do
		table.remove(entries, 1)
	end
end

local function sumRecentDamage(victim: Participant): { [Player]: number }
	local damageByAttacker: { [Player]: number } = {}
	local entries = damageTaken[victim]
	if not entries then
		return damageByAttacker
	end

	pruneOldDamage(entries, os.clock())
	for _, entry in entries do
		damageByAttacker[entry.attacker] = (damageByAttacker[entry.attacker] or 0) + entry.amount
	end

	return damageByAttacker
end

local function awardAssists(victim: Participant, killer: Player)
	for attacker, damage in sumRecentDamage(victim) do
		local hasLeft = attacker.Parent ~= Players
		if attacker ~= killer and not hasLeft and damage >= StatsConfig.MinAssistDamage then
			if not ParticipantModule.isBot(victim) then
				DataService.addStat(attacker.UserId, "Assists")
			end
			for _, observer in assistObservers do
				task.spawn(observer, attacker, victim)
			end
		end
	end
end

-- damage é o que de fato entrou
function StatsService.reportDamage(attacker: Player, victimCharacter: Model, damage: number)
	local victim = ParticipantModule.fromCharacter(victimCharacter)
	if not victim or damage <= 0 then
		return
	end

	local now = os.clock()
	local entries = damageTaken[victim] or {}
	damageTaken[victim] = entries
	pruneOldDamage(entries, now)
	table.insert(entries, { attacker = attacker, amount = damage, dealtAt = now })
end

local function saveKill(killer: Player, weaponId: string, isHeadshot: boolean)
	DataService.addStat(killer.UserId, "Kills")
	DataService.addWeaponKill(killer.UserId, weaponId)
	if isHeadshot then
		DataService.addStat(killer.UserId, "Headshots")
	end

	local streak = (killStreaks[killer] or 0) + 1
	killStreaks[killer] = streak
	DataService.recordKillStreak(killer.UserId, streak)
end

-- A morte da vítima é contada à parte, por reportDeath, que também cobre queda e reset
function StatsService.reportKill(
	killer: Player,
	victimCharacter: Model,
	weaponId: string,
	isHeadshot: boolean
)
	local victim = ParticipantModule.fromCharacter(victimCharacter)
	if not victim then
		for _, observer in dummyKillObservers do
			task.spawn(observer, killer, isHeadshot)
		end
		return
	end

	if not ParticipantModule.isBot(victim) then
		saveKill(killer, weaponId, isHeadshot)
	end
	for _, observer in killObservers do
		task.spawn(observer, killer, victim, isHeadshot, weaponId)
	end

	awardAssists(victim, killer)
end

function StatsService.resetStreak(player: Player)
	killStreaks[player] = nil
end

function StatsService.reportDeath(victim: Participant)
	if victim:IsA("Player") then
		DataService.addStat(victim.UserId, "Deaths")
		StatsService.resetStreak(victim)
	end
	for _, observer in deathObservers do
		task.spawn(observer, victim)
	end
end

-- No renascimento e na saída de um bot. A dos jogadores é acompanhada aqui
function StatsService.forgetDamage(bot: Participant)
	damageTaken[bot] = nil
end

function StatsService.reportBlockDestroyed(player: Player)
	DataService.addStat(player.UserId, "BlocksDestroyed")
end

function StatsService.reportFlagCaptured(player: Player)
	DataService.addStat(player.UserId, "FlagsCaptured")
end

function StatsService.reportMatchResult(player: Player, result: "Wins" | "Losses" | "Draws")
	DataService.addStat(player.UserId, result)
end

-- O campo salvo mantém o nome antigo, de quando só os blocos contavam, para não perder o número
local function reportStructureBuilt(owner: Player?)
	-- A obra concluída depois de o dono sair não conta para ninguém
	if not owner then
		return
	end

	DataService.addStat(owner.UserId, "BlocksPlaced")
end

local function addPlayer(player: Player)
	if characterConnections[player] then
		return
	end

	-- Zera no renascimento, e não na morte: o Died pode disparar antes de a kill ser registrada
	characterConnections[player] = player.CharacterAdded:Connect(function()
		damageTaken[player] = nil
	end)
end

local function removePlayer(player: Player)
	damageTaken[player] = nil
	killStreaks[player] = nil

	local connection = characterConnections[player]
	if connection then
		connection:Disconnect()
		characterConnections[player] = nil
	end
end

function StatsService.init()
	ConstructionSiteService.observeCompletion(reportStructureBuilt)
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(StatsService)
