--!strict
-- Recebe do server quem eliminou o jogador local.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)

local events = ReplicatedStorage:WaitForChild("Events")
local playerEliminated = events:WaitForChild("PlayerEliminated") :: RemoteEvent

local DeathCamServiceClient = {}

function DeathCamServiceClient.onEliminated(
	callback: (eliminator: ParticipantModule.Participant?) -> ()
)
	playerEliminated.OnClientEvent:Connect(callback)
end

return table.freeze(DeathCamServiceClient)
