--!strict
-- Pedidos, tempos, atributos exibidos, medidas e cores da tela de loadout. Medidas em pixels.
-- Fontes, destaque amarelo e cantos vêm do SettingsConfig.Menu; os fundos comuns às janelas vêm do UiConfig.

local GadgetConfig = require(script.Parent.GadgetConfig)
local ThrowableConfig = require(script.Parent.ThrowableConfig)
local WeaponConfig = require(script.Parent.WeaponConfig)

export type Slot = WeaponConfig.Slot | "Gadget" | "Throwable"

-- Gadget de quem não leva nenhum
local NO_GADGET = ""

-- Id do item escolhido em cada slot
export type Loadout = {
	Primary: string,
	Secondary: string,
	Gadget: string,
	Throwable: string,
}

-- Barra de um atributo do WeaponConfig: vazia em Empty e cheia em Full. Com Empty maior que Full,
-- o valor menor é o melhor
export type Stat = {
	Attribute: string,
	Label: string,
	Unit: string,
	Empty: number,
	Full: number,
}

local STATS: { Stat } = {
	{ Attribute = "BodyDamage", Label = "DAMAGE", Unit = "", Empty = 0, Full = 100 },
	{ Attribute = "FireRate", Label = "FIRE RATE", Unit = "/s", Empty = 0, Full = 10 },
	{ Attribute = "ReloadDuration", Label = "RELOAD", Unit = " s", Empty = 6, Full = 0 },
	{ Attribute = "MagazineSize", Label = "MAGAZINE", Unit = "", Empty = 0, Full = 100 },
}

for _, stat in STATS do
	table.freeze(stat)
end

local LoadoutConfig = {
	NoGadget = NO_GADGET,
	-- Já marcado na primeira abertura da tela
	DefaultLoadout = table.freeze({
		Primary = WeaponConfig.DefaultWeapons.Primary,
		Secondary = WeaponConfig.DefaultWeapons.Secondary,
		Gadget = GadgetConfig.Gadgets.DirtBox.Id,
		Throwable = ThrowableConfig.DefaultThrowable,
	}),
	-- Abre a tela no PC; com o jogador vivo, também a fecha
	ToggleKey = Enum.KeyCode.T,
	-- Segundos entre pedidos do mesmo tipo (Deploy, Edit Loadout ou salvar)
	RequestCooldown = 0.5,
	-- Segundos a mais na contagem do client: o server pode perceber a morte depois dele
	CountdownMargin = 0.5,
	-- Segundos sem o personagem até o "Deploy" liberar de novo. Cobre uma nova tentativa de
	-- nascimento do server
	SpawnTimeout = 15,

	-- Na ordem do painel de detalhes
	Stats = table.freeze(STATS),

	-- Botão da tela na barra do topo, para quem joga por toque, com a mochila desenhada por código
	TopbarButton = table.freeze({
		Slot = 1, -- o 0 é o do Settings e o 2, o do Scoreboard
		BodySize = Vector2.new(24, 26),
		BodyBottom = 8, -- da base do botão
		BodyRadius = 7,
		HandleSize = Vector2.new(10, 10),
		HandleThickness = 3,
		PocketSize = Vector2.new(16, 10),
		PocketBottom = 3, -- da base da mochila
	}),

	-- Linha de botões da tela de morte: o da esquerda é o "Revive", e o da direita, o "Edit
	-- Loadout", que não muda de lugar. Position é o canto inferior direito da linha
	DeathButtons = table.freeze({
		Gap = 12,
		MaxTextSize = 20,
		TextPadding = 6,
		-- Contagem do respawn, centrada no "Edit Loadout"
		CountdownText = "Respawn in {seconds}",
		CountdownTextSize = 20,
		CountdownSize = Vector2.new(300, 24),
		CountdownGap = 8, -- até os botões
		Default = table.freeze({
			Position = UDim2.new(0.5, 100, 1, -100), -- o da direita fica no centro da tela
			Size = Vector2.new(412, 50),
			IsCountdownAbove = true,
		}),
		-- No terço de cima, acima da área do analógico, entre a segunda linha de botões do topo e
		-- a coluna do "Crouch" e dos "Lean". Conferir em 667x375 ao mudar
		Touch = table.freeze({
			Position = UDim2.new(0.5, 79, 1 / 3, -5),
			Size = Vector2.new(252, 50),
			-- Embaixo: acima dos botões ficaria sobre o placar
			IsCountdownAbove = false,
		}),
	}),
	Screen = table.freeze({
		DisplayOrder = 10,
		-- Fração da tela do conjunto aviso, janela e "Deploy". Abaixo de MinSize, o conteúdo é reduzido;
		-- acima de ReferenceSize, ampliado.
		ScreenFraction = Vector2.new(0.9, 0.98),
		MinSize = Vector2.new(600, 354),
		ReferenceSize = Vector2.new(900, 494),
		HeaderHeight = 32,
		TabWidth = 110,
		TabHeight = 26,
		TabHitHeight = 44, -- área de toque: passa do header sem cobrir as colunas
		TabGap = 8,
		TabTextSize = 18,
		Padding = 10, -- entre as colunas e até as bordas da janela
		Gap = 6, -- acima e abaixo das colunas
		CardGap = 8,
		SlotColumnWidth = 144,
		SlotGap = 6,
		DetailColumnWidth = 212,
		TrailHeight = 22,
		CardHeight = 160,
		DeployHeight = 44,
		DeployWidth = 360,
		DeployGap = 8, -- entre a janela e o que fica solto acima e abaixo dela
		NameHeight = 24,
		StatRowHeight = 17,
		EquipHeight = 44,
		ViewedBorderThickness = 3,

		-- Volta do contorno e do tamanho do "Equip" disponível, para chamar o toque
		EquipPulseScale = 1.04,
		EquipPulseDuration = 0.6,

		-- Morto e com o respawn liberado, o fundo esconde o jogo
		DarkBackdropTransparency = 0,
		DarkenDuration = 0.4,
		WarningColor = Color3.fromRGB(255, 215, 0),
		WarningTextSize = 24,
		-- No toque o aviso fica na barra do topo, depois dos botões, e encolhe para caber
		WarningMinTextSize = 13,
		WarningRightMargin = 8,
		EquippedMarkColor = Color3.fromRGB(46, 170, 74),
		EquipBorderColor = Color3.new(1, 1, 1),
		LockedColor = Color3.fromRGB(216, 58, 48), -- faixa do que libera o item: o nível ou o pacote
		LockedShadeColor = Color3.fromRGB(20, 22, 30),
		LockedShadeTransparency = 0.65,
	}),
}

return table.freeze(LoadoutConfig)
