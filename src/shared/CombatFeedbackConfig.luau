--!strict
-- Valores do aviso de acerto e de dano: marcador, número, vinheta e arco.
-- Pixels na tela, distâncias em studs, tempos em segundos e ângulos em graus.

local CombatFeedbackConfig = {
	-- Cores de um acerto, comuns ao marcador e ao número. A eliminação vence a cabeça
	HitColors = table.freeze({
		Body = Color3.new(1, 1, 1),
		Headshot = Color3.fromRGB(255, 210, 60),
		Elimination = Color3.fromRGB(255, 60, 60),
		-- Acerto no escudo, no marcador e no número
		Shield = Color3.fromRGB(70, 170, 255),
		Outline = Color3.new(0, 0, 0),
	}),
	Marker = table.freeze({
		LineSize = Vector2.new(9, 2), -- comprimento e espessura de cada traço
		HeadshotLineSize = Vector2.new(13, 4),
	}),
	DamageNumber = table.freeze({
		TextSize = 22,
		HeadshotTextSize = 28,
		OutlineThickness = 2,
		HeightAboveHead = 2, -- do centro da cabeça até o ponto em que o número se prende
		PixelLift = 40, -- acima desse ponto, para não cobrir o texto dos bonecos
		IdleDuration = 2, -- sem novo acerto até cair
		DeathHoldDuration = 0.3, -- parado no lugar da morte até cair
		FallDuration = 0.35,
		FallDistance = 80, -- em pixels
		FallDrift = 24, -- para o lado, em pixels
		FallRotation = 540,
		PopScale = 1.5, -- tamanho no instante de cada acerto
		PopSpring = table.freeze({ Frequency = 6, DampingRatio = 0.6 }),
		BillboardSize = Vector2.new(160, 260), -- precisa conter o número e a queda
		MaxActive = 20,
		VisibilityInterval = 0.1, -- entre duas conferências da linha de visão de cada número
	}),
	-- Ícone sobre o número de dano, desenhado em faixas
	ShieldBadge = table.freeze({
		Size = Vector2.new(24, 28),
		RowHeight = 2,
		ShoulderFraction = 0.4, -- parte de cima, de lados retos; abaixo afina até a ponta
		OutlineThickness = 2,
		Gap = 4, -- do topo do número até a base do ícone
		Color = Color3.fromRGB(70, 170, 255),
		OutlineColor = Color3.fromRGB(12, 40, 80),
		PulseScale = 1.3, -- tamanho no instante de cada acerto
		PulseSpring = table.freeze({ Frequency = 5, DampingRatio = 0.5 }),
		CrackWidth = 3, -- vão entre as metades do escudo quebrado
		CrackZigzag = 3, -- quanto a rachadura vai para cada lado
		CrackRows = 3, -- faixas até a rachadura mudar de lado
		CrackDrop = 3, -- a metade direita desce
		BrokenDuration = 0.45,
		BrokenSplitStart = 0.2, -- fração da duração em que as metades se soltam
		BrokenFadeStart = 0.5, -- fração da duração em que começa a sumir
		-- Quanto cada metade do escudo quebrado anda até sumir
		BrokenDrift = 18, -- para o seu lado
		BrokenFall = 26, -- para baixo
		BrokenRotation = 60,
	}),
	Vignette = table.freeze({
		Color = Color3.fromRGB(230, 30, 30),
		EdgeSize = 0.18, -- fração da tela coberta a partir de cada borda
		EdgeTransparency = 0.25, -- na borda, com a força máxima
		FullDamage = 35, -- daqui em diante, força máxima
		MinStrength = 0.4,
		Spring = table.freeze({ Frequency = 1.5, DampingRatio = 1 }),
	}),
	DirectionArc = table.freeze({
		Color = Color3.fromRGB(235, 40, 40),
		Radius = 72, -- do centro da tela até o arco, em pixels
		Span = 50, -- abertura do arco
		Segments = 7,
		Thickness = 6,
		Transparency = 0.2,
		Duration = 1,
		FadeDuration = 0.3, -- trecho final da duração
		MaxActive = 8,
	}),
}

return table.freeze(CombatFeedbackConfig)
