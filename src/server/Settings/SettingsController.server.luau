--!strict
-- Entrada dos Remotes das settings: limita a frequência e delega ao SettingsService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsService = require(script.Parent.SettingsService)

local events = ReplicatedStorage:WaitForChild("Events")
local getSettings = events:WaitForChild("GetSettings") :: RemoteFunction
local saveSettings = events:WaitForChild("SaveSettings") :: RemoteEvent

local limit = SettingsConfig.RateLimit
local readLimiter = RateLimiterModule.new(limit.Burst, limit.RefillPerSecond)
local saveLimiter = RateLimiterModule.new(limit.Burst, limit.RefillPerSecond)

getSettings.OnServerInvoke = function(player: Player): SettingsService.Response
	if not readLimiter.allow(player) then
		return { Success = false, Message = "Please wait before trying again" }
	end

	return SettingsService.get(player)
end

saveSettings.OnServerEvent:Connect(function(player: Player, request: unknown)
	if saveLimiter.allow(player) then
		SettingsService.save(player, request)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	readLimiter.forget(player)
	saveLimiter.forget(player)
end)
