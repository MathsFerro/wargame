--!strict
-- O que a tela de loadout oferece em cada slot: as armas, os gadgets e os arremessáveis dos
-- catálogos, no mesmo formato.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local UnlockModule = require(ReplicatedStorage.Shared.Modules.UnlockModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Item = {
	Id: string,
	DisplayName: string,
	Category: string, -- classe do item, ao lado do nome no painel
	Slot: LoadoutConfig.Slot,
	-- Posição na seção: pelo nível exigido e, no empate, pelo MenuOrder. Os de pacote vêm no fim
	SortOrder: number,
	RequiredLevel: number,
	PackName: string?, -- com ele, só o passe do pacote libera o item, e o nível não conta
	Weapon: WeaponConfig.Weapon?, -- com ele, o painel mostra os atributos
	Description: string?, -- sem atributos, o painel mostra este texto
}

-- Classe dos itens que não são armas
local GADGET_CATEGORY = "GADGET"
local THROWABLE_CATEGORY = "THROWABLE"

-- Maior que qualquer MenuOrder, para o nível sempre pesar mais
local LEVEL_WEIGHT = 1000
-- No lugar do nível dos itens de pacote: maior que qualquer nível exigido
local PACK_SORT_LEVEL = 1000

local items: { [string]: Item } = {}

local function getSortOrder(itemId: string, menuOrder: number): number
	local level = if UnlockModule.getPackName(itemId)
		then PACK_SORT_LEVEL
		else UnlockModule.getRequiredLevel(itemId)

	return level * LEVEL_WEIGHT + menuOrder
end

for id, weapon in WeaponConfig.Weapons do
	items[id] = table.freeze({
		Id = id,
		DisplayName = weapon.DisplayName,
		Category = weapon.Category,
		Slot = weapon.Slot :: LoadoutConfig.Slot,
		SortOrder = getSortOrder(id, weapon.MenuOrder),
		RequiredLevel = UnlockModule.getRequiredLevel(id),
		PackName = UnlockModule.getPackName(id),
		Weapon = weapon,
	})
end

for id, gadget in GadgetConfig.Gadgets do
	items[id] = table.freeze({
		Id = id,
		DisplayName = gadget.DisplayName,
		Category = GADGET_CATEGORY,
		Slot = "Gadget" :: LoadoutConfig.Slot,
		SortOrder = getSortOrder(id, gadget.MenuOrder),
		RequiredLevel = UnlockModule.getRequiredLevel(id),
		PackName = UnlockModule.getPackName(id),
		Description = gadget.Description,
	})
end

for id, throwable in ThrowableConfig.Throwables do
	items[id] = table.freeze({
		Id = id,
		DisplayName = throwable.DisplayName,
		Category = THROWABLE_CATEGORY,
		Slot = "Throwable" :: LoadoutConfig.Slot,
		SortOrder = getSortOrder(id, throwable.MenuOrder),
		RequiredLevel = UnlockModule.getRequiredLevel(id),
		PackName = UnlockModule.getPackName(id),
		Description = throwable.Description,
	})
end

-- O primeiro da seção, na ordem da tela
local function findFirstId(slot: LoadoutConfig.Slot): string
	local first: Item? = nil
	for _, item in items do
		if item.Slot == slot and (not first or item.SortOrder < first.SortOrder) then
			first = item
		end
	end
	assert(first, `seção "{slot}" sem itens`)

	return first.Id
end

return table.freeze({ Items = table.freeze(items), findFirstId = findFirstId })
