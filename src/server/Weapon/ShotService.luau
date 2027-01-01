--!strict
-- O que todo tiro já aceito faz, seja de um jogador ou de um bot: acaba com a proteção de quem atirou,
-- causa o dano e relata as eliminações. Quem chama valida o tiro e envia os efeitos.

local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local DeathCamService = require(script.Parent.Parent.DeathCam.DeathCamService)
local KillFeedService = require(script.Parent.Parent.KillFeed.KillFeedService)
local ShotResolver = require(script.Parent.ShotResolver)
local StatsService = require(script.Parent.Parent.Stats.StatsService)

local ShotService = {}

function ShotService.shoot(shot: ShotResolver.Shot): ShotResolver.Result
	CharacterDamageModule.endSpawnProtection(shot.shooterCharacter)

	local result = ShotResolver.resolve(shot)
	for _, hit in result.Hits do
		if hit.IsElimination then
			KillFeedService.reportKill(shot.shooter, hit.Target, shot.weapon.Id)
			StatsService.reportKill(shot.shooter, hit.Target, shot.weapon.Id, hit.IsHeadshot)
			DeathCamService.reportElimination(shot.shooter, hit.Target)
		end
	end

	return result
end

return table.freeze(ShotService)
