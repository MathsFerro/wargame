--!strict
-- Entrada do Remote da mira: valida o argumento e delega ao AimService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimService = require(script.Parent.AimService)

local events = ReplicatedStorage:WaitForChild("Events")
local updateAim = events:WaitForChild("UpdateAim") :: UnreliableRemoteEvent

updateAim.OnServerEvent:Connect(function(player: Player, pitch: unknown)
	-- NaN é o único valor diferente de si mesmo
	if typeof(pitch) ~= "number" or pitch ~= pitch or math.abs(pitch) == math.huge then
		return
	end

	AimService.update(player, pitch)
end)
