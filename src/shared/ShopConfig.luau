--!strict
-- Aba da loja na tela de loadout: textos, cores, medidas e animações. Cores e fontes comuns vêm do
-- UiConfig e do SettingsConfig.Menu. São vendidos o 2x XP pessoal, o do time (a Ração) e o Self-revive
-- (IDs no ProductConfig), o VIP, o Starter Pack, a capacidade de terra e a terra em dobro (passes no
-- UnlockConfig). O preço é o do Roblox.

local BlockPlacementConfig = require(script.Parent.BlockPlacementConfig)
local StarterPackConfig = require(script.Parent.StarterPackConfig)
local VipConfig = require(script.Parent.VipConfig)

local STARTER_PACK_DETAIL =
	`Vector + {StarterPackConfig.SelfRevives} Self-Revives + 2x XP {StarterPackConfig.XpBoostSeconds // 60} min`

local VIP_ACCENT_COLOR = Color3.fromRGB(255, 232, 120) -- o ouro comum some no fundo dourado
local VIP_XP_COLOR = Color3.fromRGB(124, 255, 107)

local function colorize(text: string, color: Color3): string
	return `<font color="#{color:ToHex()}">{text}</font>`
end

local function perk(text: string): string
	return `{colorize("\u{2605}", VIP_ACCENT_COLOR)} {text}`
end

-- Uma vantagem por linha, em RichText
local VIP_DETAIL = table.concat({
	perk(`{colorize(VipConfig.ChatTag, VIP_ACCENT_COLOR)} chat tag`),
	perk(`{colorize("Gold", VIP_ACCENT_COLOR)} name + crown`),
	perk(colorize(`+{VipConfig.XpBonusPercent}% XP FOREVER`, VIP_XP_COLOR)),
	perk(`{colorize("Gold", VIP_ACCENT_COLOR)} helmet &amp; backpack`),
	perk(`{colorize("Elite", VIP_ACCENT_COLOR)} uniform`),
}, "\n")

local DOUBLE_DIRT_PER_DIG = BlockPlacementConfig.BlocksPerDig
	* BlockPlacementConfig.DoubleDirtMultiplier

