--!strict
-- Avisos do server sobre os golpes aceitos que tiram terra, de pilhas e de Caixas de Terra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local dirtPileDug = events:WaitForChild("DirtPileDug") :: UnreliableRemoteEvent

local DirtPileServiceClient = {}

function DirtPileServiceClient.onDug(callback: (point: Vector3) -> ())
	dirtPileDug.OnClientEvent:Connect(callback)
end

return table.freeze(DirtPileServiceClient)
