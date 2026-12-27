--!strict
-- Avisos do server sobre as caixas. As caixas em si chegam pela replicação do mapa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local boxDeployed = events:WaitForChild("BoxDeployed") :: RemoteEvent
local boxDestroyed = events:WaitForChild("BoxDestroyed") :: RemoteEvent

local DeployableBoxServiceClient = {}

function DeployableBoxServiceClient.onDeployed(callback: (position: Vector3) -> ())
	boxDeployed.OnClientEvent:Connect(callback)
end

function DeployableBoxServiceClient.onDestroyed(callback: (position: Vector3) -> ())
	boxDestroyed.OnClientEvent:Connect(callback)
end

return table.freeze(DeployableBoxServiceClient)