return table.freeze({
	Texts = table.freeze({
		BoostTitle = "MY 2x XP",
		BoostDescription = "Only YOU get it. Lasts 15 minutes",
		RationTitle = "TEAM 2x XP",
		RationDescription = "Your WHOLE TEAM gets it. 15 minutes",
		Price = "{price} ROBUX",
		Saving = "SAVE {percent}%",
		-- O selo de economia de um pacote, em duas linhas
		SavingTitle = "SAVE",
		SavingPercent = "{percent}%",
		Balance = "You have: {count}", -- saldo de Self-revive
		VipName = "VIP",
		VipBadge = "PAY ONCE, KEEP FOREVER",
		VipDetail = VIP_DETAIL,
		StarterPackName = "STARTER PACK",
		StarterPackDetail = STARTER_PACK_DETAIL,
		ComingSoon = "COMING SOON",
		Owned = "\u{2714} OWNED",
		-- Card de mais terra: a compra oferecida de quantas há, e o máximo antes e depois dela
		DirtTitle = "MORE DIRT {step}/{total}",
		DirtDescription = "Carry {limit} \u{2192} {nextLimit}. Forever!",
		DirtFullDescription = "You carry {limit}",
		DoubleDirtTitle = `{BlockPlacementConfig.DoubleDirtMultiplier}x DIRT`,
		DoubleDirtDescription = `Every dig gives {DOUBLE_DIRT_PER_DIG} dirt. Forever!`,
	}),

	-- Cards do 2x XP, no ProductConfig
	BoostProductKey = "XpBoost",
	RationProductKey = "Ration",

	-- Cards do Self-revive, da esquerda para a direita, pela chave do ProductConfig
	SelfReviveOffers = table.freeze({
		table.freeze({
			ProductKey = "SelfReviveSingle",
			Name = "REVIVE x1",
			Detail = "Get back up where you fell",
		}),
		table.freeze({
			ProductKey = "SelfReviveTriple",
			Name = "REVIVE x3",
			Detail = "Three comebacks",
			-- Selo com a economia sobre comprar o mesmo tanto neste pacote
			ComparedTo = "SelfReviveSingle",
		}),
	}),

	BoostColor = Color3.fromRGB(124, 82, 184),
	-- Verde do destaque da Ração, das bordas para o meio
	FeaturedEdgeColor = Color3.fromRGB(46, 184, 76),
	FeaturedCenterColor = Color3.fromRGB(128, 214, 96),
	StarterPackColor = Color3.fromRGB(70, 97, 156),

	-- Ícones desenhados por código
	PersonColor = Color3.fromRGB(255, 198, 36),
	TeammateColor = Color3.fromRGB(240, 246, 255),
	GunColor = Color3.fromRGB(34, 37, 46),
	GunAccentColor = Color3.fromRGB(255, 198, 36),
	SyringeMetalColor = Color3.fromRGB(214, 220, 230),
	SyringeGlassColor = Color3.fromRGB(240, 246, 255),
	SyringeLiquidColor = Color3.fromRGB(70, 214, 110),
	-- Cubos de terra: a face é da cor do bloco de terra (BlockConfig)
	DirtTopColor = Color3.fromRGB(178, 128, 84),
	DirtSpeckColor = Color3.fromRGB(92, 62, 40),
	-- Pá do card de terra em dobro
	ShovelHandleColor = Color3.fromRGB(196, 146, 92),
	ShovelBladeColor = Color3.fromRGB(196, 204, 216),

	-- Card do VIP, no topo: degradê dourado, com contorno e título dourados (o ouro é o do VipConfig)
	VipEdgeColor = Color3.fromRGB(128, 86, 6),
	VipCenterColor = Color3.fromRGB(184, 134, 20),
	VipGlowColor = Color3.fromRGB(255, 246, 190), -- o contorno pulsa até esta cor
	VipBorderThickness = 4,

	-- Medidas em pixels. A grade enche a área das colunas; na menor tela, com 206 de altura, as cinco
	-- linhas passam dela e a aba rola
	ContentPadding = 2, -- para a rolagem não cortar o contorno dos blocos
	ContentGap = 5,
	TextStrokeTransparency = 0.4,

	FeaturedBaseColor = Color3.new(1, 1, 1), -- o degradê verde multiplica esta cor

	MinTileHeight = 130,
	TileInset = 6, -- das bordas do card ao conteúdo e ao botão
	TileIconWidth = 84,
	TileTitleHeight = 24,
	TileTitleTextSize = 18,
	TileDetailHeight = 42, -- três linhas, nos cards de meia largura
	TileDetailTextSize = 12,

	-- Cards do Self-revive: a explicação em duas linhas dá lugar ao saldo, na mesma altura total
	ReviveDetailHeight = 28,
	BalanceHeight = 14,
	BalanceTextSize = 11,

	PeopleIconScale = 1,
	SmgIconScale = 1.15,
	SyringeIconScale = 1.5,
	DirtIconScale = 1,
	DoubleDirtIconScale = 1,

	-- Os cards da largura toda são mais altos. O do VIP cabe inteiro na menor tela, com o botão
	VipTileHeight = 200,
	VipIconWidth = 112,
	VipTitleHeight = 34,
	VipTitleTextSize = 32,
	VipDetailHeight = 104, -- cinco linhas
	VipDetailTextSize = 13,
	VipDetailLineHeight = 1.5,
	VipCrownSize = Vector2.new(84, 60),
	VipCrownOutline = 2,

	StarterPackTileHeight = 152,
	StarterPackIconWidth = 120,
	StarterPackTitleHeight = 34,
	StarterPackTitleTextSize = 24,
	StarterPackDetailHeight = 48,
	StarterPackDetailTextSize = 15,

	-- "MORE DIRT 1/3" não cabe na meia largura no tamanho comum
	DirtTitleTextSize = 14,

	-- Selo grande dos destaques, no canto de cima, à direita. Só diz o que é verdade: a economia do
	-- Starter Pack é calculada pelos preços do Roblox, sobre os itens vendidos separados
	BadgeHeight = 30,
	BadgeTextSize = 14,
	BadgePadding = 8,
	BadgeInset = 10,

	ButtonHeight = 44,
	ButtonTextSize = 16,

	-- Selo de economia de um pacote: dentro do card, à direita dos textos, com a porcentagem grande
	SavingBadgeSize = Vector2.new(60, 54),
	SavingTitleHeight = 22,
	SavingTitleTextSize = 14,
	SavingPercentTextSize = 26,

	Animation = table.freeze({
		-- Toque em um card: encolhe e volta. O impulso é em escala por segundo
		PressImpulse = 2.5,
		PressSpring = table.freeze({ Frequency = 5, DampingRatio = 0.35 }),

		-- Os ícones sobem e descem em volta do lugar deles
		FloatDistance = 2,
		FloatDuration = 1,

		-- Meia volta do contorno do VIP
		GlowDuration = 0.7,

		-- O selo dos destaques cresce e volta
		BadgePulseScale = 1.08,
		BadgePulseDuration = 0.45,

		-- Faixa clara que atravessa os destaques
		ShineColor = Color3.new(1, 1, 1),
		ShineDuration = 1.2,
		ShineInterval = 1.8,
		ShineTransparency = 0.45,
		ShineRotation = 20,
		ShineWidth = 0.1, -- metade da faixa, em fração da largura do destaque
	}),
})
