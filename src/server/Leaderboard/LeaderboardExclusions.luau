--!strict
-- Contas que não entram no ranking global e, se já estavam, são removidas. A lista fica no server
-- porque um client modificado leria os UserId se ela estivesse em src/shared.

-- UserId das contas do criador e de quem testa no Studio, separados por vírgula
local USER_IDS: { number } = {}

local LeaderboardExclusions = {}

function LeaderboardExclusions.isExcluded(userId: number): boolean
	return table.find(USER_IDS, userId) ~= nil
end

return table.freeze(LeaderboardExclusions)
