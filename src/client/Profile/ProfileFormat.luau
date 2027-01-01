--!strict
-- Texto de cada estatística do Profile.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NumberFormatModule = require(ReplicatedStorage.Shared.Modules.NumberFormatModule)
local ProfileConfig = require(ReplicatedStorage.Shared.ProfileConfig)

local ProfileFormat = {}

-- Sem mortes, a razão é o próprio número de kills
local function formatRatio(kills: number, deaths: number): string
	return string.format("%.2f", kills / math.max(deaths, 1))
end

function ProfileFormat.stat(id: ProfileConfig.StatId, profile: ProfileConfig.Profile): string
	if id == "KillDeathRatio" then
		return formatRatio(profile.Kills, profile.Deaths)
	end
	if id == "BestWeapon" then
		return profile.BestWeapon or ProfileConfig.NoWeaponText
	end
	if id == "PlayTime" then
		return NumberFormatModule.playTime(profile.PlayTimeSeconds)
	end

	-- Nos demais, o Id é o nome do campo
	return NumberFormatModule.withThousands((profile :: any)[id])
end

return table.freeze(ProfileFormat)
