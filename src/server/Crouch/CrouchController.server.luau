--!strict
-- Entrada do Remote do agachar: valida o argumento e delega ao CrouchService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrouchService = require(script.Parent.CrouchService)

local events = ReplicatedStorage:WaitForChild("Events")
local setCrouching = events:WaitForChild("SetCrouching") :: RemoteFunction

setCrouching.OnServerInvoke = function(player: Player, isCrouching: unknown): CrouchService.Response
	if typeof(isCrouching) ~= "boolean" then
		return { Success = false, Message = "Invalid request" }
	end

	return CrouchService.setCrouching(player, isCrouching)
end
