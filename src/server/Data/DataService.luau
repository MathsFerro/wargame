--!strict
-- Único acesso ao registro salvo dos jogadores. O ProfileStore trava a sessão, grava
-- periodicamente, na saída e no desligamento do servidor. Sem sessão, os dados ficam só em memória,
-- para nunca sobrescrever o que está salvo.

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
	| "RankedWins"
	| "RankedFlagsCaptured"

export type CreditResult = "Credited" | "AlreadyCredited" | "NoSession"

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
		and DataSchema.isPurchasesReadable(data.Purchases)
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

function DataService.addWeaponXp(userId: number, weaponId: string, amount: number)
	local record = records[userId]
	if record then
		local weaponXp = record.data.Progress.WeaponXp
		weaponXp[weaponId] = (weaponXp[weaponId] or 0) + amount
	end
end

-- Cópia, sem esperar o carregamento. nil se o jogador não está em memória
function DataService.getWeaponXp(userId: number): { [string]: number }?
	local record = records[userId]

	return if record then table.clone(record.data.Progress.WeaponXp) else nil
end

-- Para o que só muda com a sessão ativa: fora dela, a mudança não seria gravada
local function findActiveData(userId: number): DataSchema.Data?
	local record = records[userId]
	if not record or not record.profile or not record.profile:IsActive() then
		return nil
	end

	return record.data
end

local function findPurchases(userId: number): DataSchema.Purchases?
	local data = findActiveData(userId)

	return if data then data.Purchases else nil
end

-- nil sem sessão: carregando, falhou ou foi perdida. O valor salvo pode ter sido editado fora do
-- jogo: o que não é texto vale como vazio, sem invalidar o registro
function DataService.getLastSeenUpdate(userId: number): string?
	local data = findActiveData(userId)
	if not data then
		return nil
	end

	local version: unknown = data.Meta.LastSeenUpdate

	return if typeof(version) == "string" then version else ""
end

-- version já chega validada pelo UpdatesService
function DataService.setLastSeenUpdate(userId: number, version: string)
	local data = findActiveData(userId)
	if data then
		data.Meta.LastSeenUpdate = version
	end
end

-- nil sem sessão: carregando, falhou ou foi perdida
function DataService.getSelfRevives(userId: number): number?
	local purchases = findPurchases(userId)

	return if purchases then purchases.SelfRevives else nil
end

-- Não pausa a thread: a conferência e o gasto são de uma vez
function DataService.spendSelfRevive(userId: number): boolean
	local purchases = findPurchases(userId)
	if not purchases or purchases.SelfRevives < 1 then
		return false
	end

	purchases.SelfRevives -= 1

	return true
end

-- Não pausa a thread. false sem sessão ou se o pacote já tinha sido entregue
function DataService.grantStarterPack(
	userId: number,
	selfRevives: number,
	xpBoostSeconds: number
): boolean
	local purchases = findPurchases(userId)
	if not purchases or not DataSchema.grantStarterPack(purchases, selfRevives, xpBoostSeconds) then
		return false
	end

	records[userId].profile:Save() -- grava em outra thread

	return true
end

-- true só na vez em que o boost começa
function DataService.startXpBoost(userId: number): boolean
	local purchases = findPurchases(userId)
	if not purchases or purchases.XpBoost.HasStarted or purchases.XpBoost.SecondsLeft <= 0 then
		return false
	end

	purchases.XpBoost.HasStarted = true

	return true
end

-- 0 sem sessão, antes de o boost começar e depois de ele acabar
function DataService.getXpBoostSeconds(userId: number): number
	local purchases = findPurchases(userId)
	if not purchases or not purchases.XpBoost.HasStarted then
		return 0
	end

	return purchases.XpBoost.SecondsLeft
end

function DataService.spendXpBoost(userId: number, seconds: number)
	local purchases = findPurchases(userId)
	if purchases then
		local boost = purchases.XpBoost
		boost.SecondsLeft = math.max(0, boost.SecondsLeft - seconds)
	end
end

-- 0 sem sessão
function DataService.getRationSeconds(userId: number): number
	local purchases = findPurchases(userId)

	return if purchases then purchases.RationSeconds else 0
end

function DataService.spendRation(userId: number, seconds: number)
	local purchases = findPurchases(userId)
	if purchases then
		purchases.RationSeconds = math.max(0, purchases.RationSeconds - seconds)
	end
end

-- Pausa a thread enquanto os dados carregam: na entrada, um recibo pendente pode chegar antes deles
function DataService.creditProduct(
	userId: number,
	purchaseId: string,
	credit: DataSchema.Credit
): CreditResult
	local record = records[userId]
	if record then
		waitForLoad(record)
	end

	local purchases = findPurchases(userId)
	if not purchases then
		return "NoSession"
	end

	return if DataSchema.creditProduct(purchases, purchaseId, credit)
		then "Credited"
		else "AlreadyCredited"
end

local function isPurchaseSaved(profile: any, purchaseId: string): boolean
	local purchases = profile.LastSavedData.Purchases

	return purchases ~= nil and table.find(purchases.ReceiptIds, purchaseId) ~= nil
end

-- Grava e pausa a thread até a compra aparecer no que foi salvo. false se a sessão acabar antes.
-- Se o jogador sair durante a espera, vale a gravação da saída
function DataService.waitForPurchaseSave(userId: number, purchaseId: string): boolean
	local record = records[userId]
	local profile = if record then record.profile else nil
	if not profile then
		return false
	end

	while not isPurchaseSaved(profile, purchaseId) do
		if not profile:IsActive() then
			return false
		end

		local lastSavedData = profile.LastSavedData
		profile:Save()
		-- A gravação pode ter terminado sem pausar, como no armazenamento simulado do Studio. Se ela
		-- falhar, a próxima gravação periódica é que avisa
		if profile.LastSavedData == lastSavedData then
			profile.OnAfterSave:Wait()
		end
		if not isPurchaseSaved(profile, purchaseId) then
			task.wait(storage.PurchaseSaveRetryDelay)
		end
	end

	return true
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
