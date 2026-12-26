--!strict
-- Pede ao server para agachar ou levantar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local setCrouching = events:WaitForChild("SetCrouching") :: RemoteFunction

local CrouchServiceClient = {}

-- Pausa a thread até o server responder. Retorna se o pedido foi aceito
function CrouchServiceClient.setCrouching(isCrouching: boolean): boolean
	local isSent, response = pcall(function()
		return setCrouching:InvokeServer(isCrouching)
	end)
	if not isSent then
		warn(`SetCrouching falhou: {response}`)
		return false
	end

	return response.Success
end

return table.freeze(CrouchServiceClient)
