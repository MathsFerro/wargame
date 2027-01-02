--!strict
-- Aba da loja na tela de loadout e cards do menu de compra da tela de morte: textos, cores, medidas e
-- animações. Cores e fontes comuns vêm do UiConfig e do SettingsConfig.Menu. São vendidos o 2x XP pessoal, o do time (a Ração) e o Self-revive
-- (IDs no ProductConfig), o VIP, o Starter Pack, a capacidade de terra e a terra em dobro (passes no
-- UnlockConfig). O preço é o do Roblox.

local BlockPlacementConfig = require(script.Parent.BlockPlacementConfig)
local ProductConfig = require(script.Parent.ProductConfig)
local StarterPackConfig = require(script.Parent.StarterPackConfig)
local VipConfig = require(script.Parent.VipConfig)

local BOOST_PRODUCT_KEY = "XpBoost"
local RATION_PRODUCT_KEY = "Ration"

local STARTER_PACK_DETAIL =
	`VECTOR + {StarterPackConfig.SelfRevives} REVIVES + 2x XP {StarterPackConfig.XpBoostSeconds // 60} MIN`
local BOOST_DURATION = `{ProductConfig.Products[BOOST_PRODUCT_KEY].XpBoostSeconds // 60} MINUTES`
local RATION_DURATION = `{ProductConfig.Products[RATION_PRODUCT_KEY].RationSeconds // 60} MINUTES`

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

