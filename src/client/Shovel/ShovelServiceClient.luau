--!strict
-- Comunicação da pá com o server. Só envia a intenção; o dano é decidido lá.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local shovelHit = events:WaitForChild("ShovelHit") :: RemoteEvent

local ShovelServiceClient = {}

function ShovelServiceClient.hit(part: BasePart, point: Vector3)
	shovelHit:FireServer(part, point)
end

return table.freeze(ShovelServiceClient)
