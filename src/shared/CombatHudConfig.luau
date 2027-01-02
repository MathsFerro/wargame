--!strict
-- Valores do pente, da barra de recarga e dos efeitos de eliminação, no centro da tela.

local ScoreConfig = require(script.Parent.ScoreConfig)

local CombatHudConfig = {
	-- Tracinhos da mira
	Crosshair = table.freeze({
		Color = Color3.new(1, 1, 1),
		EnemyColor = Color3.fromRGB(255, 75, 65), -- com um inimigo na mira
	}),
	-- Barra vertical do pente à direita da mira
	AmmoBar = table.freeze({
		OffsetX = 36, -- do centro da tela até a borda esquerda, em pixels
		Width = 4,
		Height = 36,
		ShowFraction = 0.4, -- só aparece com esta fração do pente ou menos
		LowFraction = 0.2, -- vermelho com esta fração ou menos; acima dela, amarelo
		MediumColor = Color3.fromRGB(255, 205, 60),
		LowColor = Color3.fromRGB(255, 75, 65),
		Transparency = 0.15,
		TrackColor = Color3.fromRGB(50, 50, 55),
		TrackTransparency = 0.4,
		OutlineTransparency = 0.3,
	}),
	ReloadBar = table.freeze({
		Width = 32, -- em pixels
		Height = 4,
		OffsetY = 22, -- do centro da tela até o topo da barra, abaixo da mira
		TrackColor = Color3.fromRGB(50, 50, 55),
		TrackTransparency = 0.3,
		ProgressColor = Color3.fromRGB(255, 190, 50),
	}),
	-- Tela de luneta: um visor redondo no centro, com o resto da tela coberto
	Scope = table.freeze({
		DisplayOrder = -3, -- abaixo do HUD, dos efeitos de tela e da fumaça
		-- Cinza bem escuro, e não preto, para os botões de toque se destacarem por cima
		MaskColor = Color3.fromRGB(22, 24, 30),
		MaskThickness = 3000, -- cobre o resto da tela
		LensDiameter = 0.92, -- em fração da altura da tela
		ReticleColor = Color3.new(0, 0, 0),
		LineThickness = 2, -- em pixels
		PostThickness = 6, -- as pontas grossas do retículo
		PostLength = 0.28, -- fração do visor que cada ponta grossa ocupa, a partir da borda
		DotSize = 4,
		DotColor = Color3.fromRGB(255, 45, 45),
		-- Retículo da VSS. Medidas em fração do visor, a partir do centro, com o Y para baixo
		Pso1 = table.freeze({
			LineThickness = 0.007,
			-- A seta do centro, com a cor do ponto acima
			CenterThickness = 0.011,
			CenterArmLength = 0.055,
			LowerArrows = { 0.075, 0.13, 0.185 }, -- altura da ponta de cada uma
			LowerArmLength = 0.045,
			Post = { Top = 0.225, Bottom = 0.4 }, -- linha abaixo das setas
			SideScale = {
				TickCount = 10, -- de cada lado
				TickSpacing = 0.033,
				TickHeight = 0.022,
				LongTickEvery = 5,
				LongTickHeight = 0.036,
				BarStart = 0.385,
				BarEnd = 0.5,
				BarThickness = 0.012,
			},
			Rangefinder = {
				BaseStart = Vector2.new(-0.36, 0.32),
				BaseEnd = Vector2.new(-0.06, 0.32),
				Curve = {
					Vector2.new(-0.36, 0.29),
					Vector2.new(-0.26, 0.28),
					Vector2.new(-0.19, 0.26),
					Vector2.new(-0.12, 0.215),
					Vector2.new(-0.07, 0.15),
				},
			},
		}),
	}),
	EliminationStreak = table.freeze({
		Window = 4, -- segundos sem eliminar até a sequência sumir
		ExitDuration = 0.2,
	}),
	KillIcon = table.freeze({
		OffsetY = 80, -- abaixo do centro da tela, abaixo da barra de recarga
		Spacing = 34, -- distância entre os centros de duas caveiras
		MergeAbove = 3, -- passando disso, viram uma só com o contador (x4, x5...)
		CounterGap = 2, -- entre a caveira e o contador
		CounterWidth = 34,
		CounterTextSize = 18,
		StartScale = 2.2,
		StartRotation = -25, -- em graus, desfeita ao assentar
		Image = "rbxassetid://92250776853682",
		Size = 28, -- lado da caveira, em pixels
		Color = Color3.new(1, 1, 1),
		-- Contorno: cópias da imagem por baixo, deslocadas em volta
		OutlineColor = Color3.fromRGB(230, 30, 30),
		OutlineThickness = 1.3,
		Spring = table.freeze({
			Frequency = 7,
			DampingRatio = 0.7,
		}),
	}),
	-- Só visual: o sistema de moedas ainda não existe
	CoinReward = table.freeze({
		-- Os mesmos valores dos pontos do Scoreboard; com um 2x XP valendo, a tela os mostra em dobro
		PerElimination = ScoreConfig.Points.Kill,
		PerHeadshot = ScoreConfig.Points.HeadshotBonus, -- bônus somado ao da eliminação
		Offset = Vector2.new(74, -28), -- do centro da tela até o canto inferior esquerdo do total
		TextSize = 26,
		Color = Color3.fromRGB(255, 205, 60),
		OutlineColor = Color3.new(0, 0, 0),
		OutlineThickness = 2,
		StartScale = 2,
		BumpScale = 1.6, -- tamanho do total a cada nova eliminação
		PopSpring = table.freeze({
			Frequency = 6,
			DampingRatio = 0.5,
		}),
		CountSpring = table.freeze({
			Frequency = 3,
			DampingRatio = 1,
		}),
	}),
	-- Tempo que falta para a sequência sumir, na cor do total
	ExpiryBar = table.freeze({
		GapBelowTotal = 4, -- em pixels
		Width = 90,
		Height = 4,
		TrackColor = Color3.fromRGB(50, 50, 55),
		TrackTransparency = 0.4,
	}),
	-- Linhas do que rendeu o total, abaixo da barra de tempo
	RewardList = table.freeze({
		GapBelowTotal = 14, -- em pixels
		NameColor = Color3.fromRGB(235, 235, 235),
		HeadshotColor = Color3.fromRGB(255, 120, 105),
		FadeDuration = 0.5, -- segundos finais em que a linha esmaece
		LineHeight = 22,
		TextSize = 15,
		Color = Color3.new(1, 1, 1),
		OutlineThickness = 2,
		MaxLines = 5, -- passando disso, a mais antiga sai
		-- XP de apoio das caixas e de tempo jogado: uma linha por origem, somando só o mesmo tipo
		SupportText = "+%d %s",
		SupportNames = table.freeze({
			Heal = "Heal",
			Shield = "Shield",
			TimePlayed = "Time Played",
		}),
	}),
	-- Impacto na tela: anel que se abre da mira e brilho nas bordas
	KillImpact = table.freeze({
		Color = Color3.fromRGB(255, 225, 150),
		RingStartSize = 30,
		RingEndSize = 170,
		RingThickness = 4,
		EdgeSize = 0.16, -- fração da tela coberta a partir de cada borda
		EdgeTransparency = 0.55, -- na borda, no instante do impacto
		Spring = table.freeze({
			Frequency = 2,
			DampingRatio = 1,
		}),
	}),
}

return table.freeze(CombatHudConfig)
