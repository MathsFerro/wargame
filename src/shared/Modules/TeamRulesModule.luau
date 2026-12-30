--!strict
-- Regras de entrada e de troca de time, usadas pelo server para decidir e pelo client para exibir.

local TeamConfig = require(script.Parent.Parent.TeamConfig)

local TeamRulesModule = {}

-- As contagens não incluem quem está escolhendo
function TeamRulesModule.canJoin(teamCount: number, otherCount: number): boolean
	return teamCount < TeamConfig.MaxPlayersPerTeam
		and teamCount + 1 - otherCount <= TeamConfig.MaxTeamAdvantage
end

function TeamRulesModule.canSwitch(currentCount: number, otherCount: number): boolean
	return otherCount < TeamConfig.MaxPlayersPerTeam
		and currentCount - otherCount >= TeamConfig.MinSwitchDifference
end

return table.freeze(TeamRulesModule)
