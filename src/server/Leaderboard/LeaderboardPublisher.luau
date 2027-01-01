--!strict
-- Grava no ranking os totais de cada jogador: só o que mudou desde a última gravação aceita e sempre
-- com o valor mais novo. Com o jogador no servidor, uma categoria de cada vez; na saída, todas juntas.
-- O que falhar fica para a publicação seguinte.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LeaderboardStore = require(script.Parent.Parent.Data.LeaderboardStore)

type CategoryId = LeaderboardConfig.CategoryId
export type Values = { [CategoryId]: number }

type Entry = {
	values: Values,
	savedValues: Values,
	-- Uma só gravação por categoria, para um valor antigo não sobrescrever um novo
	writing: { [CategoryId]: boolean },
	openWrites: number, -- o estado só é liberado quando chega a zero
	hasNewValues: boolean,
	isPassRunning: boolean, -- a passada espaçada pelas categorias
	hasLeft: boolean,
}

local entries: { [number]: Entry } = {}

local LeaderboardPublisher = {}

-- Uma passada antiga pode ainda ter o estado de antes de o jogador voltar: só o atual é liberado
local function releaseIfDone(userId: number, entry: Entry)
	if entry.hasLeft and entry.openWrites == 0 and entries[userId] == entry then
		entries[userId] = nil
	end
end

local function hasChanged(entry: Entry, categoryId: CategoryId): boolean
	local value = entry.values[categoryId]
	return value > 0 and value ~= entry.savedValues[categoryId]
end

-- Pausa a thread. Um valor que chegar durante a gravação é gravado em seguida, pela mesma thread
local function writeCategory(userId: number, entry: Entry, categoryId: CategoryId)
	entry.writing[categoryId] = true
	entry.openWrites += 1
	repeat
		local value = entry.values[categoryId]
		if LeaderboardStore.save(categoryId, userId, value) then
			entry.savedValues[categoryId] = value
		end
	until entry.values[categoryId] == value or not hasChanged(entry, categoryId)
	entry.writing[categoryId] = nil
	entry.openWrites -= 1

	releaseIfDone(userId, entry)
end

local function canWrite(entry: Entry, categoryId: CategoryId): boolean
	return not entry.writing[categoryId] and hasChanged(entry, categoryId)
end

-- Para assim que o jogador sai: a saída grava o que faltar, sem esta espera
local function writeSpaced(userId: number, entry: Entry)
	entry.isPassRunning = true
	while entry.hasNewValues and not entry.hasLeft do
		entry.hasNewValues = false
		for _, category in LeaderboardConfig.Categories do
			if not entry.hasLeft and canWrite(entry, category.Id) then
				writeCategory(userId, entry, category.Id)
				task.wait(LeaderboardConfig.WriteSpacing)
			end
		end
	end
	entry.isPassRunning = false
end

-- O servidor pode estar fechando: as gravações saem todas agora
local function writeAllNow(userId: number, entry: Entry)
	-- Segura o estado até a última começar: uma que falhe na hora não pode liberá-lo antes
	entry.openWrites += 1
	for _, category in LeaderboardConfig.Categories do
		if canWrite(entry, category.Id) then
			task.spawn(writeCategory, userId, entry, category.Id)
		end
	end
	entry.openWrites -= 1

	releaseIfDone(userId, entry)
end

local function createEntry(values: Values): Entry
	return {
		values = values,
		savedValues = {} :: Values,
		writing = {},
		openWrites = 0,
		hasNewValues = false,
		isPassRunning = false,
		hasLeft = false,
	}
end

-- Não pausa quem chama. Com hasLeft, o estado do jogador é liberado depois das gravações
function LeaderboardPublisher.publish(userId: number, values: Values, hasLeft: boolean)
	local entry = entries[userId] or createEntry(values)
	entries[userId] = entry
	entry.values = values
	entry.hasLeft = hasLeft

	if hasLeft then
		writeAllNow(userId, entry)
		return
	end

	entry.hasNewValues = true
	if not entry.isPassRunning then
		task.spawn(writeSpaced, userId, entry)
	end
end

-- Quem saiu sem valores a publicar, como na sessão perdida. Uma gravação em andamento termina antes
function LeaderboardPublisher.forget(userId: number)
	local entry = entries[userId]
	if not entry then
		return
	end

	entry.hasLeft = true
	releaseIfDone(userId, entry)
end

return table.freeze(LeaderboardPublisher)
