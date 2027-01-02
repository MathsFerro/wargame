--!strict
-- Alerta de bandeira roubada, visto e ouvido só pelo time dono: o texto fica enquanto o inimigo
-- carrega a bandeira, e a sirene e a vinheta vermelha duram só o começo.
-- Tempos em segundos e medidas em pixels.

local UiConfig = require(script.Parent.UiConfig)

local FlagAlertConfig = {
	-- Sound montado no Studio, em ReplicatedStorage.Sounds
	SoundName = "AlertSound",
	-- Quanto a sirene e a vinheta duram a cada pegada
	AlarmDuration = 10,
	-- Duração de cada pulso da vinheta sem o som
	SilentPulseDuration = 0.85,
	-- Contorno do portador, opaco: diferente do contorno suave dos aliados
	CarrierOutlineTransparency = 0,

	Text = table.freeze({
		Message = "YOUR FLAG WAS STOLEN!",
		DisplayOrder = 12, -- acima da vinheta (11) e abaixo do Settings (15) e do Scoreboard (25)
		Size = Vector2.new(360, 24),
		Font = UiConfig.TitleFont,
		TextSize = 22,
		TextColor = Color3.fromRGB(255, 80, 70),
		StrokeColor = Color3.fromRGB(20, 0, 0),
		StrokeTransparency = 0.2,

		-- Topo do texto, medido do topo da área segura
		BelowScoreTop = 82, -- abaixo do placar, inclusive com o fator próprio dele
		ScoreSlotTop = 12, -- no lugar do placar, escondido durante o "LEVEL UP!"
		DeadVerticalScale = 0.72, -- centro do texto, em fração da altura: abaixo da mira
		DeathButtonsGap = 4, -- abaixo dos botões da tela de morte, quando iria cobri-los
	}),

	Vignette = table.freeze({
		DisplayOrder = 11, -- acima da tela de loadout (10) e abaixo do "Choose Your Team" (12)
		Color = Color3.fromRGB(220, 30, 30),
		EdgeSize = 0.16, -- fração da tela a partir de cada borda
		EdgeTransparency = 0.65, -- no auge de cada pulso
		Spring = table.freeze({ Frequency = 2.5, DampingRatio = 1 }),
	}),
}

return table.freeze(FlagAlertConfig)
