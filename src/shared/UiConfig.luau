--!strict
-- Fonte do jogo e cores das janelas do padrão de UI (docs/refs/ui-guide.md). Texto branco e amarelo
-- de destaque ficam no SettingsConfig.Menu, que o HUD também usa.

return table.freeze({
	-- De todos os textos. É larga e só tem um peso
	Font = Font.new("rbxasset://fonts/families/PressStart2P.json"),
	FontCharacterWidth = 0.6, -- maior largura de uma letra, em fração do TextSize

	-- Sound montado no Studio, em ReplicatedStorage.Sounds, ouvido só por quem clica em um botão dos
	-- menus
	ClickSoundName = "UIShowSound",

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
	HighlightButtonColor = Color3.fromRGB(255, 204, 0), -- ação em destaque
	DeployColor = Color3.fromRGB(46, 184, 76), -- confirmar e comprar
	DisabledButtonColor = Color3.fromRGB(98, 103, 116),
	BadgeColor = Color3.fromRGB(224, 48, 56), -- selo que chama atenção

	-- Rolagem das abas da tela de loadout (LoadoutScrollArea)
	ScrollBar = table.freeze({
		Thickness = 6,
		Gap = 4, -- entre a barra e os blocos
	}),

	-- Entrada dos blocos da loja e do loadout: surgem um depois do outro, crescendo
	Entrance = table.freeze({
		Interval = 0.07,
		Scale = 0.85, -- de onde o bloco começa a crescer
		Spring = table.freeze({ Frequency = 3.5, DampingRatio = 0.7 }),
	}),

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

	-- Settings, loadout e Scoreboard. No toque, coluna no meio da borda esquerda. Os slots são de 0
	-- a Count - 1
	MenuButtons = table.freeze({
		Count = 3,
		SettingsSlot = 0,
		Left = 4, -- da borda da área segura
		Gap = 6,
		VisualSize = 36, -- do desenho, no fator 1; a área de toque não passa de 44 para baixo
		BackgroundColor = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.65,
	}),
})
