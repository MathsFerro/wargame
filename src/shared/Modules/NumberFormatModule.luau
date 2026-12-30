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

return table.freeze(NumberFormatModule)
