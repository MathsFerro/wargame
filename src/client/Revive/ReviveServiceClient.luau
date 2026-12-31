--!strict
-- Envia ao server o pedido de usar um Self-revive ou, sem saldo, de abrir a compra, e recebe o aviso
-- da compra que ficou no saldo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)

export type Response = { Success: boolean, Message: string }

local events = ReplicatedStorage:WaitForChild("Events")
local revive = events:WaitForChild("Revive") :: RemoteFunction
local selfReviveSaved = events:WaitForChild("SelfReviveSaved") :: RemoteEvent

local ReviveServiceClient = {}

-- Pausa a thread até o server responder
function ReviveServiceClient.request(): Response
	local isOk, result = pcall(function()
		return revive:InvokeServer()
	end)
	if not isOk then
		warn(`[Revive] falha no pedido: {result}`)
		return { Success = false, Message = ReviveConfig.Button.FailureMessage }
	end

	return result
end

function ReviveServiceClient.onPurchaseSaved(callback: () -> ())
	selfReviveSaved.OnClientEvent:Connect(function()
		callback()
	end)
end

return table.freeze(ReviveServiceClient)
