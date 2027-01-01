--!strict
-- Ranking global (aba "Top 100"): categorias, intervalos, textos, medidas e o formato do que o server
-- envia. Medidas em pixels. As cores são as do UiConfig e do SettingsConfig.Menu.

-- É também o fim do nome do data store: mudar um Id publicado esvazia o ranking dele
export type CategoryId = "Level" | "Kills" | "Headshots" | "Flags" | "Wins" | "PlayTime"

export type Category = {
	Id: CategoryId,
	Label: string, -- no botão
	ValueTitle: string, -- na coluna de valor
	IsOnlyVsPlayers: boolean, -- só conta com jogador real no time inimigo
}

export type Row = {
	Rank: number, -- valores iguais dividem a mesma posição
	UserId: number,
	Name: string,
	Value: number, -- em "Level", a XP total
}

-- Ranked: está na lista. Unranked: fora dela. Excluded: conta que não entra no ranking. NoData: os
-- dados do jogador não estão carregados
export type OwnStatus = "Ranked" | "Unranked" | "Excluded" | "NoData"

-- Situação de quem pediu. O valor é o do momento do pedido
export type Own = { Status: OwnStatus, Rank: number?, Value: number? }

export type Response = { Success: boolean, Message: string, Rows: { Row }?, Own: Own? }

-- Na ordem dos botões, da esquerda para a direita e de cima para baixo
local CATEGORIES: { Category } = {
	{ Id = "Level", Label = "LEVEL", ValueTitle = "LEVEL", IsOnlyVsPlayers = false },
	{ Id = "Kills", Label = "KILLS", ValueTitle = "KILLS", IsOnlyVsPlayers = false },
	{ Id = "Headshots", Label = "HEADSHOTS", ValueTitle = "HEADSHOTS", IsOnlyVsPlayers = false },
	{ Id = "Flags", Label = "FLAGS", ValueTitle = "FLAGS CAPTURED", IsOnlyVsPlayers = true },
	{ Id = "Wins", Label = "WINS", ValueTitle = "WINS", IsOnlyVsPlayers = true },
	{ Id = "PlayTime", Label = "PLAY TIME", ValueTitle = "PLAY TIME", IsOnlyVsPlayers = false },
}

for _, category in CATEGORIES do
	table.freeze(category)
end

return table.freeze({
	Categories = table.freeze(CATEGORIES),
	DefaultCategory = "Level" :: CategoryId,

	-- Os nomes não podem mudar depois de publicados
	StorePrefix = "Leaderboard_",
	StudioStorePrefix = "LeaderboardStudio_",
	ListSize = 100, -- o máximo que o Roblox devolve em uma leitura

	-- Em segundos
	RefreshInterval = 300, -- entre as leituras de uma categoria
	RetryInterval = 60, -- até a leitura seguinte, depois de uma falha
	CategorySpacing = 2, -- entre as primeiras leituras das categorias
	PublishInterval = 300, -- entre as gravações periódicas
	PlayerSpacing = 1, -- entre um jogador e outro na gravação periódica
	WriteSpacing = 1, -- entre as gravações de um jogador

	-- Espera antes de pedir outra categoria: tocando depressa em várias, só a última é pedida
	CategoryRequestDelay = 0.15,

	RateLimit = table.freeze({ Burst = 10, RefillPerSecond = 2 }),

	LoadingText = "Loading...",
	EmptyText = "No players here yet. Be the first!",
	UnavailableText = "Top 100 is not available right now",
	RankTitle = "RANK",
	NameTitle = "PLAYER",
	RankText = "#{rank}",
	NoRankText = "-",
	LevelText = "LVL {level}",
	XpText = "{xp} XP",
	UnknownNameText = "Player", -- nome que não pôde ser lido
	-- No lugar do nome, na linha do próprio jogador
	OwnStatusTexts = table.freeze({
		Unranked = "NOT IN TOP 100",
		Excluded = "NOT RANKED",
		NoData = "STATS NOT AVAILABLE",
	}),
	UpdateNoticeText = "UPDATES EVERY {minutes} MIN",
	VsPlayersNoticeText = "ONLY VS REAL PLAYERS",

	AvatarImage = "rbxthumb://type=AvatarHeadShot&id={userId}&w=60&h=60",

	-- Cabe em 580x206, a área das colunas na menor tela; em telas altas, a lista cresce
	Panel = table.freeze({
		CategoryColumns = 2,
		CategorySize = Vector2.new(86, 54),
		CategoryGap = 6,
		CategoryTextSize = 13,
		NoticeHeight = 26,
		NoticeTextSize = 11,
		ColumnGap = 10, -- entre as categorias e a lista

		HeadingHeight = 18,
		HeadingTextSize = 11,
		StatusTextSize = 16,
		TopRows = 3, -- as primeiras linhas, maiores e com foto
		TopRowHeight = 32,
		RowHeight = 22,
		RowGap = 1,
		RowBatchSize = 25, -- linhas criadas por frame, na primeira vez que aparecem
		OwnRowHeight = 28,
		OwnRowGap = 4, -- entre a lista e a linha do próprio jogador

		RankWidth = 44,
		RankInset = 7, -- depois da barra do próprio jogador
		AvatarSize = 28,
		AvatarGap = 6, -- entre a foto e o nome
		ValueWidth = 150,
		ValueInset = 6, -- até a borda direita
		LevelWidth = 58, -- o resto da coluna de valor é da XP total
		RowTextSize = 13,
		XpTextSize = 11,
		LocalBarWidth = 3, -- marca da linha do próprio jogador
	}),
})
