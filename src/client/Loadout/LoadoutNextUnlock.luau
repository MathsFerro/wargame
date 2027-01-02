--!strict
-- Próximo desbloqueio do jogador: o item de menor nível acima do nível dele, sem passe comprado, de
-- qualquer slot, e quanto da XP até esse nível já foi feita. Só para a tela: quem libera é o server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local UnlockConfig = require(ReplicatedStorage.Shared.UnlockConfig)

-- Desempate entre itens do mesmo nível
local SLOT_ORDER: { [LoadoutConfig.Slot]: number } = {
	Primary = 1,
	Secondary = 2,
	Gadget = 3,
	Throwable = 4,
}

-- Meio ponto dentro do nível: no limite exato, o arredondamento poderia cair no nível anterior
local INSIDE_LEVEL = 0.5

-- XP total para chegar a cada nível, pelo índice. Cresce conforme os níveis são pedidos
local xpToReach: { number } = { 0 }

local LoadoutNextUnlock = {}

local function getXpToReach(level: number): number
	for reached = #xpToReach + 1, level do
		local previous = xpToReach[reached - 1]
		xpToReach[reached] = previous + LevelModule.fromXp(previous + INSIDE_LEVEL).xpToNext
	end

	return xpToReach[level]
end

local function isBefore(item: LoadoutCatalog.Item, other: LoadoutCatalog.Item): boolean
	if item.RequiredLevel ~= other.RequiredLevel then
		return item.RequiredLevel < other.RequiredLevel
	end
	if item.Slot ~= other.Slot then
		return SLOT_ORDER[item.Slot] < SLOT_ORDER[other.Slot]
	end

	return item.SortOrder < other.SortOrder
end

-- Nível do último desbloqueio já alcançado: de onde a barra do próximo começa
local function findReachedUnlockLevel(level: number): number
	local reached = UnlockConfig.BaseLevel
	for _, item in LoadoutCatalog.Items do
		if not item.PackName and item.RequiredLevel <= level then
			reached = math.max(reached, item.RequiredLevel)
		end
	end

	return reached
end

-- nil quando não sobra item para liberar pelo nível. Item de pacote não conta: nenhum nível o libera
function LoadoutNextUnlock.find(
	level: number,
	isOwned: (itemId: string) -> boolean
): LoadoutCatalog.Item?
	local nextItem: LoadoutCatalog.Item? = nil
	for itemId, item in LoadoutCatalog.Items do
		local isPending = not item.PackName and item.RequiredLevel > level and not isOwned(itemId)
		if isPending and (not nextItem or isBefore(item, nextItem)) then
			nextItem = item
		end
	end

	return nextItem
end

-- De 0 a 1: a XP feita desde o último desbloqueio alcançado, sobre a que separa os dois níveis
function LoadoutNextUnlock.getProgress(
	item: LoadoutCatalog.Item,
	level: number,
	totalXp: number
): number
	local start = getXpToReach(findReachedUnlockLevel(level))
	local target = getXpToReach(item.RequiredLevel)
	if target <= start then
		return 1
	end

	return math.clamp((totalXp - start) / (target - start), 0, 1)
end

return table.freeze(LoadoutNextUnlock)
