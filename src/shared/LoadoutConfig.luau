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
	{ Attribute = "BodyDamage", Label = "DMG", Unit = "", Empty = 0, Full = 100 },
	{ Attribute = "FireRate", Label = "RATE", Unit = "/s", Empty = 0, Full = 10 },
	{ Attribute = "ReloadDuration", Label = "LOAD", Unit = "s", Empty = 6, Full = 0 },
	{ Attribute = "MagazineSize", Label = "MAG", Unit = "", Empty = 0, Full = 100 },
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
	-- Loadout", que não muda de lugar. A linha fica centralizada na tela: Position é o meio da
	-- borda de baixo dela
	DeathButtons = table.freeze({
		Gap = 12,
		MaxTextSize = 20,
		TextPadding = 6,
		-- Contagem do respawn, centrada na linha
		CountdownText = "Respawn in {seconds}",
		CountdownTextSize = 20,
		CountdownSize = Vector2.new(300, 24),
		CountdownGap = 8, -- até os botões
		Default = table.freeze({
			Position = UDim2.new(0.5, 0, 1, -100),
			Size = Vector2.new(412, 50),
			IsCountdownAbove = true,
		}),
		-- No terço de cima, acima da área do analógico e da coluna do "Crouch" e dos "Lean".
		-- Conferir em 667x375 ao mudar
		Touch = table.freeze({
			Position = UDim2.new(0.5, 0, 1 / 3, -5),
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
		TabWidth = 82, -- cabem cinco, com o selo, ao lado do canto livre para o killfeed
		TabHeight = 26,
		TabHitHeight = 44, -- área de toque: passa do header sem cobrir as colunas
		TabGap = 6,
		TabTextSize = 18,
		-- Selo à direita de uma aba, no lugar da seguinte: só para a última
		TabBadgeText = "NEW",
		TabBadgeSize = Vector2.new(28, 16),
		TabBadgeGap = 4,
		TabBadgeTextSize = 11,
		-- Nível do jogador, no canto direito do header, sobre a barra da XP dentro do nível: cabe
		-- depois das abas e do selo
		LevelBadgeText = "LEVEL {level}",
		LevelBadgeTextSize = 12,
		LevelBadgeWidth = 108, -- cabe "LEVEL 100"
		Padding = 10, -- entre as colunas e até as bordas da janela
		Gap = 6, -- acima e abaixo das colunas
		-- Fração da janela da coluna da lista (seções e itens); o resto é do painel do item
		ListColumnScale = 0.42,
		SectionHeight = 32,
		SectionHitHeight = 44, -- área de toque: passa um pouco por cima da lista
		SectionGap = 4,
		SectionTextSize = 11,
		RowHeight = 56,
		RowGap = 4,
		RowIconSize = Vector2.new(70, 48),
		LockTagSize = Vector2.new(58, 22), -- etiqueta de bloqueio na linha da lista
		LockBandHeight = 26, -- faixa de bloqueio no pé do palco
		LockBandOverlap = 0.5, -- fração da faixa que pode passar por cima do item bloqueado
		-- Largura sobre altura da arma no palco. Não cresce além do espaço que tem
		PreviewAspectRatio = 2.4,
		PreviewInset = 4,
		DetailInset = 8, -- dos botões até as bordas do painel do item
		DetailTextInset = 12, -- do nome e dos atributos até as bordas do painel
		DetailGap = 6, -- entre os atributos e os botões, e dos botões até o pé do painel
		ActionGap = 8, -- entre o botão de bloqueio e o de compra
		LockButtonScale = 0.6, -- fração da linha do botão de bloqueio, ao lado do de compra
		DeployHeight = 44,
		DeployWidth = 360,
		DeployGap = 8, -- entre a janela e o que fica solto acima e abaixo dela
		NameHeight = 20,
		CategoryTextSize = 11, -- classe do item, ao lado do nome
		CategoryGap = 10,
		StatRowHeight = 15,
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
		LockedIconColor = Color3.fromRGB(115, 115, 115), -- multiplica a miniatura do palco
		DetailPanelColor = Color3.fromRGB(58, 66, 87), -- painel do item, entre o corpo e o card
	}),
}

return table.freeze(LoadoutConfig)
