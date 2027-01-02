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
		-- Medida de desenho do conjunto da janela e do "Deploy", que um UIScale uniforme leva até a área
		-- abaixo da barra do Roblox. A largura é fixa; a altura é a mínima, e o que sobrar na tela vai
		-- para o conteúdo das abas
		DesignSize = Vector2.new(655, 311),
		EdgeMargin = 0.01, -- fração da tela livre de cada lado e no pé
		TopbarGap = 2, -- pixels da tela entre a barra do Roblox e o conjunto
		ResizeDelay = 0.2, -- da última mudança de tamanho da tela até refazer as miniaturas
		HeaderHeight = 32,
		TabWidth = 82, -- cabem cinco, com o selo, ao lado do canto livre para o killfeed
		TabHeight = 26,
		TabHitHeight = 44, -- área de toque: passa do header sem cobrir as colunas
		TabGap = 6,
		TabTextSize = 18,
		-- Selo à direita de uma aba, no lugar da seguinte: só para a última
		TabBadgeText = "NEW",
		TabBadgeSize = Vector2.new(34, 18),
		TabBadgeGap = 4,
		TabBadgeTextSize = 13,
		-- Nível do jogador, no canto direito do header, sobre a barra da XP dentro do nível: cabe
		-- depois das abas e do selo
		LevelBadgeText = "LEVEL {level}",
		LevelBadgeTextSize = 14,
		LevelBadgeWidth = 108, -- cabe "LEVEL 100"
		Padding = 10, -- das abas até as bordas do header, e do "Deploy" até o texto ao lado dele
		Gap = 6, -- entre o header e o conteúdo das abas
		DeployHeight = 44,
		DeployWidth = 360,
		DeployGap = 6, -- entre a janela e o "Deploy"
		ViewedBorderThickness = 3, -- do cartão visto na trilha e do "Equip" disponível

		-- Volta do contorno e do tamanho do "Equip" disponível, para chamar o toque
		EquipPulseScale = 1.04,
		EquipPulseDuration = 0.6,

		-- Morto e com o respawn liberado, o fundo esconde o jogo
		DarkBackdropTransparency = 0,
		DarkenDuration = 0.4,
		WarningColor = Color3.fromRGB(255, 215, 0),
		WarningTextSize = 24,
		-- O aviso fica na barra do topo, depois dos botões do Roblox, e encolhe para caber
		WarningMinTextSize = 13,
		EquippedMarkColor = Color3.fromRGB(46, 170, 74),
		EquipBorderColor = Color3.new(1, 1, 1),
		LockedIconColor = Color3.fromRGB(115, 115, 115), -- multiplica a miniatura do item bloqueado
		LockedCardColor = Color3.fromRGB(63, 70, 88), -- cartão bloqueado da trilha

		-- Título de cada slot, nos blocos do mosaico e no menu do "CHANGE"
		SlotTitles = table.freeze({
			Primary = "PRIMARY",
			Secondary = "SIDEARM",
			Gadget = "GADGET",
			Throwable = "THROW",
		}),

		-- Linha de um atributo da arma: rótulo, barra e valor
		StatBars = table.freeze({
			LabelWidth = 42,
			ValueWidth = 44,
			Gap = 6, -- entre a barra e o valor
			TextSize = 12,
			MissingValue = "-",
		}),

		-- Aba "Loadout": um bloco por slot e o do próximo desbloqueio. Em cima, a primária (dois
		-- terços da largura) e a secundária; embaixo, gadget, arremessável e próximo desbloqueio
		Mosaic = table.freeze({
			Gap = 6, -- entre os blocos
			BottomRowHeight = 62,
			Inset = 10, -- do conteúdo até as bordas dos blocos das armas
			LabelTop = 8,
			LabelHeight = 14,
			LabelTextSize = 12,
			PrimaryNameTextSize = 22,
			PrimaryNameHeight = 26,
			PrimaryPreviewWidth = 240, -- o resto da largura é dos atributos e do "CHANGE"
			StatRowHeight = 18,
			StatBarHeight = 6,
			SecondaryNameTextSize = 16,
			SecondaryNameHeight = 18,
			PreviewGap = 4, -- acima e abaixo da miniatura
			ChangeText = "CHANGE",
			ChangeHeight = 44,
			ChangeTextSize = 16,
			ChangeIconGap = 8, -- entre o ícone de troca e o texto
			-- Linhas do gadget e do arremessável
			RowInset = 6,
			RowPreviewWidth = 56,
			RowTextGap = 8, -- da miniatura até os textos
			RowNameTextSize = 14,
			RowNameHeight = 16,
			RowChangeInset = 9, -- do "CHANGE" quadrado até as bordas do bloco
			CountText = "x{count}", -- unidades do arremessável por nascimento
			-- Bloco dourado
			NextUnlockTitle = "NEXT UNLOCK",
			NextUnlockNameTextSize = 13,
			NextUnlockNameHeight = 15,
			NextUnlockLevelText = "LEVEL {level}",
			NextUnlockBarHeight = 7,
		}),

		-- Menu do "CHANGE": a largura toda da tela, no mesmo topo e no mesmo pé do conjunto
		ChangeMenu = table.freeze({
			ScreenMargin = 4, -- do contorno até os lados da tela
			BorderThickness = 3,
			Padding = 8, -- do conteúdo até as bordas do painel
			TitleText = "{slot} UNLOCK TRACK",
			TitleTop = 5,
			TitleHeight = 22,
			TitleTextSize = 20,
			LevelText = "YOU ARE LEVEL {level}",
			SubtitleHeight = 14,
			SubtitleTextSize = 12,
			CloseInset = 4, -- do "X" até o canto do painel
			SwipeText = "SWIPE \u{25B6}",
			SwipeWidth = 90,
			SwipeGap = 8, -- da dica até o "X"
			TrackTop = 48, -- a trilha ocupa o que sobra até o painel do item
			DetailGap = 6, -- entre a trilha e o painel
			DetailHeight = 102, -- painel do item visto, no pé
		}),

		-- Trilha de níveis do menu: um nó por nível com item no slot e, sob ele, os cartões
		Track = table.freeze({
			NodeSize = Vector2.new(52, 26),
			NodeTextSize = 12,
			NodeLevelText = "LV {level}",
			NodePackText = "PACK",
			BarHeight = 8,
			CardsTop = 30, -- abaixo dos nós
			Gap = 8, -- entre colunas e entre cartões
			MaxRows = 2, -- cartões empilhados sob um nó; o que passar abre outra coluna
			ColumnWidth = 108, -- quando a trilha rola
			-- Se todas as colunas cabem com pelo menos esta largura, enchem a área e a trilha não rola
			FitMinColumnWidth = 70,
			CardInset = 4, -- da miniatura até as bordas do cartão
			CardNameHeight = 16,
			CardTallNameHeight = 28, -- cartão sozinho na coluna: o nome pode quebrar em duas linhas
			CardNameTextSize = 12,
			CardMinNameTextSize = 11, -- o nome encolhe até aqui para caber
			LockTagSize = Vector2.new(48, 16),
			LockTagTextSize = 11,
			LockTagLockWidth = 14, -- área do cadeado, antes do texto da etiqueta
			LockScale = 0.6, -- do cadeado na etiqueta
			MarkSize = 16,
			MarkText = "\u{2714}",
			MarkTextSize = 11,
			-- Só com mouse e teclado: setas nas pontas e roda do mouse
			ArrowWidth = 30,
			ArrowTextSize = 18,
			PreviousText = "\u{25C0}",
			NextText = "\u{25B6}",
			ScrollColumns = 2, -- colunas por clique na seta ou passo da roda
		}),

		-- Painel do item visto no menu: miniatura, nome, classe, atributos comparados com o equipado
		-- (ou a descrição) e os botões
		Detail = table.freeze({
			Inset = 8,
			PreviewWidth = 150,
			BandHeight = 18, -- faixa do que libera o item bloqueado, no pé da miniatura
			BandTextSize = 12,
			BandLevelText = "LEVEL {level}",
			BandLockScale = 0.65,
			BandLockWidth = 18, -- área do cadeado, antes do texto da faixa
			TextLeft = 172,
			InfoGap = 16, -- do nome, da classe e dos atributos, que enchem o meio, até os botões
			NameTop = 5,
			NameHeight = 21,
			NameTextSize = 20,
			CategoryHeight = 13,
			CategoryTextSize = 12,
			StatsGap = 3, -- entre a classe e os atributos
			StatRowHeight = 14,
			StatBarHeight = 8,
			DescriptionTextSize = 13,
			ActionsWidth = 206,
			ActionsHeight = 48,
			ActionGap = 6, -- entre o botão de bloqueio e o de compra
			ActionTextSize = 16,
			SharedActionTextSize = 14, -- máximo quando os dois botões dividem a linha
			EquipText = "EQUIP",
			EquippedText = "\u{2714} EQUIPPED",
			ReachText = "REACH LV {level}",
			PackText = "IN PACK",
			BuyText = "BUY R$ {price}",
		}),
	}),
}

return table.freeze(LoadoutConfig)
