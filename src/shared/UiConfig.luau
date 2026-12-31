--!strict
-- Cores das janelas do padrão de UI (docs/refs/ui-guide.md). Texto branco, amarelo de destaque e
-- fontes ficam no SettingsConfig.Menu, que o HUD também usa.

return table.freeze({
	BackdropColor = Color3.fromRGB(38, 44, 60), -- fundo de tela cheia
	BackdropTransparency = 0.35,
	HeaderColor = Color3.fromRGB(72, 80, 102),
	BodyColor = Color3.fromRGB(46, 52, 68),
	BodyTransparency = 0,
	CardColor = Color3.fromRGB(84, 93, 118),
	SelectedCardColor = Color3.fromRGB(112, 123, 153),
	BorderColor = Color3.fromRGB(24, 28, 40),
	MutedTextColor = Color3.fromRGB(218, 223, 236),
	TrackColor = Color3.fromRGB(28, 32, 44),
	PreviewColor = Color3.fromRGB(128, 139, 168), -- atrás de miniaturas e fotos
	DarkTextColor = Color3.fromRGB(20, 14, 8), -- sobre o amarelo de destaque
	DeployColor = Color3.fromRGB(46, 184, 76), -- confirmar e comprar
	DisabledButtonColor = Color3.fromRGB(98, 103, 116),

	-- Blocos do HUD no topo da tela: placar e widget de XP
	HudBox = table.freeze({
		Top = 6, -- folga até o topo
		Height = 30,
		Width = 44, -- do bloco de um número
		Gap = 3, -- entre os blocos
		CaptionHeight = 16,
		CaptionTextSize = 13,
		NumberTextSize = 22,
		Color = Color3.fromRGB(24, 28, 40),
		Transparency = 0.2,
		Shade = 0.3, -- quanto o fundo de um número escurece a cor dele
		TextStrokeTransparency = 0.4,
	}),

	-- Botões do topo que descem quando a fila encosta no placar (celular estreito)
	TopbarSecondRow = table.freeze({
		Left = 8, -- da borda da área segura
		Gap = 4, -- entre os botões e até a linha de cima
		ScoreMargin = 4, -- folga mínima entre o último botão do topo e o placar
	}),
})
