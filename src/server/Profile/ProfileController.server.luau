--!strict
-- Entrada do Remote do Profile: limita a frequência e delega ao ProfileService. Os argumentos do
-- client são ignorados: cada jogador só recebe os próprios dados.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)
local ProfileService = require(script.Parent.ProfileService)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)

local events = ReplicatedStorage:WaitForChild("Events")
local getProfile = events:WaitForChild("GetProfile") :: RemoteFunction

local limit = ProfileConfig.RateLimit
local rateLimiter = RateLimiterModule.new(limit.Burst, limit.RefillPerSecond)

getProfile.OnServerInvoke = function(player: Player): ProfileConfig.Response
	if not rateLimiter.allow(player) then
		return { Success = false, Message = "Please wait before trying again" }
	end

	return ProfileService.get(player)
end

Players.PlayerRemoving:Connect(rateLimiter.forget)
