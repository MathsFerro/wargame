--!strict
-- Único acesso ao DataStore. Guarda os dados em memória e grava só o que foi carregado e mudou.
-- Formato salvo: { Version = number, Settings = { [nome]: valor } }, na chave player.UserId.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsModule = require(ReplicatedStorage.Shared.Modules.SettingsModule)

local storage = SettingsConfig.Storage

type Record = {
	stored: unknown, -- as settings como estão no DataStore
	changes: SettingsConfig.Settings, -- o que ainda não foi gravado
	isLoading: boolean,
	isLoaded: boolean, -- sem carregar, nada é gravado, para não sobrescrever o que está salvo
	isSaving: boolean,
	isReleased: boolean,
	loadWaiters: { thread },
	saveWaiters: { thread },
}

local records: { [number]: Record } = {}
local store: DataStore? = nil

local DataService = {}

local function suspendIn(waiters: { thread })
	table.insert(waiters, coroutine.running())
	coroutine.yield()
end

local function resume(waiters: { thread })
	local pending = table.clone(waiters)
	table.clear(waiters)
	for _, thread in pending do
		task.spawn(thread)
	end
end

local function getStore(): DataStore
	local current = store or DataStoreService:GetDataStore(storage.StoreName)
	store = current

	return current
end

local function retry(description: string, operation: () -> any): (boolean, any)
	for attempt = 1, storage.Attempts do
		local isOk, result = pcall(operation)
		if isOk then
			return true, result
		end

		warn(`[Data] falha ao {description} (tentativa {attempt}): {result}`)
		if attempt < storage.Attempts then
			task.wait(storage.RetryDelay * attempt)
		end
	end

	return false, nil
end

local function read(userId: number, record: Record)
	local isOk, data = retry(`carregar {userId}`, function()
		return (getStore():GetAsync(tostring(userId)))
	end)

	record.isLoaded = isOk
	record.stored = if typeof(data) == "table" then data.Settings else nil
	record.isLoading = false
	resume(record.loadWaiters)
end

-- Mantém os campos que este código não conhece
local function merge(old: unknown, changes: SettingsConfig.Settings): { [string]: any }
	local data: { [string]: any } = if typeof(old) == "table" then table.clone(old :: any) else {}
	local settings = if typeof(data.Settings) == "table" then table.clone(data.Settings) else {}
	for name, value in changes do
		settings[name] = value
	end
	data.Settings = settings
	data.Version = storage.Version

	return data
end

local function write(userId: number, record: Record)
	while record.isSaving do
		suspendIn(record.saveWaiters)
	end
	if not record.isLoaded or next(record.changes) == nil then
		return
	end

	record.isSaving = true
	local sent = table.clone(record.changes)
	local isOk, data = retry(`salvar {userId}`, function()
		return (
			getStore():UpdateAsync(tostring(userId), function(old: unknown)
				return merge(old, sent), { userId }
			end)
		)
	end)

	if isOk then
		record.stored = data.Settings
		-- O que mudou durante a gravação continua pendente
		for name, value in sent do
			if record.changes[name] == value then
				record.changes[name] = nil
			end
		end
	end

	record.isSaving = false
	resume(record.saveWaiters)
end

-- Pausa a thread enquanto carrega
function DataService.load(userId: number)
	local existing = records[userId]
	-- Voltou antes de a gravação da saída terminar: os dados em memória são os mais novos
	if existing and (existing.isLoaded or existing.isLoading) then
		existing.isReleased = false
		return
	end

	local record: Record = {
		stored = nil,
		changes = {},
		isLoading = true,
		isLoaded = false,
		isSaving = false,
		isReleased = false,
		loadWaiters = {},
		saveWaiters = {},
	}
	records[userId] = record
	read(userId, record)
end

-- Pausa a thread enquanto carrega. nil se o jogador não está em memória
function DataService.getSettings(userId: number): SettingsConfig.Settings?
	local record = records[userId]
	if not record then
		return nil
	end

	if record.isLoading then
		suspendIn(record.loadWaiters)
	end

	local settings = SettingsModule.getDefaults()
	SettingsModule.apply(settings, record.stored)
	SettingsModule.apply(settings, record.changes)

	return settings
end

-- changes já chega validado pelo SettingsService
function DataService.updateSettings(userId: number, changes: SettingsConfig.Settings): boolean
	local record = records[userId]
	if not record then
		return false
	end

	for name, value in changes do
		record.changes[name] = value
	end

	return true
end

-- Grava e libera a memória de quem saiu
function DataService.release(userId: number)
	local record = records[userId]
	if not record then
		return
	end

	record.isReleased = true
	if record.isLoading then
		suspendIn(record.loadWaiters)
	end
	write(userId, record)

	if record.isReleased and records[userId] == record then
		records[userId] = nil
	end
end

-- Pausa a thread até todas as gravações terminarem
function DataService.saveAll()
	local thread = coroutine.running()
	local remaining = 0
	local isWaiting = false

	for userId, record in records do
		remaining += 1
		task.spawn(function()
			write(userId, record)
			remaining -= 1
			if remaining == 0 and isWaiting then
				task.spawn(thread)
			end
		end)
	end

	if remaining > 0 then
		isWaiting = true
		coroutine.yield()
	end
end

return table.freeze(DataService)
