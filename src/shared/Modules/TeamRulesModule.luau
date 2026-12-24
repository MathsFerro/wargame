--!strict
-- Regra de troca de time, usada pelo server para decidir e pelo client para exibir o botão.

local TeamConfig = require(script.Parent.Parent.TeamConfig)

local TeamRulesModule = {}

function TeamRulesModule.canSwitch(currentCount: number, otherCount: number): boolean
	return otherCount < TeamConfig.MaxPlayersPerTeam
		and currentCount - otherCount >= TeamConfig.MinSwitchDifference
end

return table.freeze(TeamRulesModule)
