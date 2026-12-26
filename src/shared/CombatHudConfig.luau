--!strict
-- Valores do pente, da barra de recarga e dos efeitos de eliminação, no centro da tela.

local CombatHudConfig = {
	-- Coluna de balas à direita da mira
	AmmoBar = table.freeze({
		OffsetX = 52, -- do centro da tela até a borda esquerda, em pixels
		CaseLength = 6,
		TipGap = 1,
		TipLength = 2,
		BulletHeight = 1,
		Spacing = 1,
		FullColor = Color3.fromRGB(125, 225, 110),
		MediumColor = Color3.fromRGB(255, 205, 60),
		LowColor = Color3.fromRGB(255, 75, 65),
		MediumFraction = 0.5, -- amarelo com esta fração do pente ou menos
		LowFraction = 0.2, -- vermelho com esta fração ou menos
		Transparency = 0.35,
		SpentColor = Color3.fromRGB(50, 50, 55),
		SpentTransparency = 0.75,
		HoldDuration = 2, -- segundos inteiro na tela depois do último tiro
		FadeDuration = 1, -- segundos para sumir
	}),
	ReloadBar = table.freeze({
		Width = 32, -- em pixels
		Height = 4,
		OffsetY = 22, -- do centro da tela até o topo da barra, abaixo da mira
		TrackColor = Color3.fromRGB(50, 50, 55),
		TrackTransparency = 0.3,
		ProgressColor = Color3.fromRGB(255, 190, 50),
	}),
	EliminationStreak = table.freeze({
		Window = 4, -- segundos sem eliminar até a sequência sumir
		ExitDuration = 0.2,
	}),
	KillIcon = table.freeze({
		OffsetY = 80, -- abaixo do centro da tela, abaixo da barra de recarga
		Spacing = 38, -- distância entre os centros de duas caveiras
		MaxSkulls = 10, -- para a fileira caber na tela do celular
		StartScale = 2.2,
		StartRotation = -25, -- em graus, desfeita ao assentar
		Color = Color3.new(1, 1, 1),
		DetailColor = Color3.fromRGB(190, 40, 40), -- olhos, nariz e dentes
		OutlineColor = Color3.new(0, 0, 0),
		OutlineThickness = 2,
		Spring = table.freeze({
			Frequency = 7,
			DampingRatio = 0.7,
		}),
	}),
	-- Só visual: o sistema de moedas ainda não existe
	CoinReward = table.freeze({
		PerElimination = 50,
		Offset = Vector2.new(70, -28), -- do centro da tela até o canto inferior esquerdo do total
		TextSize = 22,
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
