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

local function formatPlayTime(seconds: number): string
	local minutes = seconds // 60
	if minutes < 60 then
		return `{minutes}m`
	end

	return string.format("%dh %02dm", minutes // 60, minutes % 60)
end

function ProfileFormat.stat(id: ProfileConfig.StatId, profile: ProfileConfig.Profile): string
	if id == "KillDeathRatio" then
		return formatRatio(profile.Kills, profile.Deaths)
	end
	if id == "BestWeapon" then
		return profile.BestWeapon or ProfileConfig.NoWeaponText
	end
	if id == "PlayTime" then
		return formatPlayTime(profile.PlayTimeSeconds)
	end

	-- Nos demais, o Id é o nome do campo
	return NumberFormatModule.withThousands((profile :: any)[id])
end

return table.freeze(ProfileFormat)
