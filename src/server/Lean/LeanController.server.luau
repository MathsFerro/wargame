--!strict
-- Entrada do Remote da inclinação: valida o argumento e delega ao LeanService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeanService = require(script.Parent.LeanService)

local events = ReplicatedStorage:WaitForChild("Events")
local setLean = events:WaitForChild("SetLean") :: RemoteFunction

setLean.OnServerInvoke = function(player: Player, side: unknown): LeanService.Response
	if type(side) ~= "number" or (side ~= -1 and side ~= 0 and side ~= 1) then
		return { Success = false, Message = "Invalid request" }
	end

	return LeanService.setLean(player, side)
end
