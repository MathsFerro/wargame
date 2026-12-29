--!strict
-- Comunicação da pá com o server. Só envia a intenção; o dano é decidido lá.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local shovelHit = events:WaitForChild("ShovelHit") :: RemoteEvent

local shovelSwing = events:WaitForChild("ShovelSwing") :: RemoteEvent

local ShovelServiceClient = {}

-- Todo golpe, mesmo sem acertar nada: é o que os outros ouvem
function ShovelServiceClient.swing()
	shovelSwing:FireServer()
end

function ShovelServiceClient.hit(part: BasePart, point: Vector3)
	shovelHit:FireServer(part, point)
end

return table.freeze(ShovelServiceClient)
