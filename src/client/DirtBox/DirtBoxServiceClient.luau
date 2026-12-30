--!strict
-- Avisos do server sobre os golpes aceitos que tiram terra das Caixas de Terra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local dirtBoxDug = events:WaitForChild("DirtBoxDug") :: UnreliableRemoteEvent

local DirtBoxServiceClient = {}

function DirtBoxServiceClient.onDug(callback: (point: Vector3) -> ())
	dirtBoxDug.OnClientEvent:Connect(callback)
end

return table.freeze(DirtBoxServiceClient)
