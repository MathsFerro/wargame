--!strict
-- Colunas da trilha de níveis de um slot: uma por nível que tem item, com os itens desse nível
-- empilhados, e a do pacote no fim. Nível com mais itens do que cabe empilhado abre outra coluna.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)

local config = LoadoutConfig.Screen.Track

export type Column = {
	level: number?, -- nil na coluna do pacote, que nenhum nível libera
	hasNode: boolean, -- a coluna a mais de um nível cheio não repete o nó
	items: { LoadoutCatalog.Item }, -- de cima para baixo
}

local columnsBySlot: { [LoadoutConfig.Slot]: { Column } } = {}

local LoadoutTrackColumns = {}

-- Na ordem da tela: pelo nível e, no fim, os de pacote
local function listItems(slot: LoadoutConfig.Slot): { LoadoutCatalog.Item }
	local items = {}
	for _, item in LoadoutCatalog.Items do
		if item.Slot == slot then
			table.insert(items, item)
		end
	end
	table.sort(items, function(first, second)
		return first.SortOrder < second.SortOrder
	end)

	return items
end

local function build(slot: LoadoutConfig.Slot): { Column }
	local columns: { Column } = {}
	for _, item in listItems(slot) do
		local level = if item.PackName then nil else item.RequiredLevel
		local last = columns[#columns]
		local isNewNode = not last or last.level ~= level
		if isNewNode or #last.items >= config.MaxRows then
			last = { level = level, hasNode = isNewNode, items = {} }
			table.insert(columns, last)
		end
		table.insert(last.items, item)
	end

	return columns
end

-- Da esquerda para a direita. O catálogo não muda em jogo: cada slot é montado uma vez
function LoadoutTrackColumns.get(slot: LoadoutConfig.Slot): { Column }
	local columns = columnsBySlot[slot]
	if not columns then
		columns = build(slot)
		columnsBySlot[slot] = columns
	end

	return columns
end

return table.freeze(LoadoutTrackColumns)
