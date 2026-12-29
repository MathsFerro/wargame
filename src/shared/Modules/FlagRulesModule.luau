--!strict
-- O que um jogador pode fazer com uma bandeira. O server decide com isto, e o client o usa para
-- mostrar o prompt só quando o pedido seria aceito.

local Teams = game:GetService("Teams")

local FlagConfig = require(script.Parent.Parent.FlagConfig)
local TeamConfig = require(script.Parent.Parent.TeamConfig)

export type Action = "Take" | "Return"

local FlagRulesModule = {}

local function hasPlayersOnBothTeams(): boolean
	for _, settings in TeamConfig.Teams do
		local team = Teams:FindFirstChild(settings.Name)
		if not team or not team:IsA("Team") or #team:GetPlayers() == 0 then
			return false
		end
	end

	return true
end

-- nil se não há o que fazer: carregada, a própria na base ou um time vazio
function FlagRulesModule.findAction(flagTeam: string, state: string, playerTeam: string): Action?
	if state == FlagConfig.States.Carried then
		return nil
	end

	if flagTeam == playerTeam then
		return if state == FlagConfig.States.Dropped then "Return" else nil
	end

	return if hasPlayersOnBothTeams() then "Take" else nil
end

return table.freeze(FlagRulesModule)
