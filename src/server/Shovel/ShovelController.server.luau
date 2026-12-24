--!strict
-- Entrada do Remote da pá: valida os argumentos e delega ao ShovelService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShovelService = require(script.Parent.ShovelService)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)

local events = ReplicatedStorage:WaitForChild("Events")
local shovelHit = events:WaitForChild("ShovelHit") :: RemoteEvent

shovelHit.OnServerEvent:Connect(function(player: Player, block: unknown, point: unknown)
	if typeof(block) ~= "Instance" or not block:IsA("BasePart") then
		return
	end

	if typeof(point) ~= "Vector3" or not VectorModule.isFinite(point) then
		return
	end

	ShovelService.hit(player, block, point)
end)
