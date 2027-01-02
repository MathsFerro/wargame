--!strict
-- A partida: duração, fim, intervalo e os atributos do Workspace onde o server a publica.
-- Tempos em segundos.

local MatchConfig = {
	Duration = 45 * 60,
	CaptureLimit = 5, -- capturas que encerram a partida
	IntermissionDuration = 15, -- resultado e votação; depois vem o loading (MapConfig)

	StateAttribute = "MatchState",
	EndsAtAttribute = "MatchEndsAt", -- no relógio do server (GetServerTimeNow)
	WinnerAttribute = "MatchWinner", -- nome do time; ausente no empate
	NextStartsAtAttribute = "MatchNextStartsAt", -- fim do intervalo, no mesmo relógio

	-- Atributo do Player com a XP ganha no fim da partida; ausente para quem não a recebeu
	XpRewardAttribute = "MatchXpReward",

	-- Som do resultado por desfecho, em ReplicatedStorage.Sounds (montado no Studio); o empate não tem
	ResultSoundNames = table.freeze({ Victory = "WinSound", Defeat = "DefeatedSound" }),

	States = table.freeze({ Playing = "Playing", Result = "Result" }),

	-- Tela de resultado. Medidas em pixels
	Screen = table.freeze({
		DisplayOrder = 18, -- acima do loadout (10) e do Settings (15), abaixo do killfeed (20)
		WindowSize = Vector2.new(460, 150), -- cabe os três cartões da votação
		TitleHeight = 80,
		TitleTextSize = 56,
		BoxSize = Vector2.new(72, 48),
		BoxOffset = 80, -- do centro da janela ao centro de cada número
		BoxShade = 0.5, -- quanto o fundo do número escurece a cor do time
		ScoreTextSize = 28,
		LabelTextSize = 18,
		ScoreLabel = "FLAGS",
		XpText = "+{xp} XP",
		XpHeight = 22, -- cabe entre o placar e a votação
		XpColor = Color3.fromRGB(255, 200, 40),
		-- A janela cresce a partir desta altura de tela, até o fator máximo
		ReferenceHeight = 375,
		MaxScale = 1.5,
		Outcomes = table.freeze({
			Victory = table.freeze({ Text = "VICTORY", Color = Color3.fromRGB(255, 198, 36) }),
			Defeat = table.freeze({ Text = "DEFEAT", Color = Color3.fromRGB(216, 58, 48) }),
			Draw = table.freeze({ Text = "DRAW", Color = Color3.fromRGB(240, 240, 240) }),
		}),
	}),
}

return table.freeze(MatchConfig)
