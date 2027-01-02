--!strict
-- Tecla, medidas e textos do Scoreboard. Medidas em pixels de desenho. As cores vêm do UiConfig e
-- do TeamConfig.

export type StatKey = "level" | "score" | "kills" | "assists" | "deaths"

export type StatColumn = { Key: StatKey, Title: string, Width: number }

-- Da esquerda para a direita, depois do nome, que fica com a largura que sobrar. O título e o valor
-- encostam na direita da coluna
local STAT_COLUMNS: { StatColumn } = {
	table.freeze({ Key = "level" :: StatKey, Title = "LV", Width = 26 }),
	table.freeze({ Key = "score" :: StatKey, Title = "SCORE", Width = 42 }),
	table.freeze({ Key = "kills" :: StatKey, Title = "KILLS", Width = 36 }),
	table.freeze({ Key = "assists" :: StatKey, Title = "ASSISTS", Width = 49 }),
	table.freeze({ Key = "deaths" :: StatKey, Title = "DEATHS", Width = 49 }),
}

return table.freeze({
	ToggleKey = Enum.KeyCode.Tab,
	DisplayOrder = 25, -- acima do killfeed (20)

	StatColumns = table.freeze(STAT_COLUMNS),
	MissingValueText = "-", -- número que o server não publicou, como o nível sem dados

	-- O quadro fica abaixo da faixa do topo, livre para o botão do Roblox, os botões de menu e o "X"
	-- que o fecha no toque. Com 10 linhas por coluna, cabe sem rolagem em 667x375
	TopBand = 52, -- em pixels de tela
	Width = 655,
	Margin = 4, -- folga mínima até a faixa do topo e as bordas da área segura
	MaxScale = 1.5, -- em telas grandes o quadro cresce até este fator
	BorderThickness = 3, -- da moldura amarela
	Padding = 6, -- da moldura até as colunas e entre elas

	-- Faixa de cima: título e mapa à esquerda, legenda à direita
	Title = "SCOREBOARD",
	HeaderHeight = 32, -- até as colunas
	TitleInset = 10,
	TitleTextSize = 20,
	MapGap = 8, -- do título até o nome do mapa
	MapTextSize = 12,
	CaptionTextSize = 12,

	-- Coluna de um time: a faixa na cor dele, com os títulos, e uma linha por vaga
	BandHeight = 20,
	RowsTop = 24, -- da primeira linha
	RowHeight = 22, -- de uma linha à seguinte
	RowGap = 2, -- entre as linhas e delas até as bordas da coluna
	TextSize = 13,
	HeadingTextSize = 11, -- com espaço entre um título e o seguinte
	OwnBorderColor = Color3.new(1, 1, 1), -- da coluna do próprio time
	NameInset = 10,
	StatsInset = 8, -- da última coluna até a borda direita

	LocalBarWidth = 4, -- marca da linha do próprio jogador

	-- Coroa antes do nome de quem é VIP
	CrownSize = Vector2.new(14, 10),
	CrownGap = 3,
})
