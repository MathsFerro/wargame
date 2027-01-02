--!strict
-- Captura a Bandeira: marcador, estados, prompt, captura, área protegida, visual e placar.
-- Distâncias em studs, tempos em segundos e medidas de tela em pixels.

local FlagConfig = {
	-- Marcador montado no Studio, um por base, com o atributo do time ("Blue" ou "Red")
	MarkerTag = "FlagMarker",

	Tag = "Flag", -- no modelo da bandeira
	TeamAttribute = "Team", -- no marcador e no modelo
	StateAttribute = "State",
	CarrierAttribute = "CarrierId", -- do jogador ou do bot
	HomeAttribute = "Home", -- chão da bandeira na base
	ReturnsAtAttribute = "ReturnsAt", -- no relógio do server (GetServerTimeNow)
	ScoreAttribute = "FlagCaptures", -- no Team

	States = table.freeze({ Base = "Base", Carried = "Carried", Dropped = "Dropped" }),

	-- Para pegar, cada time precisa de alguém. Desligado, só um jogador serve
	CountsBots = true,

	HoldDuration = 2,
	ReturnDelay = 60,

	Capture = table.freeze({
		HalfSize = 6, -- zona de 12 x 12 centrada na própria bandeira
		MaxHeight = 12, -- dos pés, acima do chão do marcador
	}),

	-- 3 x 3 sem construção: só a célula da bandeira da base, cujo marcador fica no centro dela
	ProtectedHalfSize = 1.5,

	Prompt = table.freeze({
		Name = "FlagPrompt",
		KeyCode = Enum.KeyCode.E,
		MaxDistance = 8,
		Height = 1.5, -- acima do chão da bandeira
		Priority = 1, -- à frente dos prompts de arma no chão e de Caixa de Shields
		TakeText = "Take Flag",
		ReturnText = "Return Flag",
		ObjectText = "{team} Flag",
	}),

	Server = table.freeze({
		DistanceTolerance = 4, -- o personagem no server fica atrás do visto pelo client
		ReleaseTolerance = 0.2, -- soltar até este tempo antes de completar ainda vale
		HoldBurst = 4, -- apertos seguidos aceitos
		HoldRefillPerSecond = 4,
		ResettleLift = 0.6, -- de que altura ela volta a cair quando perde o apoio
		MaxFallDistance = 500, -- sem apoio até aqui, volta à base
		Footprint = Vector3.new(1, 0.1, 1), -- base varrida para baixo até o apoio
	}),

	-- Cerca de metade da altura do boneco
	Visual = table.freeze({
		PoleSize = Vector3.new(0.15, 2.6, 0.15),
		PoleColor = Color3.fromRGB(70, 74, 84),
		ClothSize = Vector3.new(1.2, 0.8, 0.08),
		Material = Enum.Material.SmoothPlastic,
	}),

	-- Ícone de bandeira sobre o portador e a bandeira caída, através das paredes
	Marker = table.freeze({
		BoxSize = 18,
		PoleWidth = 2,
		ClothSize = Vector2.new(11, 8),
		StrokeColor = Color3.fromRGB(20, 20, 20),
		StrokeThickness = 1,
		PoleColor = Color3.fromRGB(245, 245, 245),
		CarrierHeight = 1.8, -- acima do centro da cabeça, como o losango dos aliados
		-- Em alturas do próprio ícone: põe a base do mastro acima do losango dos aliados
		CarrierOffset = 1.3,
		DroppedHeight = 2.8, -- acima do chão da bandeira
		DroppedOffset = 0.5,
	}),

	-- Chamada sobre a bandeira inimiga, na base ou caída
	StealCallout = table.freeze({
		Text = "STEAL",
		TextSize = 11,
		TextHeight = 14,
		Width = 48,
		CircleSize = 16,
		GlyphScale = 0.5, -- sobre o tamanho da bandeirinha do marcador
		GlyphColor = Color3.fromRGB(255, 255, 255),
		StrokeThickness = 1,
		HideDistance = 60, -- da câmera até a chamada; mais perto, a bandeira já está à vista
	}),

	Blink = table.freeze({
		Duration = 5, -- antes de voltar sozinha
		Frequency = 3, -- em Hz
	}),

	-- Placar: azul, cronômetro e vermelho, com a legenda embaixo
	Hud = table.freeze({
		DisplayOrder = 5, -- abaixo do killfeed (20) e do Scoreboard (25)
		TimerWidth = 90,
		Caption = "Capture the Flag · First to {limit} Wins",
		OwnBorderColor = Color3.new(1, 1, 1), -- contorno do número do próprio time
		OwnBorderThickness = 2,
		-- A tela cresce a partir desta altura, até o fator máximo
		ReferenceHeight = 375,
		MaxScale = 1.5,
	}),
}

return table.freeze(FlagConfig)
