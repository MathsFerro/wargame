--!strict
-- Avisos do server sobre a caixa médica. As caixas em si chegam pela replicação do mapa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local medKitHealed = events:WaitForChild("MedKitHealed") :: RemoteEvent

local MedKitServiceClient = {}

function MedKitServiceClient.onHealed(callback: () -> ())
	medKitHealed.OnClientEvent:Connect(callback)
end

return table.freeze(MedKitServiceClient)
