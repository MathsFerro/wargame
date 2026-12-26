--!strict
-- Entrada do Remote da corrida: valida o argumento e delega ao SprintService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SprintService = require(script.Parent.SprintService)

local events = ReplicatedStorage:WaitForChild("Events")
local setSprinting = events:WaitForChild("SetSprinting") :: RemoteEvent

setSprinting.OnServerEvent:Connect(function(player: Player, isSprinting: unknown)
	if typeof(isSprinting) ~= "boolean" then
		return
	end

	SprintService.setSprinting(player, isSprinting)
end)
