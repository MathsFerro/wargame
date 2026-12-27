--!strict
-- Entrada dos Remotes dos gadgets: valida os argumentos, limita a frequência e delega.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local GadgetService = require(script.Parent.GadgetService)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)

local events = ReplicatedStorage:WaitForChild("Events")
local useGadget = events:WaitForChild("UseGadget") :: RemoteEvent
local gadgetCooldownChanged = events:WaitForChild("GadgetCooldownChanged") :: RemoteEvent

local limiter =
	RateLimiterModule.new(GadgetConfig.Server.RequestBurst, GadgetConfig.Server.RequestsPerSecond)

useGadget.OnServerEvent:Connect(function(player: Player, direction: unknown)
	if not limiter.allow(player) then
		return
	end

	if typeof(direction) ~= "Vector3" or not VectorModule.isFinite(direction) then
		return
	end

	if math.abs(direction.Magnitude - 1) > GadgetConfig.Server.DirectionTolerance then
		return
	end

	GadgetService.use(player, direction)
end)

GadgetService.observeCooldown(function(player, gadgetId, remaining, duration)
	gadgetCooldownChanged:FireClient(player, gadgetId, remaining, duration)
end)

Players.PlayerRemoving:Connect(limiter.forget)
