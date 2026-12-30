--!strict
-- Único acesso aos dados salvos. O ProfileStore trava a sessão, grava periodicamente, na saída e
-- no desligamento do servidor. Sem sessão, os dados ficam só em memória, para nunca sobrescrever
-- o que está salvo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataSchema = require(script.Parent.DataSchema)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsModule = require(ReplicatedStorage.Shared.Modules.SettingsModule)

local storage = SettingsConfig.Storage
local store = ProfileStore.New(storage.StoreName, DataSchema.getDefaults())

type Record = {
	data: DataSchema.Data, -- a tabela do ProfileStore quando há sessão
	profile: any,
	pendingSettings: SettingsConfig.Settings, -- pedidos que chegaram durante o carregamento
	isLoading: boolean,
	loadWaiters: { thread },
	playTimeCountedAt: number, -- até onde o tempo de jogo já foi somado, em os.clock()
	leftAt: number?,
}

export type CounterName =
	"Kills"
	| "Deaths"
	| "Assists"
	| "Headshots"
	| "BlocksPlaced"
	| "BlocksDestroyed"
	| "Wins"
	| "Losses"
	| "Draws"
	| "FlagsCaptured"

local records: { [number]: Record } = {}
-- Jogadores com uma abertura de sessão em andamento: duas em paralelo soltariam a trava uma da outra
local openingSessions: { [number]: boolean } = {}
type SessionObserver = (userId: number) -> ()
local sessionObservers: { SessionObserver } = {}

local DataService = {}

local function notifySession(userId: number)
	for _, observer in sessionObservers do
		task.spawn(observer, userId)
	end
end

-- Avisa quando um carregamento termina, com ou sem sessão, e quando a sessão é perdida. Quem
-- já terminou de carregar é avisado na hora
function DataService.observeSession(observer: SessionObserver)
	table.insert(sessionObservers, observer)
	for userId, record in records do
		if not record.isLoading then
			task.spawn(observer, userId)
		end
	end
end

local function copySettings(target: SettingsConfig.Settings, source: SettingsConfig.Settings)
	for name, value in source do
		target[name] = value
	end
end

local function startSession(userId: number, record: Record): any
	local deadline = os.clock() + storage.SessionTimeout
	local isOk, result = pcall(function(): any
		return store:StartSessionAsync(
			`User_{userId}`,
			{
				-- Desiste se o jogador sair (mesmo que volte) ou se o DataStore não responder a tempo
				Cancel = function()
					return records[userId] ~= record or os.clock() > deadline
				end,
			} :: any
		)
	end)

	if not isOk then
		warn(`[Data] falha ao abrir a sessão de {userId}: {result}`)
		return nil
	end

	return result
end

-- O que está salvo pode ter sido editado fora do jogo
local function isReadable(data: any): boolean
	return typeof(data.Settings) == "table"
		and typeof(data.Meta) == "table"
		and typeof(data.Meta.FirstLoginAt) == "number"
		and DataSchema.isStatsReadable(data.Stats)
		and DataSchema.isProgressReadable(data.Progress)
end

-- Soma só os segundos inteiros e guarda a fração, para nenhum intervalo contar duas vezes
local function countPlayTime(record: Record)
	local elapsed = math.floor((record.leftAt or os.clock()) - record.playTimeCountedAt)
	record.data.Stats.PlayTimeSeconds += elapsed
	record.playTimeCountedAt += elapsed
end

local function attach(userId: number, record: Record, profile: any)
	profile:AddUserId(userId) -- permite atender pedidos de exclusão de dados
	profile:Reconcile()
	if not isReadable(profile.Data) then
		warn(`[Data] registro de {userId} em formato inválido: nada será salvo`)
		profile:EndSession()
		return
	end

	profile.OnSessionEnd:Connect(function()
		-- Na saída o registro já foi removido, e no desligamento o fim da sessão é o esperado.
		-- Fora disso, outro servidor a assumiu
		if records[userId] == record and not ProfileStore.IsClosing then
			record.profile = nil
			warn(`[Data] sessão de {userId} encerrada: nada mais será salvo neste servidor`)
			notifySession(userId)
		end
	end)

	local data = profile.Data :: DataSchema.Data
	local now = os.time()
	if data.Meta.FirstLoginAt == 0 then
		data.Meta.FirstLoginAt = now
	end
	data.Meta.LastLoginAt = now
	DataSchema.mergeStats(data.Stats, record.data.Stats)
	DataSchema.mergeProgress(data.Progress, record.data.Progress)

	record.data = data
	record.profile = profile
	-- Dispara antes de cada gravação: periódica, na saída e no desligamento do servidor
	profile.OnSave:Connect(function()
		countPlayTime(record)
	end)
end

