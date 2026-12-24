--!strict
-- Comunicação da picareta com o server. Só envia a intenção; o dano é decidido lá.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local pickaxeHit = events:WaitForChild("PickaxeHit") :: RemoteEvent

local PickaxeServiceClient = {}

function PickaxeServiceClient.hit(block: BasePart, point: Vector3)
	pickaxeHit:FireServer(block, point)
end

return table.freeze(PickaxeServiceClient)
