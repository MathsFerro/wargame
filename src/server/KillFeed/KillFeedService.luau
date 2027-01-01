--!strict
-- Regra do killfeed: monta a entrada de uma eliminação e avisa o observador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KillFeedConfig = require(ReplicatedStorage.Shared.KillFeedConfig)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)

type Participant = ParticipantModule.Participant

export type KillObserver = (entry: KillFeedConfig.Entry) -> ()

local killObserver: KillObserver? = nil

local KillFeedService = {}

local function getTeamColor(participant: Participant?): Color3
	local team = if participant then ParticipantModule.getTeam(participant) else nil

	return if team then team.TeamColor.Color else KillFeedConfig.NeutralColor
end

function KillFeedService.observeKills(observer: KillObserver)
	killObserver = observer
end

local function isHidden(killer: Participant, victim: Participant?): boolean
	if not ParticipantModule.isBot(killer) then
		return false
	end

	local isPlayerVictim = victim ~= nil and not ParticipantModule.isBot(victim)

	return not (isPlayerVictim and KillFeedConfig.ShowsPlayersKilledByBots)
end

-- Nomes e cores são copiados agora, para a linha não mudar se alguém sair ou trocar de time
function KillFeedService.reportKill(killer: Participant, victimCharacter: Model, weaponId: string)
	if not killObserver then
		return
	end

	local victim = ParticipantModule.fromCharacter(victimCharacter)
	if isHidden(killer, victim) then
		return
	end

	killObserver({
		killerName = ParticipantModule.getName(killer),
		killerColor = getTeamColor(killer),
		isKillerBot = ParticipantModule.isBot(killer),
		victimName = if victim then ParticipantModule.getName(victim) else victimCharacter.Name,
		victimColor = getTeamColor(victim),
		isVictimBot = victim ~= nil and ParticipantModule.isBot(victim),
		weaponId = weaponId,
	})
end

return table.freeze(KillFeedService)
