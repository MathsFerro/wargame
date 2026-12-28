--!strict
-- Entrada dos Remotes dos arremessáveis: valida os argumentos, limita a frequência e delega.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local ThrowableService = require(script.Parent.ThrowableService)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)

local events = ReplicatedStorage:WaitForChild("Events")
local throwItem = events:WaitForChild("ThrowItem") :: RemoteEvent
local countChanged = events:WaitForChild("ThrowableCountChanged") :: RemoteEvent
local thrown = events:WaitForChild("ThrowableThrown") :: RemoteEvent
local exploded = events:WaitForChild("ThrowableExploded") :: RemoteEvent

local limiter = RateLimiterModule.new(
	ThrowableConfig.Server.RequestBurst,
	ThrowableConfig.Server.RequestsPerSecond
)

throwItem.OnServerEvent:Connect(function(player: Player, origin: unknown, direction: unknown)
	if not limiter.allow(player) then
		return
	end

	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then
		return
	end

	if not VectorModule.isFinite(origin) or not VectorModule.isFinite(direction) then
		return
	end

	if math.abs(direction.Magnitude - 1) > ThrowableConfig.Server.DirectionTolerance then
		return
	end

	ThrowableService.throw(player, origin, direction)
end)

ThrowableService.observeCount(function(player, throwableId, count)
	countChanged:FireClient(player, throwableId, count)
end)

ThrowableService.observeFlights(function(flight)
	thrown:FireAllClients(flight)
end, function(flightId, position, throwableId)
	exploded:FireAllClients(flightId, position, throwableId)
end)

Players.PlayerRemoving:Connect(limiter.forget)
