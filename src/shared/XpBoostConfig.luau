--!strict
-- XP em dobro: multiplicador, os atributos do Player onde o server publica o estado e o visual do
-- ícone. Medidas em pixels e tempos em segundos.

-- De onde veio o boost. Escolhe a explicação mostrada ao lado do ícone
export type Source = "StarterPack"

local EXPLANATIONS: { [Source]: string } = {
	-- As quebras deixam o texto estreito, para caber antes da barra de itens em 667x375
	StarterPack = "Double XP!\nTime only\nruns while\nyou play.",
}

return table.freeze({
	Multiplier = 2,
	SampleInterval = 1, -- entre os descontos do tempo

	-- Só para o client exibir. Ausentes com o relógio parado, menos o StartedAt
	Attributes = table.freeze({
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
		TimeWidth = 63, -- cabe "20:00"
		Gap = 6, -- entre a terra, o selo, o tempo e a explicação
		TextStrokeTransparency = 0.4,

		ExplanationDuration = 5, -- no início do boost
		ExplanationSize = Vector2.new(134, 106),
		ExplanationRaise = 10, -- acima da base do selo, para não encostar na barra de itens
		ExplanationTransparency = 0.2, -- do fundo
	}),
	Explanations = table.freeze(EXPLANATIONS),
})