return table.freeze({
	Texts = table.freeze({
		BoostTitle = "MY 2x XP",
		BoostDetail = `ONLY YOU\n{BOOST_DURATION}`,
		RationTitle = "TEAM 2x XP",
		RationDetail = `WHOLE TEAM\n{RATION_DURATION}`,
		-- Preço, economia e saldo dos cards do menu de compra da tela de morte
		Price = "{price} ROBUX",
		-- O selo de economia de um pacote, em duas linhas
		SavingTitle = "SAVE",
		SavingPercent = "{percent}%",
		Balance = "You have: {count}", -- saldo de Self-revive
		-- Os mesmos, curtos, nos blocos da aba
		MosaicPrice = "R$ {price}",
		MosaicBalance = "HAVE {count}",
		Saving = "SAVE {percent}%", -- selo do Starter Pack
		-- Preço riscado do Starter Pack: o que os itens dele custam hoje comprados um a um
		SeparatePrice = "Bought separately: <s>R$ {price}</s>",
		VipName = "VIP",
		VipBadge = "PAY ONCE, KEEP FOREVER",
		VipDetail = VIP_DETAIL,
		StarterPackName = "STARTER PACK",
		StarterPackDetail = STARTER_PACK_DETAIL,
		ComingSoon = "COMING SOON",
		Owned = "\u{2714} OWNED",
		-- Bloco de mais terra: a compra oferecida de quantas há, e o máximo antes e depois dela
		DirtTitle = "MORE DIRT",
		DirtStep = "{step}/{total} {limit} \u{2192} {nextLimit}",
		DirtFull = "{step}/{total} MAX {limit}",
		DoubleDirtTitle = `{BlockPlacementConfig.DoubleDirtMultiplier}x DIRT`,
		DoubleDirtDetail = "FOREVER",
	}),

	-- Toca a cada compra feita no jogo. Em ReplicatedStorage.Sounds, montado no Studio
	PurchaseSoundName = "CashRegisterSound",

	-- Cards do 2x XP, no ProductConfig
	BoostProductKey = BOOST_PRODUCT_KEY,
	RationProductKey = RATION_PRODUCT_KEY,

	-- Cards do Self-revive, da esquerda para a direita, pela chave do ProductConfig
	SelfReviveOffers = table.freeze({
		table.freeze({
			ProductKey = "SelfReviveSingle",
			Name = "REVIVE x1",
			Detail = "Get back up where you fell", -- só no menu de compra da tela de morte
		}),
		table.freeze({
			ProductKey = "SelfReviveTriple",
			Name = "REVIVE x3",
			Detail = "Three comebacks",
			-- Selo com a economia sobre comprar o mesmo tanto neste pacote
			ComparedTo = "SelfReviveSingle",
		}),
	}),

	-- Quadrado atrás do ícone de cada 2x XP: o pessoal e o do time (a Ração)
	BoostColor = Color3.fromRGB(124, 82, 184),
	RationColor = Color3.fromRGB(46, 184, 76),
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

	-- Bloco do VIP: degradê dourado, com contorno e título dourados (o ouro é o do VipConfig)
	VipEdgeColor = Color3.fromRGB(128, 86, 6),
	VipCenterColor = Color3.fromRGB(184, 134, 20),
	VipGlowColor = Color3.fromRGB(255, 246, 190), -- o contorno pulsa até esta cor
	VipCrownSize = Vector2.new(84, 60),
	VipCrownOutline = 2,

	TextStrokeTransparency = 0.4,

	FeaturedBaseColor = Color3.new(1, 1, 1), -- o degradê dourado do VIP multiplica esta cor

	-- Mosaico fixo da aba, em medidas de desenho da tela de loadout: o VIP à esquerda, na altura toda
	-- e, à direita, o Starter Pack, os dois 2x XP e quatro blocos pequenos. Cabe sem rolagem
	-- As alturas dos blocos são as mínimas, de quando o mosaico ocupa a menor área da aba
	Mosaic = table.freeze({
		Gap = 6,
		Inset = 4, -- das bordas do bloco ao conteúdo e ao botão
		MinTextSize = 11,
		ButtonHeight = 44,
		ButtonTextSize = 13,
		DetailTextSize = 11,

		VipWidth = 252,
		VipHeight = 223,
		VipInset = 8,
		VipBorderThickness = 3,
		VipCrownScale = 0.5,
		VipTitleHeight = 32,
		VipTitleTextSize = 30,
		VipBadgeTop = 44,
		VipBadgeHeight = 18,
		VipDetailTop = 68,
		VipDetailTextSize = 13,
		VipDetailLineHeight = 1.3,

		-- Selo pequeno, de uma linha
		BadgeHeight = 16,
		BadgeTextSize = 11,
		BadgePadding = 5,

		StarterPackHeight = 52,
		StarterPackIconWidth = 50,
		StarterPackIconScale = 0.45,
		StarterPackTitleTop = 2,
		StarterPackTitleHeight = 18,
		StarterPackTitleTextSize = 15,
		StarterPackDetailTop = 20,
		StarterPackDetailHeight = 15,
		StarterPackDetailTextSize = 12,
		StarterPackPriceTop = 35,
		StarterPackPriceHeight = 14,
		StarterPackPriceTextSize = 12,
		StarterPackButtonWidth = 110,

		BoostHeight = 58,
		BoostIconSize = 24, -- lado do quadrado colorido atrás do ícone
		BoostIconScale = 0.3,
		BoostTop = 6, -- do quadrado e do título
		BoostTitleTextSize = 13,
		BoostDetailTop = 31,
		BoostDetailHeight = 26, -- duas linhas
		BoostButtonWidth = 76,

		-- Blocos pequenos: ícone, título e uma linha de estado em cima do botão
		SmallHeight = 101,
		SmallIconCenterY = 15,
		SmallIconScale = 0.4,
		SmallSyringeScale = 0.7,
		SmallTitleTop = 26,
		SmallTitleHeight = 14,
		SmallTitleTextSize = 12,
		SmallDetailTop = 40,
		SmallDetailHeight = 13,
		-- Selo de economia, em duas linhas, no canto de cima; o ícone vai para o lado
		SavingBadgeSize = Vector2.new(34, 24),
		SavingBadgeInset = 2,
		SavingIconCenterX = 28,
	}),

	-- Cards do Self-revive do menu de compra da tela de morte (ShopContent.createReviveCards)
	MinTileHeight = 130,
	TileInset = 6, -- das bordas do card ao conteúdo e ao botão
	TileIconWidth = 84,
	TileTitleHeight = 24,
	TileTitleTextSize = 18,
	TileDetailTextSize = 14,
	-- A explicação em duas linhas e, abaixo, o saldo
	ReviveDetailHeight = 28,
	BalanceHeight = 14,
	BalanceTextSize = 13,
	SyringeIconScale = 1.5,
	BadgeInset = 10, -- do selo de economia à borda do card
	ButtonHeight = 44,
	ButtonTextSize = 16,
	-- Selo de economia de um pacote: dentro do card, à direita dos textos, com a porcentagem grande
	SavingBadgeSize = Vector2.new(60, 54),
	SavingTitleHeight = 22,
	SavingTitleTextSize = 15,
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
