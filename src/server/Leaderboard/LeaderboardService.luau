--!strict
-- Ranking global: publica os totais dos jogadores do servidor e mantém em memória a lista de cada
-- categoria, renovada de tempos em tempos. O pedido de um jogador só lê essa memória.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LeaderboardExclusions = require(script.Parent.LeaderboardExclusions)
local LeaderboardNames = require(script.Parent.LeaderboardNames)
local LeaderboardPublisher = require(script.Parent.LeaderboardPublisher)
local LeaderboardStore = require(script.Parent.Parent.Data.LeaderboardStore)

type CategoryId = LeaderboardConfig.CategoryId
type Row = LeaderboardConfig.Row

-- Categoria ausente: ainda não foi lida nenhuma vez
local rowsByCategory: { [CategoryId]: { Row } } = {}

local LeaderboardService = {}

-- Não pausa a thread. nil sem sessão: carregando, falhou ou foi perdida
local function readValues(userId: number): LeaderboardPublisher.Values?
	local xp = DataService.getXp(userId)
	local stats = DataService.getStats(userId)
	if not xp or not stats then
		return nil
	end

	return {
		Level = xp,
		Kills = stats.Kills,
		Headshots = stats.Headshots,
		Flags = stats.RankedFlagsCaptured,
		Wins = stats.RankedWins,
		PlayTime = stats.PlayTimeSeconds,
	}
end

local function publish(userId: number)
	if LeaderboardExclusions.isExcluded(userId) then
		return
	end

	local values = readValues(userId)
	if values then
		LeaderboardPublisher.publish(userId, values, false)
	end
end

local function publishPeriodically()
	while true do
		task.wait(LeaderboardConfig.PublishInterval)
		for _, player in Players:GetPlayers() do
			publish(player.UserId)
			task.wait(LeaderboardConfig.PlayerSpacing)
		end
	end
end

-- Chamar antes de liberar os dados de quem sai: os valores são copiados agora e gravados em outra
-- thread
function LeaderboardService.publishOnLeave(userId: number)
	local values = if LeaderboardExclusions.isExcluded(userId) then nil else readValues(userId)
	if values then
		LeaderboardPublisher.publish(userId, values, true)
	else
		LeaderboardPublisher.forget(userId)
	end
end

-- Tira da lista as contas excluídas e pede a remoção delas do ranking
local function removeExcluded(
	categoryId: CategoryId,
	entries: { LeaderboardStore.Entry }
): { LeaderboardStore.Entry }
	local ranked: { LeaderboardStore.Entry } = {}
	for _, entry in entries do
		if LeaderboardExclusions.isExcluded(entry.userId) then
			task.spawn(LeaderboardStore.remove, categoryId, entry.userId)
		else
			table.insert(ranked, entry)
		end
	end

	return ranked
end

-- As contas que não existem mais saem antes de contar as posições. Empate no formato 1, 2, 2, 4
local function createRows(entries: { LeaderboardStore.Entry }): { Row }
	local rows: { Row } = {}
	for _, entry in entries do
		local name = LeaderboardNames.find(entry.userId)
		if name == false then
			continue
		end

		local previous = rows[#rows]
		local isTied = previous ~= nil and previous.Value == entry.value
		table.insert(rows, {
			Rank = if isTied then previous.Rank else #rows + 1,
			UserId = entry.userId,
			Name = name or LeaderboardConfig.UnknownNameText,
			Value = entry.value,
		})
	end

	return rows
end

-- Pausa a thread. Se a leitura falhar, a lista anterior continua. false se algo faltou
local function refresh(categoryId: CategoryId): boolean
	local entries = LeaderboardStore.readTop(categoryId)
	if not entries then
		return false
	end

	local ranked = removeExcluded(categoryId, entries)
	local userIds: { number } = {}
	for _, entry in ranked do
		table.insert(userIds, entry.userId)
	end
	local hasNames = LeaderboardNames.load(userIds)
	rowsByCategory[categoryId] = createRows(ranked)

	return hasNames
end

local function keepFresh(categoryId: CategoryId)
	while true do
		local isComplete = refresh(categoryId)
		task.wait(
			if isComplete
				then LeaderboardConfig.RefreshInterval
				else LeaderboardConfig.RetryInterval
		)
	end
end

local function findRank(rows: { Row }, userId: number): number?
	for _, row in rows do
		if row.UserId == userId then
			return row.Rank
		end
	end

	return nil
end

local function getOwn(userId: number, categoryId: CategoryId, rows: { Row }): LeaderboardConfig.Own
	local values = readValues(userId)
	if not values then
		return { Status = "NoData" }
	end

	local value = values[categoryId]
	if LeaderboardExclusions.isExcluded(userId) then
		return { Status = "Excluded", Value = value }
	end

	local rank = findRank(rows, userId)
	return { Status = if rank then "Ranked" else "Unranked", Rank = rank, Value = value }
end

-- Não pausa a thread: nem lê o DataStore nem espera os dados do jogador
function LeaderboardService.get(player: Player, categoryId: CategoryId): LeaderboardConfig.Response
	local rows = rowsByCategory[categoryId]
	if not rows then
		return { Success = false, Message = "Leaderboard is not available" }
	end

	return {
		Success = true,
		Message = "",
		Rows = rows,
		Own = getOwn(player.UserId, categoryId, rows),
	}
end

function LeaderboardService.init()
	DataService.observeSession(publish)
	task.spawn(publishPeriodically)
	for index, category in LeaderboardConfig.Categories do
		task.delay((index - 1) * LeaderboardConfig.CategorySpacing, keepFresh, category.Id)
	end
end

return table.freeze(LeaderboardService)
