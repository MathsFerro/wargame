--!strict
-- Armas que ficam no chão quando um personagem morre: tempo, teto, queda, pisca e o prompt para
-- pegar. Distâncias em studs e tempos em segundos.

local DroppedWeaponConfig = {
	Tag = "DroppedWeapon",
	FolderName = "DroppedWeapons",
	WeaponAttribute = "WeaponId",
	ExpiresAtAttribute = "ExpiresAt", -- no relógio do server (GetServerTimeNow)
	PositionAttribute = "Position", -- onde assentou; muda quando ela cai de um apoio
	SerialAttribute = "Serial", -- muda a cada arma, porque o objeto é reaproveitado
	FallHeightAttribute = "FallHeight", -- altura do mundo de onde ela saiu nesta queda
	FallStartedAtAttribute = "FallStartedAt", -- no relógio do server

	Lifetime = 20,
	MaxDrops = 40, -- ao passar, a mais antiga some
	MaxBotDrops = 15, -- das que bots largaram ao morrer, dentro do total

	MarkerSize = Vector3.new(1, 0.2, 1), -- o objeto invisível que representa a arma
	Footprint = Vector3.new(1, 0.1, 1), -- base varrida para baixo até o apoio
	ResettleLift = 0.6, -- de que altura ela volta a cair quando perde o apoio
	MaxFallDistance = 500, -- sem apoio até aqui, a arma caiu do mapa

	ClientPoolSize = 2, -- modelos pré-aquecidos de cada arma primária
	ClientPromptPoolSize = 12, -- prompts pré-aquecidos
	-- Peças que o modelo no chão dispensa, pelo começo do nome: o anel da red dot do rifle e o
	-- que flutuaria sem ele
	OmittedPartPrefixes = table.freeze({ "SightRing", "RedDot", "SightTopKnob", "SightSideKnob" }),

	-- Queda, só visual
	Fall = table.freeze({
		Duration = 0.12,
		StartHeight = 1, -- acima do apoio, de onde sai a arma largada
		MaxAge = 0.8, -- mais velha que isto, já aparece parada; cobre o atraso da rede
	}),

	-- Pisca antes de sumir
	Blink = table.freeze({
		Duration = 5,
		MaxTransparency = 0.5,
		Frequency = 2, -- em Hz
	}),

	Prompt = table.freeze({
		Name = "DroppedWeaponPrompt",
		KeyCode = Enum.KeyCode.E,
		HoldDuration = 0.4,
		MaxDistance = 5,
		-- Acima do chão, onde o prompt aparece e a visão é conferida. O Roblox só mostra um prompt
		-- que esteja na tela, e rente ao chão ele ficaria abaixo dela em 1ª pessoa
		Height = 1.7,

		-- Visual próprio, em pixels
		Size = 48,
		BadgeSize = 16,
		BadgeTextSize = 11,
		CornerRadius = 8,
		BackgroundColor = Color3.fromRGB(12, 12, 16),
		BackgroundTransparency = 0.45,
		BorderColor = Color3.fromRGB(255, 255, 255),
		BorderTransparency = 0.7,
		FillColor = Color3.fromRGB(255, 255, 255), -- enche enquanto se segura
		FillTransparency = 0.65,
		BadgeColor = Color3.fromRGB(30, 30, 36),
		SwapSymbol = "⇄", -- símbolo de trocar, sobre a miniatura da arma
		SwapTextSize = 34,
		SwapStrokeThickness = 2,
		TextColor = Color3.fromRGB(255, 255, 255),
		-- Nome da arma, abaixo do prompt e mais largo que ele
		NameGap = 2,
		NameWidth = 120,
		NameHeight = 18,
		NameTextSize = 14,
		NameStrokeThickness = 2,
	}),

	Server = table.freeze({
		DistanceTolerance = 4, -- o personagem no server fica atrás do visto pelo client
		MinRequestInterval = 0.15,
	}),
}

return table.freeze(DroppedWeaponConfig)
