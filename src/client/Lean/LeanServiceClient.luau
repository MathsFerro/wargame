--!strict
-- Pede ao server para inclinar, trocar de lado ou endireitar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local setLean = events:WaitForChild("SetLean") :: RemoteFunction

local LeanServiceClient = {}

-- side é -1, 0 ou 1. Pausa a thread até o server responder. Retorna se o pedido foi aceito
function LeanServiceClient.setLean(side: number): boolean
	local isSent, response = pcall(function()
		return setLean:InvokeServer(side)
	end)
	if not isSent then
		warn(`SetLean falhou: {response}`)
		return false
	end

	return response.Success
end

return table.freeze(LeanServiceClient)
