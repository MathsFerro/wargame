--!strict
-- Self-revive: local em que o jogador volta, espera da compra e botão da tela de morte.
-- Distâncias em studs, tempos em segundos e medidas em pixels.

local ReviveConfig = {
	-- O que a tela de morte vende, na ordem do menu
	ProductKeys = table.freeze({ "SelfReviveSingle", "SelfReviveTriple" }),

	-- Atributos do Player que o server publica para a tela
	AvailableAttribute = "CanRevive", -- a morte atual aceita o revive
	RevivedAttribute = "IsRevived", -- o personagem atual veio de um revive
	PendingAttribute = "IsRevivePending", -- compra creditada, e o revive sai em instantes

	RequestCooldown = 0.5,
	PurchaseTimeout = 120, -- quanto o respawn espera com a janela de compra aberta
	ReceiptTimeout = 10, -- quanto ainda espera pelo recibo depois de ela fechar com a compra
	-- O recibo costuma chegar com a janela do Roblox ainda na tela: o revive da compra espera ela
	-- fechar e mais esta folga
	PurchaseReviveDelay = 1,
	CloseTimeout = 30, -- com a compra creditada e a janela sem fechar, revive assim mesmo depois disso
	-- Quanto o tempo do respawn fica parado com o menu de compra aberto. Depois disso, volta a correr.
	-- Com uma compra em andamento, vale o PurchaseTimeout, e o prazo recomeça quando ela é cancelada
	MenuTimeout = 60,
	MenuOpenCooldown = 0.5, -- entre dois avisos de menu aberto; o de fechado nunca é descartado

	-- Quanto uma compra feita na tela de morte é lembrada à espera do recibo. Depois disso, ele só
	-- soma ao saldo, sem aviso
	PurchaseMemory = 120,
	MaxPendingPurchases = 5, -- por jogador; ao passar, a mais antiga é esquecida

	-- Abaixo disso, a morte foi uma queda do mapa
	MinDeathHeight = -20,

	Spot = table.freeze({
		SearchRadius = 10,
		SearchStep = 1.25, -- entre dois pontos testados
		StepHeight = 3, -- também procura um bloco acima do local
		MaxFallDistance = 250,
		SoleHeight = 0.1, -- espessura da base varrida para baixo até o apoio
		FloorGap = 0.1, -- entre o apoio e o corpo medido, para o chão não contar
	}),

	-- Compra da tela de morte que ficou no saldo
	SavedMessage = "Self-Revive saved for later",

	Button = table.freeze({
		MaxTextSize = 22, -- diminui para caber no botão
		TextPadding = 6,
		TapDelay = 0.5, -- toques ignorados depois que ele aparece, de quem morreu atirando
		StockText = "REVIVE x{count}",
		BuyText = "Self Revive", -- sem saldo: os pacotes e os preços ficam no menu de compra
		BusyText = "REVIVING...",
		FailureMessage = "Couldn't revive. Try again",
	}),

	-- Menu de compra de quem não tem saldo: janela no centro da tela, com os cards dos pacotes da
	-- loja (medidas deles no ShopConfig)
	Menu = table.freeze({
		DisplayOrder = 13, -- acima da tela de morte e abaixo do Settings (15) e do killfeed (20)
		Title = "SELF REVIVE",
		Width = 580, -- cabe em um celular de 667x375
		HeaderHeight = 48,
		Padding = 8, -- das bordas da janela aos cards
		Gap = 6, -- entre os dois cards
		-- Fração da tela que a janela pode ocupar; acima disso, ela é reduzida
		ScreenFraction = 0.9,
	}),
}

return table.freeze(ReviveConfig)
