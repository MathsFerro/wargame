--!strict
-- Ranking global (aba "Top 100"): categorias, intervalos, textos, medidas e o formato do que o server
-- envia. Medidas em pixels. As cores são as do UiConfig e do SettingsConfig.Menu.

-- É também o fim do nome do data store: mudar um Id publicado esvazia o ranking dele
export type CategoryId = "Level" | "Kills" | "Headshots" | "Flags" | "Wins" | "PlayTime"

export type Category = {
	Id: CategoryId,
	Label: string, -- no botão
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

-- Na ordem dos botões, de cima para baixo
local CATEGORIES: { Category } = {
	{ Id = "Level", Label = "LEVEL", IsOnlyVsPlayers = false },
	{ Id = "Kills", Label = "KILLS", IsOnlyVsPlayers = false },
	{ Id = "Headshots", Label = "HEADSHOTS", IsOnlyVsPlayers = false },
	{ Id = "Flags", Label = "FLAGS", IsOnlyVsPlayers = true },
	{ Id = "Wins", Label = "WINS", IsOnlyVsPlayers = true },
	{ Id = "PlayTime", Label = "PLAY TIME", IsOnlyVsPlayers = false },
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
	-- Ao lado do "Deploy", com a aba aberta
	UpdateNoticeText = "UPDATES EVERY {minutes} MIN",
	VsPlayersNoticeText = "ONLY VS REAL PLAYERS",

	AvatarImage = "rbxthumb://type=AvatarHeadShot&id={userId}&w=60&h=60",

	-- Cores dos blocos do pódio, do primeiro ao terceiro
	PodiumColors = table.freeze({
		Color3.fromRGB(138, 109, 20),
		Color3.fromRGB(107, 114, 128),
		Color3.fromRGB(122, 78, 44),
	}),

	-- Medidas de desenho da área da aba na tela de loadout: as categorias em uma coluna, à esquerda,
	-- que desce até ao lado do "Deploy" e, à direita, a lista, com o pódio no topo dela, e a linha
	-- do próprio jogador, fixa embaixo
	Panel = table.freeze({
		CategorySize = Vector2.new(100, 44),
		CategoryGap = 2,
		CategoryTextSize = 14,
		ColumnGap = 6, -- entre as categorias e a lista

		StatusTextSize = 16,
		ListInset = 2, -- para a rolagem não cortar o contorno do pódio
		RowHeight = 28,
		RowGap = 3,
		RowBatchSize = 25, -- linhas criadas por frame, na primeira vez que aparecem
		OwnRowHeight = 36,
		OwnRowGap = 4, -- entre a lista e a linha do próprio jogador
		OwnRowBorderThickness = 3,

		-- Pódio: os três primeiros, lado a lado, com o primeiro no meio e mais alto. Rola com a lista
		PodiumHeight = 104,
		PodiumStep = 10, -- quanto o segundo e o terceiro ficam abaixo do primeiro
		PodiumGap = 6,
		PodiumInset = 6,
		PodiumRankSize = Vector2.new(40, 16),
		PodiumRankTextSize = 14,
		AvatarSize = 36,
		PodiumNameHeight = 16,
		PodiumNameTextSize = 12,
		PodiumValueHeight = 18,
		PodiumValueTextSize = 15,
		PodiumDetailHeight = 13,
		PodiumDetailTextSize = 11,

		RankWidth = 44,
		RankInset = 7, -- depois da barra do próprio jogador
		ValueWidth = 150,
		ValueInset = 6, -- até a borda direita
		LevelWidth = 58, -- o resto da coluna de valor é da XP total
		RowTextSize = 15,
		XpTextSize = 13,
		LocalBarWidth = 3, -- marca da linha do próprio jogador
	}),
})
