--!strict
-- Formatação de números exibidos ao jogador.

local NumberFormatModule = {}

-- 13037 vira "13,037"
function NumberFormatModule.withThousands(value: number): string
	local text = tostring(value)
	local replaced: number
	repeat
		text, replaced = string.gsub(text, "^(%d+)(%d%d%d)", "%1,%2")
	until replaced == 0

	return text
end

-- "2h 05m" ou, abaixo de 1 hora, "12m"
function NumberFormatModule.playTime(seconds: number): string
	local minutes = seconds // 60
	if minutes < 60 then
		return `{minutes}m`
	end

	return string.format("%dh %02dm", minutes // 60, minutes % 60)
end

return table.freeze(NumberFormatModule)
