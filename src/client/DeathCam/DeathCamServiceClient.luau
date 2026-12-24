--!strict
-- Recebe do server quem eliminou o jogador local.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local playerEliminated = events:WaitForChild("PlayerEliminated") :: RemoteEvent

local DeathCamServiceClient = {}

function DeathCamServiceClient.onEliminated(callback: (eliminator: Player?) -> ())
	playerEliminated.OnClientEvent:Connect(callback)
end

return table.freeze(DeathCamServiceClient)
