--!strict
-- Pedido de uso e aviso de escudo recebido. As caixas em si chegam pela replicação do mapa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local useShieldBox = events:WaitForChild("UseShieldBox") :: RemoteEvent
local shieldReceived = events:WaitForChild("ShieldReceived") :: RemoteEvent

local ShieldBoxServiceClient = {}

function ShieldBoxServiceClient.use(model: Model)
	useShieldBox:FireServer(model)
end

function ShieldBoxServiceClient.onShieldReceived(callback: () -> ())
	shieldReceived.OnClientEvent:Connect(callback)
end

return table.freeze(ShieldBoxServiceClient)
