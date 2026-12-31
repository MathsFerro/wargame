--!strict
-- Aba da loja na tela de loadout: textos, cores, medidas e animações. Cores e fontes comuns vêm do
-- UiConfig e do SettingsConfig.Menu. Só o Self-revive é vendido: os IDs ficam no ProductConfig, e o
-- preço é o do Roblox.

return table.freeze({
	Texts = table.freeze({
		RationTitle = "RATION",
		RationFrom = "XP x1 →",
		RationTo = "x2",
		RationDescription = "Your whole team gets 2x XP for 15 minutes",
		SelfReviveTitle = "SELF-REVIVE",
		Price = "{price} ROBUX",
		PassesTitle = "PASSES",
		StarterPackName = "STARTER PACK",
		StarterPackDetail = "Vector SMG",
		ComingSoon = "COMING SOON",
	}),

	-- Cards da seção SELF-REVIVE, da esquerda para a direita, pela chave do ProductConfig
	SelfReviveOffers = table.freeze({
		table.freeze({ ProductKey = "SelfReviveSingle", Name = "x1" }),
		table.freeze({ ProductKey = "SelfReviveTriple", Name = "x3" }),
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
	SyringeMetalColor = Color3.fromRGB(214, 220, 230),
	SyringeGlassColor = Color3.fromRGB(240, 246, 255),
	SyringeLiquidColor = Color3.fromRGB(70, 214, 110),

	-- Medidas em pixels. Os blocos, os vãos e a folga somam 299: na menor tela, em que a área das
	-- colunas tem 580x206, a aba rola
	ContentPadding = 2, -- para a rolagem não cortar o contorno dos blocos
	ContentGap = 5,
	ScrollBarThickness = 6,
	ScrollBarGap = 4, -- entre a barra e os blocos
	TextStrokeTransparency = 0.4,
	SideInset = 10, -- das bordas do card ao conteúdo
	CardInset = 6, -- folga menor, em volta da miniatura e do botão do card

	FeaturedHeight = 84,
	FeaturedBaseColor = Color3.new(1, 1, 1), -- o degradê verde multiplica esta cor
	FeaturedTitleTop = 8,
	FeaturedRateGap = 8, -- entre "XP x1 →" e o "x2"
	FeaturedIconSize = 64,
	FeaturedButtonWidth = 116,
	FeaturedTitleTextSize = 26,
	FeaturedRateTextSize = 28,
	FeaturedRateHeight = 38,
	FeaturedHighlightTextSize = 36,
	FeaturedHighlightWidth = 48,

	DescriptionHeight = 18,
	DescriptionTextSize = 15,
	SectionTitleHeight = 20,
	SectionTitleTextSize = 20,

	CardHeight = 64,
	CardPreviewSize = Vector2.new(104, 52),
	CardNameTextSize = 18,
	CardNameHeight = 20,
	CardDetailTextSize = 13,
	CardDetailHeight = 16,
	OfferGap = 8, -- entre os cards do Self-revive
	OfferPreviewSize = Vector2.new(56, 52),
	OfferNameTextSize = 26,
	ButtonHeight = 44,
	ButtonTextSize = 18,

	Animation = table.freeze({
		-- Entrada: os blocos surgem um depois do outro, crescendo a partir da própria base, para
		-- nunca passar da área e acender a rolagem
		EntranceInterval = 0.07,
		EntranceScale = 0.85,
		EntranceSpring = table.freeze({ Frequency = 3.5, DampingRatio = 0.7 }),

		-- Toque em um card: encolhe e volta. O impulso é em escala por segundo
		PressImpulse = 2.5,
		PressSpring = table.freeze({ Frequency = 5, DampingRatio = 0.35 }),

		HighlightPulseScale = 1.18,
		HighlightPulseDuration = 0.5,

		-- Os ícones sobem e descem em volta do lugar deles
		FloatDistance = 2,
		FloatDuration = 1,

		-- Faixa clara que atravessa o destaque
		ShineColor = Color3.new(1, 1, 1),
		ShineDuration = 1.2,
		ShineInterval = 1.8,
		ShineTransparency = 0.45,
		ShineRotation = 20,
		ShineWidth = 0.1, -- metade da faixa, em fração da largura do destaque
	}),
})
