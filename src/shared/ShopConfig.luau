--!strict
-- Loja: tecla, textos, cores e medidas da janela. Cores e fontes comuns vêm do UiConfig e do
-- SettingsConfig.Menu. Nada é vendido ainda, por isso não há preços nem IDs.

return table.freeze({
	ToggleKey = Enum.KeyCode.P,
	DisplayOrder = 16, -- acima do Settings (15); abaixo do resultado (18) e do killfeed (20)

	Texts = table.freeze({
		Title = "SHOP",
		RationTitle = "RATION",
		RationFrom = "XP x1 →",
		RationTo = "x2",
		RationDescription = "Your whole team gets 2x XP for 15 minutes",
		PassesTitle = "PASSES",
		StarterPackName = "STARTER PACK",
		StarterPackDetail = "Vector SMG",
		ComingSoon = "COMING SOON",
	}),

	-- Verde do destaque da Ração, das bordas para o meio
	FeaturedEdgeColor = Color3.fromRGB(46, 184, 76),
	FeaturedCenterColor = Color3.fromRGB(128, 214, 96),
	FeaturedHighlightColor = Color3.fromRGB(255, 240, 150), -- o "x2"

	-- Ícones desenhados por código
	RationCanColor = Color3.fromRGB(104, 122, 58),
	RationRimColor = Color3.fromRGB(188, 194, 204),
	RationLabelColor = Color3.fromRGB(232, 206, 146),
	GunColor = Color3.fromRGB(34, 37, 46),
	GunAccentColor = Color3.fromRGB(255, 198, 36),

	-- Medidas em pixels. No toque, a área da janela é a do menu de Settings
	MaxSize = Vector2.new(480, 376),
	-- Com mouse e teclado, metade acima e metade abaixo: a janela não fica sob os botões do topo
	DesktopReservedHeight = 116,
	ContentPadding = 8,
	ContentGap = 6,
	ScrollBarThickness = 6,
	TextStrokeTransparency = 0.4,

	FeaturedHeight = 88,
	FeaturedIconSize = 64,
	FeaturedButtonWidth = 116,
	FeaturedTitleTextSize = 26,
	FeaturedRateTextSize = 28,
	FeaturedHighlightTextSize = 36,

	DescriptionHeight = 20,
	DescriptionTextSize = 15,
	SectionTitleHeight = 22,
	SectionTitleTextSize = 22,

	CardSize = Vector2.new(160, 150),
	CardPreviewHeight = 52,
	CardNameTextSize = 18,
	CardDetailTextSize = 13,
	ButtonHeight = 44,
	ButtonTextSize = 18,
})
