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
	PlayTimeSeconds: number,
}

export type Progress = {
	Xp: number, -- total; o nível é derivado dela
}

export type Purchases = {
	SelfRevives: number, -- saldo
	ReceiptIds: { string }, -- os últimos PurchaseId creditados, do mais antigo para o mais novo
}

export type Data = {
	Version: number, -- para converter registros antigos quando o formato mudar
	Settings: SettingsConfig.Settings,
	Stats: Stats,
	Progress: Progress,
	Purchases: Purchases,
	Meta: { FirstLoginAt: number, LastLoginAt: number }, -- os.time()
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
			PlayTimeSeconds = 0,
		},
		Progress = { Xp = 0 },
		Purchases = { SelfRevives = 0, ReceiptIds = {} },
		Meta = { FirstLoginAt = 0, LastLoginAt = 0 },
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
function DataSchema.isProgressReadable(progress: any): boolean
	return typeof(progress) == "table"
		and typeof(progress.Xp) == "number"
		and progress.Xp >= 0
		and progress.Xp < math.huge
end

-- Recusa saldo negativo, fracionário, NaN e infinito
function DataSchema.isPurchasesReadable(purchases: any): boolean
	if typeof(purchases) ~= "table" or typeof(purchases.ReceiptIds) ~= "table" then
		return false
	end

	for _, receiptId in purchases.ReceiptIds do
		if typeof(receiptId) ~= "string" then
			return false
		end
	end

	local balance = purchases.SelfRevives

	return typeof(balance) == "number" and balance >= 0 and balance < math.huge and balance % 1 == 0
end

-- Soma o saldo e guarda o recibo juntos, para uma gravação nunca levar só um dos dois. false se a
-- compra já tinha sido creditada
function DataSchema.creditSelfRevives(
	purchases: Purchases,
	purchaseId: string,
	amount: number
): boolean
	if table.find(purchases.ReceiptIds, purchaseId) then
		return false
	end

	purchases.SelfRevives += amount
	table.insert(purchases.ReceiptIds, purchaseId)
	while #purchases.ReceiptIds > MAX_RECEIPT_IDS do
		table.remove(purchases.ReceiptIds, 1)
	end

	return true
end

-- Soma em target o que foi ganho antes de o registro salvo chegar
function DataSchema.mergeProgress(target: Progress, pending: Progress)
	target.Xp += pending.Xp
end

return table.freeze(DataSchema)