local function finishLoading(userId: number, record: Record)
	copySettings(record.data.Settings, record.pendingSettings)
	table.clear(record.pendingSettings)
	record.isLoading = false

	for _, thread in record.loadWaiters do
		task.spawn(thread)
	end
	table.clear(record.loadWaiters)

	-- Quem saiu, ou já voltou com outro registro, não é avisado
	if records[userId] == record then
		notifySession(userId)
	end
end

local function openSession(userId: number, record: Record)
	local profile = startSession(userId, record)
	if profile then
		attach(userId, record, profile)
	elseif records[userId] == record then
		warn(`[Data] sem sessão para {userId}: valores padrão, nada será salvo`)
	end
	finishLoading(userId, record)

	-- Saiu enquanto carregava
	if record.profile and records[userId] ~= record then
		record.profile:EndSession()
	end
end

-- Pausa a thread enquanto abre a sessão
function DataService.load(userId: number)
	if records[userId] then
		return
	end

	local record: Record = {
		data = DataSchema.getDefaults(),
		profile = nil,
		pendingSettings = {},
		isLoading = true,
		loadWaiters = {},
		playTimeCountedAt = os.clock(),
	}
	records[userId] = record

	-- Voltou antes de a abertura anterior terminar
	while openingSessions[userId] do
		task.wait()
	end
	if records[userId] ~= record then
		finishLoading(userId, record)
		return
	end

	openingSessions[userId] = true
	openSession(userId, record)
	openingSessions[userId] = nil
end

local function waitForLoad(record: Record)
	if record.isLoading then
		table.insert(record.loadWaiters, coroutine.running())
		coroutine.yield()
	end
end

-- Pausa a thread enquanto carrega. nil se o jogador não está em memória
function DataService.getSettings(userId: number): SettingsConfig.Settings?
	local record = records[userId]
	if not record then
		return nil
	end

	waitForLoad(record)

	local settings = SettingsModule.getDefaults()
	SettingsModule.apply(settings, record.data.Settings)

	return settings
end

-- changes já chega validado pelo SettingsService
function DataService.updateSettings(userId: number, changes: SettingsConfig.Settings): boolean
	local record = records[userId]
	if not record then
		return false
	end

	local target = if record.isLoading then record.pendingSettings else record.data.Settings
	copySettings(target, changes)

	return true
end

-- Durante o carregamento, a contagem fica em memória e é somada ao registro salvo quando ele chega
local function findStats(userId: number): DataSchema.Stats?
	local record = records[userId]

	return if record then record.data.Stats else nil
end

function DataService.addStat(userId: number, name: CounterName)
	local stats = findStats(userId) :: any
	if stats then
		stats[name] += 1
	end
end

function DataService.addWeaponKill(userId: number, weaponId: string)
	local stats = findStats(userId)
	if stats then
		stats.KillsByWeapon[weaponId] = (stats.KillsByWeapon[weaponId] or 0) + 1
	end
end

function DataService.recordKillStreak(userId: number, streak: number)
	local stats = findStats(userId)
	if stats then
		stats.BestKillStreak = math.max(stats.BestKillStreak, streak)
	end
end

-- Cópia com o tempo de jogo da sessão atual já somado
local function copyStats(record: Record): DataSchema.Stats
	countPlayTime(record)
	local stats = table.clone(record.data.Stats)
	stats.KillsByWeapon = table.clone(stats.KillsByWeapon)

	return stats
end

-- Cópia, sem esperar o carregamento. nil se o jogador não está em memória
function DataService.getStats(userId: number): DataSchema.Stats?
	local record = records[userId]

	return if record then copyStats(record) else nil
end

-- Pausa a thread enquanto carrega. nil sem sessão: falhou, foi perdida ou o jogador saiu
function DataService.loadStats(userId: number): DataSchema.Stats?
	local record = records[userId]
	if not record then
		return nil
	end

	waitForLoad(record)
	if records[userId] ~= record or not record.profile then
		return nil
	end

	return copyStats(record)
end

-- Como as estatísticas, a XP ganha durante o carregamento é somada quando o registro chega
function DataService.addXp(userId: number, amount: number)
	local record = records[userId]
	if record then
		record.data.Progress.Xp += amount
	end
end

-- nil sem sessão: carregando, falhou ou foi perdida
function DataService.getXp(userId: number): number?
	local record = records[userId]
	if not record or not record.profile then
		return nil
	end

	return record.data.Progress.Xp
end

-- Salva, libera a sessão e a memória de quem saiu
function DataService.release(userId: number)
	local record = records[userId]
	if not record then
		return
	end

	records[userId] = nil
	record.leftAt = os.clock()
	if record.profile then
		record.profile:EndSession()
	end
end

return table.freeze(DataService)
