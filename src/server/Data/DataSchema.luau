--!strict
-- Formato do registro salvo de cada jogador e o registro de quem nunca jogou.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsModule = require(ReplicatedStorage.Shared.Modules.SettingsModule)

export type Stats = {
	Kills: number,
	Deaths: number,
	Assists: number,
	Headshots: number,
	BestKillStreak: number,
	KillsByWeapon: { [string]: number },
	BlocksPlaced: number,
	BlocksDestroyed: number,
	Wins: number,
	Losses: number,
	Draws: number,
	FlagsCaptured: number,
	-- Só com jogador real no time inimigo, para o ranking global
	RankedWins: number,
	RankedFlagsCaptured: number,
	PlayTimeSeconds: number,
}

export type Progress = {
	Xp: number, -- total; o nível é derivado dela
	WeaponXp: { [string]: number }, -- total por arma, pelo Id do WeaponConfig
}

export type XpBoost = {
	SecondsLeft: number,
	HasStarted: boolean, -- o tempo só corre depois do primeiro nascimento
}

export type Purchases = {
	SelfRevives: number, -- saldo
	ReceiptIds: { string }, -- os últimos PurchaseId creditados, do mais antigo para o mais novo
	-- Os Self-revive e o boost do Starter Pack já foram entregues. Não é a posse do passe
	IsStarterPackGranted: boolean,
	XpBoost: XpBoost,
	RationSeconds: number, -- da Ração que o jogador comprou e o time dele ainda não gastou
}

-- O que uma compra de Developer Product soma
export type Credit = {
	SelfRevives: number,
	RationSeconds: number,
	XpBoostSeconds: number,
}

export type Meta = {
	FirstLoginAt: number, -- os.time()
	LastLoginAt: number, -- os.time()
	LastSeenUpdate: string, -- última versão vista na aba de novidades; vazia se nenhuma
}

export type Data = {
	Version: number, -- para converter registros antigos quando o formato mudar
	Settings: SettingsConfig.Settings,
	Stats: Stats,
	Progress: Progress,
	Purchases: Purchases,
	Meta: Meta,
}

local VERSION = 1
-- Um recibo repetido só chega perto da compra: os mais antigos podem ser esquecidos
local MAX_RECEIPT_IDS = 100

local DataSchema = {}

-- Uma tabela nova a cada chamada: quem recebe pode alterar
function DataSchema.getDefaults(): Data
	return {
		Version = VERSION,
		Settings = SettingsModule.getDefaults(),
		Stats = {
			Kills = 0,
			Deaths = 0,
			Assists = 0,
			Headshots = 0,
			BestKillStreak = 0,
			KillsByWeapon = {},
			BlocksPlaced = 0,
			BlocksDestroyed = 0,
			Wins = 0,
			Losses = 0,
			Draws = 0,
			FlagsCaptured = 0,
			RankedWins = 0,
			RankedFlagsCaptured = 0,
			PlayTimeSeconds = 0,
		},
		Progress = { Xp = 0, WeaponXp = {} },
		Purchases = {
			SelfRevives = 0,
			ReceiptIds = {},
			IsStarterPackGranted = false,
			XpBoost = { SecondsLeft = 0, HasStarted = false },
			RationSeconds = 0,
		},
		Meta = { FirstLoginAt = 0, LastLoginAt = 0, LastSeenUpdate = "" },
	}
end

-- O que está salvo pode ter sido editado fora do jogo
function DataSchema.isStatsReadable(stats: any): boolean
	if typeof(stats) ~= "table" then
		return false
	end

	for name, value in DataSchema.getDefaults().Stats :: any do
		if typeof(stats[name]) ~= typeof(value) then
			return false
		end
	end

	for _, kills in stats.KillsByWeapon do
		if typeof(kills) ~= "number" then
			return false
		end
	end

	return true
end

-- Soma em target o que foi contado antes de o registro salvo chegar
function DataSchema.mergeStats(target: Stats, pending: Stats)
	local totals = target :: any
	for name, value in pending :: any do
		if name == "BestKillStreak" then
			totals[name] = math.max(totals[name], value)
		elseif name ~= "KillsByWeapon" then
			totals[name] += value
		end
	end

	for weaponId, kills in pending.KillsByWeapon do
		target.KillsByWeapon[weaponId] = (target.KillsByWeapon[weaponId] or 0) + kills
	end
end

-- Recusa negativos, NaN e infinito
local function isAmountReadable(amount: any): boolean
	return typeof(amount) == "number" and amount >= 0 and amount < math.huge
end

function DataSchema.isProgressReadable(progress: any): boolean
	if typeof(progress) ~= "table" or typeof(progress.WeaponXp) ~= "table" then
		return false
	end

	for _, xp in progress.WeaponXp do
		if not isAmountReadable(xp) then
			return false
		end
	end

	return isAmountReadable(progress.Xp)
end

local function isXpBoostReadable(boost: any): boolean
	return typeof(boost) == "table"
		and typeof(boost.HasStarted) == "boolean"
		and isAmountReadable(boost.SecondsLeft)
end

-- Recusa também saldo fracionário
function DataSchema.isPurchasesReadable(purchases: any): boolean
	if typeof(purchases) ~= "table" or typeof(purchases.ReceiptIds) ~= "table" then
		return false
	end

	for _, receiptId in purchases.ReceiptIds do
		if typeof(receiptId) ~= "string" then
			return false
		end
	end

	return isAmountReadable(purchases.SelfRevives)
		and purchases.SelfRevives % 1 == 0
		and typeof(purchases.IsStarterPackGranted) == "boolean"
		and isXpBoostReadable(purchases.XpBoost)
		and isAmountReadable(purchases.RationSeconds)
end

-- Soma o que foi comprado e guarda o recibo juntos, para uma gravação nunca levar só um dos dois.
-- false se a compra já tinha sido creditada
function DataSchema.creditProduct(purchases: Purchases, purchaseId: string, credit: Credit): boolean
	if table.find(purchases.ReceiptIds, purchaseId) then
		return false
	end

	purchases.SelfRevives += credit.SelfRevives
	purchases.RationSeconds += credit.RationSeconds
	if credit.XpBoostSeconds > 0 then
		purchases.XpBoost.SecondsLeft += credit.XpBoostSeconds
		-- Comprado, corre assim que o jogador estiver jogando, sem esperar um nascimento
		purchases.XpBoost.HasStarted = true
	end
	table.insert(purchases.ReceiptIds, purchaseId)
	while #purchases.ReceiptIds > MAX_RECEIPT_IDS do
		table.remove(purchases.ReceiptIds, 1)
	end

	return true
end

-- Marca, saldo e boost mudam juntos, para uma gravação nunca levar só uma parte. false se já tinha
-- sido entregue
function DataSchema.grantStarterPack(
	purchases: Purchases,
	selfRevives: number,
	xpBoostSeconds: number
): boolean
	if purchases.IsStarterPackGranted then
		return false
	end

	purchases.IsStarterPackGranted = true
	purchases.SelfRevives += selfRevives
	-- Soma ao tempo comprado, que pode já estar correndo
	if purchases.XpBoost.SecondsLeft <= 0 then
		purchases.XpBoost.HasStarted = false
	end
	purchases.XpBoost.SecondsLeft += xpBoostSeconds

	return true
end

-- Soma em target o que foi ganho antes de o registro salvo chegar
function DataSchema.mergeProgress(target: Progress, pending: Progress)
	target.Xp += pending.Xp
	for weaponId, xp in pending.WeaponXp do
		target.WeaponXp[weaponId] = (target.WeaponXp[weaponId] or 0) + xp
	end
end

return table.freeze(DataSchema)
