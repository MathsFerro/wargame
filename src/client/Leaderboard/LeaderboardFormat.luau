--!strict
-- Textos da posição, do valor e dos avisos de cada categoria do ranking.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local NumberFormatModule = require(ReplicatedStorage.Shared.Modules.NumberFormatModule)

local SECONDS_PER_MINUTE = 60

local LeaderboardFormat = {}

function LeaderboardFormat.rank(rank: number?): string
	if not rank then
		return LeaderboardConfig.NoRankText
	end

	return (string.gsub(LeaderboardConfig.RankText, "{rank}", tostring(rank)))
end

function LeaderboardFormat.value(categoryId: LeaderboardConfig.CategoryId, value: number): string
	if categoryId == "Level" then
		local level = LevelModule.fromXp(value).level
		return (string.gsub(LeaderboardConfig.LevelText, "{level}", tostring(level)))
	end
	if categoryId == "PlayTime" then
		return NumberFormatModule.playTime(value)
	end

	return NumberFormatModule.withThousands(value)
end

-- O texto menor ao lado do valor: a XP total, só na categoria de nível
function LeaderboardFormat.detail(categoryId: LeaderboardConfig.CategoryId, value: number): string?
	if categoryId ~= "Level" then
		return nil
	end

	return (string.gsub(LeaderboardConfig.XpText, "{xp}", NumberFormatModule.withThousands(value)))
end

-- De quanto em quanto tempo a lista muda e, nas categorias que só contam contra jogadores, a regra
function LeaderboardFormat.notice(category: LeaderboardConfig.Category): string
	local minutes = LeaderboardConfig.RefreshInterval // SECONDS_PER_MINUTE
	local text = string.gsub(LeaderboardConfig.UpdateNoticeText, "{minutes}", tostring(minutes))
	if not category.IsOnlyVsPlayers then
		return text
	end

	return `{text}\n{LeaderboardConfig.VsPlayersNoticeText}`
end

return table.freeze(LeaderboardFormat)
