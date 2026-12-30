--!strict
-- XP e nível: ganho, curva, os atributos do Player onde o server os publica e o visual do
-- widget. Medidas em pixels e tempos em segundos.

local ProgressionConfig = {
	XpPerPoint = 1, -- XP por ponto da partida
	DoDummiesGiveXp = true, -- eliminar boneco de teste dá a XP de uma kill, sem pontos no placar

	-- XP do dono de uma caixa quando ela ajuda um aliado, sem pontos no placar. Ajudar a si
	-- mesmo não dá XP
	SupportXp = table.freeze({
		Heal = 1, -- a cada cura que devolve vida a um aliado
		Shield = 5, -- a cada escudo que um aliado pega
	}),

	-- XP para passar de um nível ao próximo. Só a XP total é salva: mudar a curva muda o nível
	-- de quem já joga. Sem nível máximo
	Curve = table.freeze({
		FirstLevel = 500, -- do nível 1 para o 2
		IncreasePerLevel = 250, -- a mais em cada nível seguinte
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
		TitleHeight = 30,
		TitleTextSize = 28,
		TitleColor = Color3.fromRGB(255, 200, 40),
		OutlineColor = Color3.new(0, 0, 0),
		UnlockedHeight = 16,
		UnlockedTextSize = 14,
		CardSize = Vector2.new(80, 60),
		CardTransparency = 0.75, -- do fundo
		CardSpacing = 6,
		IconSize = 58, -- invade a faixa do nome, onde a miniatura é vazia
		IconTop = -6,
		NameTextSize = 14,
		NameHeight = 18,
	}),

	-- No estilo de docs/refs/ui/Level
	Widget = table.freeze({
		Duration = 7, -- na tela depois do último ganho
		XpText = "{current} / {needed} XP",

		Width = 420,
		Height = 44,
		Margin = 8, -- até o canto superior direito, a mesma do killfeed
		ReservedHeight = 50, -- quanto o killfeed desce para o widget caber acima
		TextWidth = 150,
		Spacing = 8, -- entre o texto e a barra
		BarHeight = 22,
		OutlineThickness = 2,
		MaxTextSize = 22,

		TextColor = Color3.new(1, 1, 1),
		OutlineColor = Color3.new(0, 0, 0),
		TrackColor = Color3.fromRGB(20, 20, 22),
		FillColor = Color3.fromRGB(255, 200, 40),
		DiamondColor = Color3.fromRGB(35, 37, 42),
		DiamondBorderColor = Color3.fromRGB(200, 205, 212),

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
			-- Quanto cada camada passa da anterior, em cada lado. O total (Layers vezes isto) não pode
			-- passar de ReservedHeight - Height, para o brilho não encostar no killfeed
			LayerSize = 1,
			Transparency = 0.6, -- de cada camada, no auge
			Spring = table.freeze({ Frequency = 0.5, DampingRatio = 1 }), -- como o brilho some
		}),
	}),
}

return table.freeze(ProgressionConfig)
