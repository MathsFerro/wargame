--!strict
-- Entrada do Remote do ranking: limita a frequência, valida a categoria e delega ao
-- LeaderboardService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LeaderboardService = require(script.Parent.LeaderboardService)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)

local events = ReplicatedStorage:WaitForChild("Events")
local getLeaderboard = events:WaitForChild("GetLeaderboard") :: RemoteFunction

local limit = LeaderboardConfig.RateLimit
local rateLimiter = RateLimiterModule.new(limit.Burst, limit.RefillPerSecond)

-- nil se não for o Id de uma categoria
local function parseCategoryId(value: unknown): LeaderboardConfig.CategoryId?
	for _, category in LeaderboardConfig.Categories do
		if category.Id == value then
			return category.Id
		end
	end

	return nil
end

getLeaderboard.OnServerInvoke = function(
	player: Player,
	requestedId: unknown
): LeaderboardConfig.Response
	if not rateLimiter.allow(player) then
		return { Success = false, Message = "Please wait before trying again" }
	end

	local categoryId = parseCategoryId(requestedId)
	if not categoryId then
		return { Success = false, Message = "Unknown category" }
	end

	return LeaderboardService.get(player, categoryId)
end

Players.PlayerRemoving:Connect(rateLimiter.forget)
