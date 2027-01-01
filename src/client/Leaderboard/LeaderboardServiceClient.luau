--!strict
-- Pede ao server uma categoria do ranking global.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)

local events = ReplicatedStorage:WaitForChild("Events")
local getLeaderboard = events:WaitForChild("GetLeaderboard") :: RemoteFunction

local LeaderboardServiceClient = {}

-- Pausa a thread até o server responder. nil se a categoria não estiver disponível
function LeaderboardServiceClient.load(
	categoryId: LeaderboardConfig.CategoryId
): LeaderboardConfig.Response?
	local isOk, result = pcall(function()
		return getLeaderboard:InvokeServer(categoryId)
	end)

	if not isOk or not result.Success then
		warn(`[Leaderboard] falha ao carregar: {if isOk then result.Message else result}`)
		return nil
	end

	return result
end

return table.freeze(LeaderboardServiceClient)
