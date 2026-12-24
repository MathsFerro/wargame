--!strict
-- Regra do killfeed: monta a entrada de uma eliminação e avisa o observador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KillFeedConfig = require(ReplicatedStorage.Shared.KillFeedConfig)

export type KillObserver = (entry: KillFeedConfig.Entry) -> ()

local killObserver: KillObserver? = nil

local KillFeedService = {}

local function getTeamColor(player: Player?): Color3
	local team = if player then player.Team else nil

	return if team then team.TeamColor.Color else KillFeedConfig.NeutralColor
end

function KillFeedService.observeKills(observer: KillObserver)
	killObserver = observer
end

-- Nomes e cores são copiados agora, para a linha não mudar se alguém sair ou trocar de time
function KillFeedService.reportKill(killer: Player, victimCharacter: Model, weaponId: string)
	if not killObserver then
		return
	end

	local victim = Players:GetPlayerFromCharacter(victimCharacter)

	killObserver({
		killerName = killer.DisplayName,
		killerColor = getTeamColor(killer),
		victimName = if victim then victim.DisplayName else victimCharacter.Name,
		victimColor = getTeamColor(victim),
		weaponId = weaponId,
	})
end

return table.freeze(KillFeedService)
