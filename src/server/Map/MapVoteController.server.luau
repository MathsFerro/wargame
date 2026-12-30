--!strict
-- Entrada da votação: recebe o voto de cada jogador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapConfig = require(ReplicatedStorage.Shared.MapConfig)
local MapVoteService = require(script.Parent.MapVoteService)
local RateLimiterModule = require(script.Parent.Parent.Modules.RateLimiterModule)

local events = ReplicatedStorage:WaitForChild("Events")
local voteMap = events:WaitForChild("VoteMap") :: RemoteFunction

local rateLimiter =
	RateLimiterModule.new(MapConfig.VoteRateLimit.Burst, MapConfig.VoteRateLimit.RefillPerSecond)

voteMap.OnServerInvoke = function(player: Player, mapId: unknown): MapVoteService.Response
	if typeof(mapId) ~= "string" then
		return { Success = false, Message = "Invalid map" }
	end
	if not rateLimiter.allow(player) then
		return { Success = false, Message = "Too many requests" }
	end

	return MapVoteService.vote(player, mapId)
end

Players.PlayerRemoving:Connect(rateLimiter.forget)
