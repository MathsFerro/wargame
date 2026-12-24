--!strict
-- Comunicação da troca de time com o server. Só envia a intenção; o resultado vem dele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local switchTeam = events:WaitForChild("SwitchTeam") :: RemoteFunction

export type Response = { Success: boolean, Message: string }

local TeamServiceClient = {}

function TeamServiceClient.switchTeam(): Response
	local isOk, result = pcall(switchTeam.InvokeServer, switchTeam)
	if not isOk then
		warn(`[Team] falha ao pedir a troca de time: {result}`)
		return { Success = false, Message = "Couldn't reach the server" }
	end

	return result
end

return table.freeze(TeamServiceClient)
