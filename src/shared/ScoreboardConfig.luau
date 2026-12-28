--!strict
-- Tecla, medidas, textos e cores do Scoreboard. Medidas em pixels. A paleta é a do menu de
-- Settings, para as telas terem o mesmo estilo.

local SettingsConfig = require(script.Parent.SettingsConfig)

local menu = SettingsConfig.Menu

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

	-- Com 15 linhas por coluna, a janela cabe sem rolagem abaixo da barra do topo em 667x375
	Width = 656,
	RowHeight = 17,
	TitleHeight = 22,
	HeadingHeight = 16,
	Padding = 4,
	Margin = 4, -- folga mínima até as bordas da área segura
	MaxScale = 1.5, -- em telas grandes a janela cresce até este fator

	TextSize = 14,
	HeadingTextSize = 12,
	TitleTextSize = 18,
	NameInset = 4,

	RowTransparency = 0.5,
	LocalRowColor = menu.SelectedBorderColor,
	LocalRowTransparency = 0.6,
})
