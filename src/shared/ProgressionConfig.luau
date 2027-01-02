--!strict
-- XP e nível: ganho, curva, os atributos do Player onde o server os publica e o visual do
-- widget. Medidas em pixels e tempos em segundos.

local ProgressionConfig = {
	XpPerPoint = 1, -- XP por ponto da partida
	BotXpScale = 0.5, -- fração da XP nas ações contra bots, arredondada para baixo a cada uma
	WeaponXpPerPoint = 1, -- XP da arma de fogo por ponto da kill feita com ela
	DoDummiesGiveXp = true, -- eliminar boneco de teste dá a XP de uma kill, sem pontos no placar

	-- XP do dono de uma caixa quando ela ajuda um aliado, sem pontos no placar. Ajudar a si
	-- mesmo não dá XP
	SupportXp = table.freeze({
		Heal = 1, -- a cada cura que devolve vida a um aliado
		Shield = 5, -- a cada escudo que um aliado pega
	}),

	-- XP de quem está em um time no fim da partida, sem pontos no placar
	MatchXp = table.freeze({
		Wins = 200,
		Losses = 50,
		Draws = 50,
	}),

	EnemyConstructionXp = 5, -- por construção inimiga destruída, sem pontos no placar

	-- XP por tempo na partida, sem pontos no placar. Só paga o intervalo em que o jogador agiu ou
	-- andou a distância mínima
	PlayTime = table.freeze({
		Xp = 10,
		Interval = 120, -- segundos de partida
		MinDistance = 40, -- studs andados no intervalo, na horizontal
		SampleInterval = 1, -- segundos entre as medidas
	}),

	-- XP para passar de um nível ao próximo. Só a XP total é salva: mudar a curva muda o nível
	-- de quem já joga. Sem nível máximo
	Curve = table.freeze({
		FirstLevel = 500, -- do nível 1 para o 2
		IncreasePerLevel = 300, -- a mais em cada nível seguinte
	}),

	Attributes = table.freeze({
		Xp = "ProgressXp", -- XP total
		Level = "ProgressLevel",
	}),

	ChatPrefix = "[{level}] ",

	-- Aviso no centro da tela, com um cartão por item liberado
	LevelUp = table.freeze({
		Text = "LEVEL UP! {level}",
		UnlockedText = "UNLOCKED",
		Duration = 3.5,
		SoundName = "LevelUpSound", -- em ReplicatedStorage.Sounds, montado no Studio

		-- As medidas abaixo valem na altura de referência; em telas maiores, o aviso cresce junto
		ReferenceHeight = 430,
		MaxScale = 2.4,
		BottomScale = 0.38, -- onde o aviso termina, em fração da altura da tela
		MinTop = 56, -- em tela baixa, o topo não sobe sobre o widget de XP
		DeathButtonsGap = 2, -- abaixo dos botões da tela de morte, quando iria cobri-los
		TitleHeight = 30,
		TitleTextSize = 28,
		TitleColor = Color3.fromRGB(255, 200, 40),
		OutlineColor = Color3.new(0, 0, 0),
		UnlockedHeight = 18,
		UnlockedTextSize = 16,
		CardSize = Vector2.new(80, 60),
		CardTransparency = 0.75, -- do fundo
		CardSpacing = 6,
		IconSize = 58, -- invade a faixa do nome, onde a miniatura é vazia
		IconTop = -6,
		NameTextSize = 12,
		NameHeight = 18,

		-- Com o resultado da partida na tela: uma linha só, na faixa livre abaixo da janela, com os
		-- cartões ao lado do texto
		BelowResult = table.freeze({
			TextWidth = 220, -- cabe "LEVEL UP! 100"
			Gap = 12, -- entre o texto e os cartões
			Padding = 4, -- entre o conteúdo e a borda do painel
			Margin = 4, -- até a janela e a borda da tela, em pixels da tela
		}),
	}),

	-- Nos mesmos blocos do placar (UiConfig.HudBox): barra com a XP dentro e o nível
	Widget = table.freeze({
		Duration = 7, -- na tela depois do último ganho
		XpText = "{current} / {needed} XP",

		-- Estreito para caber ao lado do placar em 667 px de largura
		Width = 220,
		Margin = 8, -- até o lado direito da tela, a mesma do killfeed
		ReservedHeight = 38, -- quanto o killfeed desce para o widget caber acima
		BarPadding = 4, -- de cada lado da barra, dentro do bloco
		BarHeight = 22,
		TextSize = 16,
		TextStrokeTransparency = 0.1, -- o texto fica sobre o amarelo da barra

		-- A prévia do ganho aparece na hora, e o preenchimento avança até ela depois da pausa.
		-- DampingRatio 1 para ele não passar do ponto
		Bar = table.freeze({
			PreviewTransparency = 0.55,
			FillDelay = 0.6,
			FillSpring = table.freeze({ Frequency = 0.7, DampingRatio = 1 }),
			-- Fração a partir da qual a barra conta como cheia na subida de nível
			FullFraction = 0.995,
		}),

		-- Brilho em volta do widget ao subir de nível: camadas cada vez maiores e mais fracas
		Glow = table.freeze({
			Color = Color3.fromRGB(255, 215, 80),
			Layers = 3,
			-- Quanto cada camada passa da anterior, em cada lado dos blocos. O total (Layers vezes isto) não
			-- pode passar de ReservedHeight - HudBox.Height, para o brilho não encostar no killfeed
			LayerSize = 1,
			Transparency = 0.6, -- de cada camada, no auge
			Spring = table.freeze({ Frequency = 0.5, DampingRatio = 1 }), -- como o brilho some
		}),
	}),
}

return table.freeze(ProgressionConfig)
