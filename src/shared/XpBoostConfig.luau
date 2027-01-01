--!strict
-- XP em dobro: multiplicador, os atributos do Player onde o server publica o estado e o visual do
-- ícone. Medidas em pixels e tempos em segundos.

-- De onde veio o boost. Escolhe a explicação mostrada ao lado do ícone
-- "Personal" é o boost só do jogador: o comprado ou o do Starter Pack
export type Source = "Personal" | "Ration"

local EXPLANATIONS: { [Source]: string } = {
	-- As quebras deixam o texto estreito, para caber antes da barra de itens em 667x375
	Personal = "Double XP!\nTime only\nruns while\nyou play.",
	-- Só ao passar o cursor: na Ração, o que aparece sozinho é o anúncio
	Ration = "Team\ndouble XP\nfrom\n{name}!",
}

return table.freeze({
	Multiplier = 2,
	SampleInterval = 1, -- entre os descontos do tempo
	EndsAtTolerance = 1.5, -- a hora do fim só é republicada se mudar mais que isto
	HoursFormatFrom = 100 * 60, -- daqui para cima o ícone mostra horas e minutos ("1h40")

	-- Anúncio da compra de uma Ração, no lugar da explicação. {name} é o DisplayName do comprador
	Announcement = "{name}\ngave your\nteam\n2x XP!",
	ExtraAnnouncement = "\n+15 min", -- somado quando a compra entra na fila ou soma tempo
	NameMaxLength = 9, -- em letras; nomes maiores são cortados, para caber no painel

	-- Só para o client exibir. BuyerName, EndsAt e Source ficam ausentes com o relógio parado
	Attributes = table.freeze({
		AnnouncementId = "XpBoostAnnouncementId", -- muda a cada anúncio entregue
		AnnouncementName = "XpBoostAnnouncementName",
		AnnouncementIsExtra = "XpBoostAnnouncementIsExtra",
		BuyerName = "XpBoostBuyerName", -- só na Ração
		EndsAt = "XpBoostEndsAt", -- em GetServerTimeNow
		Source = "XpBoostSource",
		StartedAt = "XpBoostStartedAt", -- quando o boost começou, e não a cada retomada
	}),

	-- Selo e tempo, logo acima da terra e no mesmo fator dela
	Hud = table.freeze({
		Text = "2x XP",
		TextSize = 21, -- com o fator de 667x375, o menor que ainda dá 11 px
		Height = 28,
		BadgeWidth = 71,
		TimeWidth = 63, -- cinco letras: "99:59" ou "99h59"
		Gap = 6, -- entre a terra, o selo, o tempo e a explicação
		TextStrokeTransparency = 0.4,

		ExplanationDuration = 5, -- no início do boost, e cada anúncio
		ExplanationSize = Vector2.new(134, 106),
		AnnouncementHeight = 132, -- cinco linhas, na largura da explicação
		ExplanationRaise = 10, -- acima da base do selo, para não encostar na barra de itens
		ExplanationTransparency = 0.2, -- do fundo
	}),
	Explanations = table.freeze(EXPLANATIONS),
})
