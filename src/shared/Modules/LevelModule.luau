--!strict
-- Nível a partir da XP total, pela curva do ProgressionConfig, e o texto da XP dentro dele.

local NumberFormatModule = require(script.Parent.NumberFormatModule)
local ProgressionConfig = require(script.Parent.Parent.ProgressionConfig)

local curve = ProgressionConfig.Curve

export type Progress = {
	level: number,
	xpInLevel: number, -- XP já juntada dentro do nível atual
	xpToNext: number, -- XP que o nível atual pede até o próximo
}

local LevelModule = {}

local function totalXpToReach(level: number): number
	local completed = level - 1
	return completed * curve.FirstLevel + curve.IncreasePerLevel * completed * (completed - 1) / 2
end

-- Inverte totalXpToReach sem percorrer os níveis, para qualquer XP salva custar o mesmo
local function countCompletedLevels(totalXp: number): number
	if curve.IncreasePerLevel == 0 then
		return math.floor(totalXp / curve.FirstLevel)
	end

	local a = curve.IncreasePerLevel / 2
	local b = curve.FirstLevel - a

	return math.floor((math.sqrt(b * b + 4 * a * totalXp) - b) / (2 * a))
end

-- totalXp finito e não negativo
function LevelModule.fromXp(totalXp: number): Progress
	local level = countCompletedLevels(totalXp) + 1

	return {
		level = level,
		xpInLevel = totalXp - totalXpToReach(level),
		xpToNext = curve.FirstLevel + curve.IncreasePerLevel * (level - 1),
	}
end

-- Ex.: "1,234 / 2,000 XP"
function LevelModule.formatXp(xpInLevel: number, xpToNext: number): string
	local text = ProgressionConfig.Widget.XpText
	text = string.gsub(text, "{current}", NumberFormatModule.withThousands(xpInLevel))

	return (string.gsub(text, "{needed}", NumberFormatModule.withThousands(xpToNext)))
end

return table.freeze(LevelModule)
