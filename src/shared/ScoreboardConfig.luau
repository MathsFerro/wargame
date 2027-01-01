--!strict
-- Tecla, medidas e textos do Scoreboard. Medidas em pixels. As cores vêm do UiConfig.

export type StatKey = "level" | "score" | "kills" | "assists" | "deaths"

export type StatColumn = { Key: StatKey, Title: string, Width: number }

-- Da esquerda para a direita, depois do nome, que fica com a largura que sobrar
local STAT_COLUMNS: { StatColumn } = {
	table.freeze({ Key = "level" :: StatKey, Title = "LVL", Width = 28 }),
	table.freeze({ Key = "score" :: StatKey, Title = "SCORE", Width = 48 }),
	table.freeze({ Key = "kills" :: StatKey, Title = "KILLS", Width = 38 }),
	table.freeze({ Key = "assists" :: StatKey, Title = "ASSISTS", Width = 50 }),
	table.freeze({ Key = "deaths" :: StatKey, Title = "DEATHS", Width = 48 }),
}

return table.freeze({
	ToggleKey = Enum.KeyCode.Tab,
	DisplayOrder = 25, -- acima do killfeed (20)

	StatColumns = table.freeze(STAT_COLUMNS),
	NameTitle = "PLAYER",
	MissingValueText = "-", -- número que o server não publicou, como o nível sem dados

	-- Com 15 linhas por coluna, a janela cabe sem rolagem em 667x375
	Width = 656,
	RowHeight = 17,
	TitleHeight = 24,
	HeadingHeight = 17,
	Padding = 5,
	Margin = 4, -- folga mínima até as bordas da área segura
	MaxScale = 1.5, -- em telas grandes a janela cresce até este fator

	TextSize = 12,
	HeadingTextSize = 11,
	TitleTextSize = 18,
	NameInset = 4,

	LocalBarWidth = 3, -- marca da linha do próprio jogador

	-- Coroa antes do nome de quem é VIP
	CrownSize = Vector2.new(14, 10),
	CrownGap = 3,
})
