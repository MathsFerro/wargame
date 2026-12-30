--!strict
-- Comunicação da escolha e da troca de time com o server. Só envia a intenção; o resultado vem dele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local chooseTeam = events:WaitForChild("ChooseTeam") :: RemoteFunction
local switchTeam = events:WaitForChild("SwitchTeam") :: RemoteFunction

export type Response = { Success: boolean, Message: string }

local TeamServiceClient = {}

local function invoke(remote: RemoteFunction, ...: any): Response
	local isOk, result = pcall(remote.InvokeServer, remote, ...)
	if not isOk then
		warn(`[Team] falha no pedido de {remote.Name}: {result}`)
		return { Success = false, Message = "Couldn't reach the server" }
	end

	return result
end

function TeamServiceClient.chooseTeam(teamName: string): Response
	return invoke(chooseTeam, teamName)
end

function TeamServiceClient.switchTeam(): Response
	return invoke(switchTeam)
end

return table.freeze(TeamServiceClient)
