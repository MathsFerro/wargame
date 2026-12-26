--!strict
-- Entrada do Remote da pá: valida os argumentos, delega ao ShovelService e avisa os golpes aos outros.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

local ShovelService = require(script.Parent.ShovelService)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)

local events = ReplicatedStorage:WaitForChild("Events")
local shovelHit = events:WaitForChild("ShovelHit") :: RemoteEvent
local weaponSound = events:WaitForChild("WeaponSound") :: RemoteEvent

-- Quem golpeou já ouviu o próprio som no client, sem esperar o server
ShovelService.observeSwing(function(swinger: Player)
	for _, player in Players:GetPlayers() do
		if player ~= swinger then
			weaponSound:FireClient(player, swinger.Character, ShovelConfig.ToolName, "Swing")
		end
	end
end)

shovelHit.OnServerEvent:Connect(function(player: Player, block: unknown, point: unknown)
	if typeof(block) ~= "Instance" or not block:IsA("BasePart") then
		return
	end

	if typeof(point) ~= "Vector3" or not VectorModule.isFinite(point) then
		return
	end

	ShovelService.hit(player, block, point)
end)
