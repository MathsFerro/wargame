--!strict
-- O mapa do MapConfig com o id dado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapConfig = require(ReplicatedStorage.Shared.MapConfig)

local function findMap(mapId: string): MapConfig.Map?
	for _, map in MapConfig.Maps do
		if map.Id == mapId then
			return map
		end
	end

	return nil
end

return findMap
