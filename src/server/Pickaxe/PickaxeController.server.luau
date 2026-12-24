--!strict
-- Entrada do Remote da picareta: valida os argumentos e delega ao PickaxeService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PickaxeService = require(script.Parent.PickaxeService)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)

local events = ReplicatedStorage:WaitForChild("Events")
local pickaxeHit = events:WaitForChild("PickaxeHit") :: RemoteEvent

pickaxeHit.OnServerEvent:Connect(function(player: Player, block: unknown, point: unknown)
	if typeof(block) ~= "Instance" or not block:IsA("BasePart") then
		return
	end

	if typeof(point) ~= "Vector3" or not VectorModule.isFinite(point) then
		return
	end

	PickaxeService.hit(player, block, point)
end)
