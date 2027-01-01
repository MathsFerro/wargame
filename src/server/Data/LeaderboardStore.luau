--!strict
-- Acesso aos rankings globais: um OrderedDataStore por categoria, separados entre o jogo publicado e
-- o Studio. Guarda só o total de cada jogador; a fonte dos números é o DataService.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)

type CategoryId = LeaderboardConfig.CategoryId
export type Entry = { userId: number, value: number }

local MIN_VALUE = 1 -- quem tem 0 não entra no ranking

local prefix = if RunService:IsStudio()
	then LeaderboardConfig.StudioStorePrefix
	else LeaderboardConfig.StorePrefix

local LeaderboardStore = {}

-- Gera erro em um lugar que não foi publicado: chamar dentro de um pcall
local function getStore(categoryId: CategoryId): OrderedDataStore
	return DataStoreService:GetOrderedDataStore(prefix .. categoryId)
end

local function getKey(userId: number): string
	return `User_{userId}`
end

-- nil se a chave não for a de um jogador
local function parseKey(key: string): number?
	return tonumber(string.match(key, "^User_(%-?%d+)$"))
end

-- Grava o total, nunca um incremento. Pausa a thread. false se falhar
function LeaderboardStore.save(categoryId: CategoryId, userId: number, value: number): boolean
	local isOk, result = pcall(function()
		getStore(categoryId):SetAsync(getKey(userId), math.floor(value))
	end)
	if not isOk then
		warn(`[Leaderboard] falha ao gravar {categoryId} de {userId}: {result}`)
	end

	return isOk
end

-- Pausa a thread. Sem efeito se a conta não estiver no ranking
function LeaderboardStore.remove(categoryId: CategoryId, userId: number)
	local isOk, result = pcall(function()
		getStore(categoryId):RemoveAsync(getKey(userId))
	end)
	if not isOk then
		warn(`[Leaderboard] falha ao remover {userId} de {categoryId}: {result}`)
	end
end

-- Os primeiros do ranking, do maior para o menor valor. Pausa a thread. nil se falhar
function LeaderboardStore.readTop(categoryId: CategoryId): { Entry }?
	local isOk, result = pcall(function(): any
		return getStore(categoryId)
			:GetSortedAsync(false, LeaderboardConfig.ListSize, MIN_VALUE)
			:GetCurrentPage()
	end)
	if not isOk then
		warn(`[Leaderboard] falha ao ler {categoryId}: {result}`)
		return nil
	end

	local entries: { Entry } = {}
	for _, item in result do
		local userId = parseKey(item.key)
		if userId then
			table.insert(entries, { userId = userId, value = item.value })
		end
	end

	return entries
end

return table.freeze(LeaderboardStore)
