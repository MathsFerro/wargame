--!strict
-- Avisa o server quando o jogador começa ou para de correr.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local setSprinting = events:WaitForChild("SetSprinting") :: RemoteEvent

local SprintServiceClient = {}

function SprintServiceClient.setSprinting(isSprinting: boolean)
	setSprinting:FireServer(isSprinting)
end

return table.freeze(SprintServiceClient)
