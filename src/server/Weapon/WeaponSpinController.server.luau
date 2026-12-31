--!strict
-- Entrada do Remote do giro dos canos: valida o argumento e delega ao WeaponSpinService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponSpinService = require(script.Parent.WeaponSpinService)

local events = ReplicatedStorage:WaitForChild("Events")
local setSpinning = events:WaitForChild("SetSpinning") :: RemoteEvent

setSpinning.OnServerEvent:Connect(function(player: Player, isSpinning: unknown)
	if typeof(isSpinning) ~= "boolean" then
		return
	end

	WeaponSpinService.setSpinning(player, isSpinning)
end)
