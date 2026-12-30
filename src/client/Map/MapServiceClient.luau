--!strict
-- Pedidos ao server sobre os mapas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type Response = { Success: boolean, Message: string }

local MapServiceClient = {}

function MapServiceClient.vote(mapId: string): Response
	local events = ReplicatedStorage:WaitForChild("Events")
	local voteMap = events:WaitForChild("VoteMap") :: RemoteFunction
	local isOk, response = pcall(voteMap.InvokeServer, voteMap, mapId)
	if not isOk then
		warn(`[Map] falha ao votar: {response}`)
		return { Success = false, Message = "Couldn't vote" }
	end

	return response
end

return table.freeze(MapServiceClient)
