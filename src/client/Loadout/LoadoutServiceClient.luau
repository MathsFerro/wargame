--!strict
-- Envia ao server o pedido de nascimento e o de editar o loadout.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Response = { Success: boolean, Message: string }

local events = ReplicatedStorage:WaitForChild("Events")
local deploy = events:WaitForChild("Deploy") :: RemoteFunction
local editLoadout = events:WaitForChild("EditLoadout") :: RemoteEvent

local LoadoutServiceClient = {}

-- Pausa a thread até o server responder
function LoadoutServiceClient.deploy(loadout: WeaponConfig.Loadout): Response
	local isOk, result = pcall(function()
		return deploy:InvokeServer(loadout.Primary, loadout.Secondary)
	end)

	if not isOk then
		warn(`[Loadout] falha ao pedir o nascimento: {result}`)
		return { Success = false, Message = "Couldn't deploy. Try again" }
	end

	return result
end

function LoadoutServiceClient.editLoadout()
	editLoadout:FireServer()
end

return table.freeze(LoadoutServiceClient)
