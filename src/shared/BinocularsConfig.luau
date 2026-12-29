--!strict
-- Binóculo: marcação de inimigos, recompensa, zoom e o que aparece na tela. Tempos em segundos,
-- distâncias em studs e medidas de tela em pixels.

local BinocularsConfig = {
	FillDuration = 1, -- segurando o botão até a marcação
	ResetDuration = 0.15, -- da barra cheia à vazia ao soltar, só visual
	MaxTargets = 2, -- inimigos marcados de uma vez
	TargetAngle = math.rad(6), -- folga entre o centro da mira e o corpo do inimigo
	Range = 900, -- cobre o mapa de ponta a ponta
	MarkDuration = 5,
	-- Pontos no placar; viram XP pela regra do ProgressionConfig
	Points = 15,
	RewardCooldown = 60, -- até a mesma dupla pontuar de novo
	AimSendInterval = 0.1, -- entre os envios da direção da mira
	FieldOfView = 20, -- com o zoom
	ZoomSpring = table.freeze({ Frequency = 3.5, DampingRatio = 1 }), -- rapidez do zoom

	-- "Zoom" do toque, no lugar do "Aim", a partir do canto inferior direito no tablet
	ZoomButton = table.freeze({ Size = 60, Position = UDim2.new(1, -206, 1, -76) }),

	Server = table.freeze({
		AimTimeout = 0.3, -- direção mais velha que isto não marca ninguém
		ReleaseTolerance = 0.1, -- o que pode faltar ao soltar, pela variação da rede
		DirectionTolerance = 0.01, -- desvio aceito no tamanho do vetor unitário
		HoldBurst = 5, -- apertos aceitos de uma vez
		HoldsPerSecond = 5,
		AimBurst = 5,
		AimsPerSecond = 15,
	}),

	-- Barra de progresso, centralizada abaixo da mira
	Bar = table.freeze({
		OffsetY = 30, -- do centro da tela até o topo
		Width = 80,
		Height = 8,
		Color = Color3.new(1, 1, 1),
		TrackColor = Color3.fromRGB(50, 50, 55),
		TrackTransparency = 0.3,
		OutlineColor = Color3.new(0, 0, 0),
		OutlineThickness = 1,
	}),

	-- Losango sobre o inimigo marcado: um pouco maior que o dos aliados (TeamConfig.AllyMarker)
	Marker = table.freeze({
		Side = 10,
		BoxSize = 20,
		StrokeColor = Color3.fromRGB(20, 20, 20),
		StrokeThickness = 1.5,
		Height = 1.8,
		MaxDistance = 900,
	}),

	-- Moldura do zoom, desenhada por código
	Frame = table.freeze({
		Color = Color3.new(0, 0, 0),
		LensSize = Vector2.new(1.1, 0.75), -- em fração da altura da tela
		StartScale = 2.4, -- de quanto a moldura parte ao aproximar
		MaskThickness = 2000, -- cobre o resto da tela
	}),
}

return table.freeze(BinocularsConfig)
