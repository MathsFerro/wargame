--!strict
-- Envia ao server os pedidos de nascimento, de editar e de salvar o loadout.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)

export type Response = { Success: boolean, Message: string }

local events = ReplicatedStorage:WaitForChild("Events")
local deploy = events:WaitForChild("Deploy") :: RemoteFunction
local saveLoadout = events:WaitForChild("SaveLoadout") :: RemoteFunction
local editLoadout = events:WaitForChild("EditLoadout") :: RemoteEvent

local LoadoutServiceClient = {}

-- Pausa a thread até o server responder
local function send(
	remote: RemoteFunction,
	loadout: LoadoutConfig.Loadout,
	failureMessage: string
): Response
	local isOk, result = pcall(function()
		return remote:InvokeServer(
			loadout.Primary,
			loadout.Secondary,
			loadout.Gadget,
			loadout.Throwable
		)
	end)

	if not isOk then
		warn(`[Loadout] falha no pedido {remote.Name}: {result}`)
		return { Success = false, Message = failureMessage }
	end

	return result
end

function LoadoutServiceClient.deploy(loadout: LoadoutConfig.Loadout): Response
	return send(deploy, loadout, "Couldn't deploy. Try again")
end

-- Guarda a escolha para o próximo nascimento
function LoadoutServiceClient.save(loadout: LoadoutConfig.Loadout): Response
	return send(saveLoadout, loadout, "Couldn't save. Try again")
end

function LoadoutServiceClient.editLoadout()
	editLoadout:FireServer()
end

return table.freeze(LoadoutServiceClient)
