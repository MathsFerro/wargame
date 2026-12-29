--!strict
-- Entrada dos Remotes do Binóculo: valida os argumentos, limita a frequência, delega e avisa as
-- marcações.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BinocularsConfig = require(ReplicatedStorage.Shared.BinocularsConfig)
local BinocularsService = require(script.Parent.BinocularsService)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local VectorModule = require(script.Parent.Parent.Modules.VectorModule)

local events = ReplicatedStorage:WaitForChild("Events")
local setBinocularsHeld = events:WaitForChild("SetBinocularsHeld") :: RemoteEvent
local binocularsAim = events:WaitForChild("BinocularsAim") :: UnreliableRemoteEvent
local markCompleted = events:WaitForChild("BinocularsMarkCompleted") :: RemoteEvent
local enemyMarked = events:WaitForChild("EnemyMarked") :: RemoteEvent

local config = BinocularsConfig.Server
local holdLimiter = RateLimiterModule.new(config.HoldBurst, config.HoldsPerSecond)
local aimLimiter = RateLimiterModule.new(config.AimBurst, config.AimsPerSecond)

setBinocularsHeld.OnServerEvent:Connect(function(player: Player, isHeld: unknown)
	if typeof(isHeld) ~= "boolean" then
		return
	end

	-- Sem limite para soltar: um pedido de parar nunca pode ser descartado
	if isHeld and not holdLimiter.allow(player) then
		return
	end

	BinocularsService.setHeld(player, isHeld)
end)

binocularsAim.OnServerEvent:Connect(function(player: Player, direction: unknown)
	if not aimLimiter.allow(player) then
		return
	end

	if typeof(direction) ~= "Vector3" or not VectorModule.isFinite(direction) then
		return
	end

	if math.abs(direction.Magnitude - 1) > config.DirectionTolerance then
		return
	end

	BinocularsService.setAim(player, direction)
end)

BinocularsService.observeCompletion(function(marker, team, targets)
	markCompleted:FireClient(marker)
	for _, teammate in team:GetPlayers() do
		for _, target in targets do
			enemyMarked:FireClient(teammate, target)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	holdLimiter.forget(player)
	aimLimiter.forget(player)
end)
