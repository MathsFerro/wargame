--!strict
-- Avisa o server quando o jogador começa ou para de mirar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")
local setAiming = events:WaitForChild("SetAiming") :: RemoteEvent

local AimDownSightsServiceClient = {}

function AimDownSightsServiceClient.setAiming(isAiming: boolean)
	setAiming:FireServer(isAiming)
end

return table.freeze(AimDownSightsServiceClient)
