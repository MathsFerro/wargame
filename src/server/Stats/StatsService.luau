--!strict
-- Regra das estatísticas: kills, mortes, assistências, headshots, sequência, blocos, bandeiras e
-- resultados de partida.
-- Só o que acontece entre jogadores conta nas estatísticas salvas. Os bots, como autores ou vítimas,
-- avisam os observadores, sem salvar nada, e os bonecos de teste são ignorados.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteService =
	require(script.Parent.Parent.ConstructionSite.ConstructionSiteService)
local DataService = require(script.Parent.Parent.Data.DataService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local StatsConfig = require(ReplicatedStorage.Shared.StatsConfig)

type Participant = ParticipantModule.Participant
type DamageEntry = { attacker: Participant, amount: number, dealtAt: number }
type KillObserver = (
	killer: Participant,
	victim: Participant,
	isHeadshot: boolean,
	weaponId: string
) -> ()
-- damageShare é a fração da assistência que o dano vale, de 0 a 1
type AssistObserver = (assister: Participant, victim: Participant, damageShare: number) -> ()
type DeathObserver = (victim: Participant) -> ()
type DummyKillObserver = (killer: Player, isHeadshot: boolean) -> ()

-- Dano que cada jogador ou bot levou na vida atual, do mais antigo para o mais novo
local damageTaken: { [Participant]: { DamageEntry } } = {}
local killStreaks: { [Player]: number } = {}
-- Jogadores eliminados por um bot cuja morte ainda não foi contada
local botKillVictims: { [Player]: true } = {}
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

local function sumRecentDamage(victim: Participant): { [Participant]: number }
	local damageByAttacker: { [Participant]: number } = {}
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

local function getAssistShare(damage: number, maxHealth: number): number
	local share = damage / maxHealth

	return if share >= StatsConfig.FullAssistShare then 1 else share
end

local function awardAssists(victim: Participant, killer: Participant, maxHealth: number)
	local isBetweenPlayers = victim:IsA("Player") and killer:IsA("Player")
	for attacker, damage in sumRecentDamage(victim) do
		local hasLeft = not attacker:IsDescendantOf(game)
		if attacker ~= killer and not hasLeft and damage >= StatsConfig.MinAssistDamage then
			if isBetweenPlayers and attacker:IsA("Player") then
				DataService.addStat(attacker.UserId, "Assists")
			end
			for _, observer in assistObservers do
				task.spawn(observer, attacker, victim, getAssistShare(damage, maxHealth))
			end
		end
	end
end

-- damage é o que de fato entrou
function StatsService.reportDamage(attacker: Participant, victimCharacter: Model, damage: number)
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

-- Quem causou o último dano na vítima nos últimos window segundos da vida atual
function StatsService.findRecentAttacker(victim: Participant, window: number): Participant?
	local entries = damageTaken[victim]
	local last = if entries then entries[#entries] else nil

	return if last and os.clock() - last.dealtAt <= window then last.attacker else nil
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

-- Chamar antes do dano de um bot: a morte que ele causar não conta nas estatísticas salvas
function StatsService.expectBotKill(victimCharacter: Model)
	local victim = Players:GetPlayerFromCharacter(victimCharacter)
	if victim then
		botKillVictims[victim] = true
	end
end

-- A vítima sobreviveu ao dano
function StatsService.cancelBotKill(victimCharacter: Model)
	local victim = Players:GetPlayerFromCharacter(victimCharacter)
	if victim then
		botKillVictims[victim] = nil
	end
end

local function reportDummyKill(killer: Participant, isHeadshot: boolean)
	if not killer:IsA("Player") then
		return
	end

	for _, observer in dummyKillObservers do
		task.spawn(observer, killer, isHeadshot)
	end
end

-- A morte da vítima é contada à parte, por reportDeath, que também cobre queda e reset
function StatsService.reportKill(
	killer: Participant,
	victimCharacter: Model,
	weaponId: string,
	isHeadshot: boolean
)
	local victim = ParticipantModule.fromCharacter(victimCharacter)
	if not victim then
		reportDummyKill(killer, isHeadshot)
		return
	end

	if killer:IsA("Player") and victim:IsA("Player") then
		saveKill(killer, weaponId, isHeadshot)
	end
	for _, observer in killObservers do
		task.spawn(observer, killer, victim, isHeadshot, weaponId)
	end

	local humanoid = victimCharacter:FindFirstChildOfClass("Humanoid")
	if humanoid then
		awardAssists(victim, killer, humanoid.MaxHealth)
	end
end

function StatsService.resetStreak(player: Player)
	killStreaks[player] = nil
end

local function saveDeath(victim: Player)
	local wasKilledByBot = botKillVictims[victim]
	botKillVictims[victim] = nil
	if wasKilledByBot then
		return
	end

	DataService.addStat(victim.UserId, "Deaths")
	StatsService.resetStreak(victim)
end

function StatsService.reportDeath(victim: Participant)
	if victim:IsA("Player") then
		saveDeath(victim)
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

-- Sem jogador no time inimigo, não conta para o ranking global
function StatsService.reportFlagCaptured(player: Player, hasEnemyPlayer: boolean)
	DataService.addStat(player.UserId, "FlagsCaptured")
	if hasEnemyPlayer then
		DataService.addStat(player.UserId, "RankedFlagsCaptured")
	end
end

-- Idem para a vitória
function StatsService.reportMatchResult(
	player: Player,
	result: "Wins" | "Losses" | "Draws",
	hasEnemyPlayer: boolean
)
	DataService.addStat(player.UserId, result)
	if result == "Wins" and hasEnemyPlayer then
		DataService.addStat(player.UserId, "RankedWins")
	end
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
		botKillVictims[player] = nil
	end)
end

local function removePlayer(player: Player)
	damageTaken[player] = nil
	killStreaks[player] = nil
	botKillVictims[player] = nil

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
