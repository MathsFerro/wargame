--!strict
-- Em que ponto está a partida, pelo que o server publica.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MatchConfig = require(ReplicatedStorage.Shared.MatchConfig)

local MatchState = {}

-- Entre uma partida e outra, com o resultado na tela
function MatchState.isIntermission(): boolean
	return workspace:GetAttribute(MatchConfig.StateAttribute) == MatchConfig.States.Result
end

function MatchState.onChanged(callback: () -> ()): RBXScriptConnection
	return workspace:GetAttributeChangedSignal(MatchConfig.StateAttribute):Connect(callback)
end

return table.freeze(MatchState)
