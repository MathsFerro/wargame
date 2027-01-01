--!strict
-- Entrada do Remote das novidades: limita a frequência e delega ao UpdatesService. Os argumentos do
-- client são ignorados: a versão gravada é sempre a do server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local UpdatesConfig = require(ReplicatedStorage.Shared.UpdatesConfig)
local UpdatesService = require(script.Parent.UpdatesService)

local events = ReplicatedStorage:WaitForChild("Events")
local updatesSeen = events:WaitForChild("UpdatesSeen") :: RemoteEvent

local limit = UpdatesConfig.RateLimit
local rateLimiter = RateLimiterModule.new(limit.Burst, limit.RefillPerSecond)

updatesSeen.OnServerEvent:Connect(function(player: Player)
	if rateLimiter.allow(player) then
		UpdatesService.markSeen(player)
	end
end)

Players.PlayerRemoving:Connect(rateLimiter.forget)
