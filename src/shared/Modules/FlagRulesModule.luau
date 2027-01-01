--!strict
-- O que um participante pode fazer com uma bandeira. O server decide com isto, e o client o usa para
-- mostrar o prompt só quando o pedido seria aceito.

local Teams = game:GetService("Teams")

local FlagConfig = require(script.Parent.Parent.FlagConfig)
local ParticipantModule = require(script.Parent.ParticipantModule)
local TeamConfig = require(script.Parent.Parent.TeamConfig)

export type Action = "Take" | "Return"

local FlagRulesModule = {}

-- Os jogadores antes: o client pergunta isto a cada frame
local function hasParticipant(teamName: string): boolean
	local team = Teams:FindFirstChild(teamName)
	if not team or not team:IsA("Team") then
		return false
	end

	return #team:GetPlayers() > 0
		or (FlagConfig.CountsBots and ParticipantModule.hasBotOnTeam(teamName))
end

local function areBothTeamsPlaying(): boolean
	for _, settings in TeamConfig.Teams do
		if not hasParticipant(settings.Name) then
			return false
		end
	end

	return true
end

-- nil se não há o que fazer: carregada, a própria na base ou um time vazio
function FlagRulesModule.findAction(flagTeam: string, state: string, ownTeam: string): Action?
	if state == FlagConfig.States.Carried then
		return nil
	end

	if flagTeam == ownTeam then
		return if state == FlagConfig.States.Dropped then "Return" else nil
	end

	return if areBothTeamsPlaying() then "Take" else nil
end

return table.freeze(FlagRulesModule)
