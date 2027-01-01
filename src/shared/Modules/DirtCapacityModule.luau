--!strict
-- Máximo de terra conforme os passes comprados: a mesma conta no server, que decide, e na loja.
-- Quem chama diz como saber se o jogador tem um passe.

local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)

local DirtCapacityModule = {}

function DirtCapacityModule.getLimit(ownedCount: number): number
	return BlockPlacementConfig.CarryLimit + BlockPlacementConfig.CarryLimitStep * ownedCount
end

-- Quantos passes de terra o jogador tem e o primeiro, na ordem da loja, que falta (nil com todos).
-- Comprados fora de ordem contam do mesmo jeito
function DirtCapacityModule.readPasses(isOwned: (passKey: string) -> boolean): (number, string?)
	local ownedCount = 0
	local nextPassKey: string? = nil
	for _, passKey in BlockPlacementConfig.CapacityPasses do
		if isOwned(passKey) then
			ownedCount += 1
		elseif not nextPassKey then
			nextPassKey = passKey
		end
	end

	return ownedCount, nextPassKey
end

return table.freeze(DirtCapacityModule)
