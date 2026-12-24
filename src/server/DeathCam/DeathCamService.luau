--!strict
-- Avisa o observador de quem eliminou cada jogador, para a câmera de morte da vítima.

local Players = game:GetService("Players")

export type EliminationObserver = (victim: Player, killer: Player) -> ()

local eliminationObserver: EliminationObserver? = nil

local DeathCamService = {}

function DeathCamService.observeEliminations(observer: EliminationObserver)
	eliminationObserver = observer
end

function DeathCamService.reportElimination(killer: Player, victimCharacter: Model)
	local victim = Players:GetPlayerFromCharacter(victimCharacter)
	if victim and eliminationObserver then
		eliminationObserver(victim, killer)
	end
end

return table.freeze(DeathCamService)
