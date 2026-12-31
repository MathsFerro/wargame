--!strict
-- Regra de desbloqueio dos itens do loadout, a mesma no server e no client.

local UnlockConfig = require(script.Parent.Parent.UnlockConfig)

local UnlockModule = {}

function UnlockModule.getRequiredLevel(itemId: string): number
	return UnlockConfig.RequiredLevels[itemId] or UnlockConfig.BaseLevel
end

-- Nome do pacote que libera o item; nil se ele é livre ou liberado pelo nível
function UnlockModule.getPackName(itemId: string): string?
	return UnlockConfig.PackNames[itemId]
end

-- Só pelo nível: a posse do passe é conferida à parte
function UnlockModule.isUnlocked(itemId: string, level: number): boolean
	if UnlockModule.getPackName(itemId) then
		return false
	end

	return level >= UnlockModule.getRequiredLevel(itemId)
end

-- nil se o item não está à venda por Robux
function UnlockModule.getPassId(itemId: string): number?
	local passId = UnlockConfig.PassIds[itemId]

	return if passId ~= UnlockConfig.NoPassId then passId else nil
end

function UnlockModule.getOwnedAttribute(itemId: string): string
	return UnlockConfig.OwnedAttributePrefix .. itemId
end

-- Ids liberados ao passar de um nível a outro, do menor nível exigido ao maior
function UnlockModule.getUnlockedBetween(previousLevel: number, level: number): { string }
	local itemIds = {}
	for itemId, requiredLevel in UnlockConfig.RequiredLevels do
		if requiredLevel > previousLevel and requiredLevel <= level then
			table.insert(itemIds, itemId)
		end
	end

	table.sort(itemIds, function(first, second)
		local firstLevel = UnlockModule.getRequiredLevel(first)
		local secondLevel = UnlockModule.getRequiredLevel(second)
		if firstLevel ~= secondLevel then
			return firstLevel < secondLevel
		end

		return first < second
	end)

	return itemIds
end

return table.freeze(UnlockModule)
