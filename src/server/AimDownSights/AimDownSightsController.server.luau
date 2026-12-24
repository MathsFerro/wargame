--!strict
-- Entrada do Remote da mira pela arma: valida o argumento e delega ao AimDownSightsService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimDownSightsService = require(script.Parent.AimDownSightsService)

local events = ReplicatedStorage:WaitForChild("Events")
local setAiming = events:WaitForChild("SetAiming") :: RemoteEvent

setAiming.OnServerEvent:Connect(function(player: Player, isAiming: unknown)
	if typeof(isAiming) ~= "boolean" then
		return
	end

	AimDownSightsService.setAiming(player, isAiming)
end)
