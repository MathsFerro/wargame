--!strict
-- Regeneração de vida e barras de vida e escudo no HUD. Tempos em segundos e medidas em pixels.

local MARGIN = 12

local HealthConfig = {
	Regeneration = table.freeze({
		Delay = 10, -- sem tomar dano até a vida começar a voltar
		Amount = 1, -- de vida a cada intervalo
		Interval = 1,
	}),
	-- Sempre no canto inferior esquerdo, junto da terra
	Hud = table.freeze({
		LeftMargin = MARGIN,
		BottomOffset = MARGIN,
		-- Tamanho da vida, do escudo e da terra em tela de celular, além do fator do HUD
		PhoneScale = 0.7,
		-- Encolhem mais para caber ao lado da barra de itens, até este tamanho
		MinScale = 0.45,
		ObstacleGap = 8, -- folga mínima até a barra de itens
		LowFraction = 0.3, -- vermelho com esta fração da vida ou menos

		BarWidth = 201, -- menos os vãos, divide exato entre os blocos do escudo
		HealthBarHeight = 14,
		ShieldBarHeight = 11,
		BarGap = 3, -- entre o escudo, em cima, e a vida
		BarPadding = 2, -- do bloco até o trilho
		-- Pulso das barrinhas do escudo a cada escudo recebido
		ShieldGain = table.freeze({
			Scale = 1.35, -- tamanho no instante do ganho
			Spring = table.freeze({ Frequency = 4, DampingRatio = 0.45 }),
		}),
		HealthColor = Color3.fromRGB(86, 206, 72),
		LowHealthColor = Color3.fromRGB(240, 76, 76),
	}),
	-- Absorve tiro e pá antes da vida. Ninguém nasce com ele, e ele não se recupera sozinho
	Shield = table.freeze({
		MaxPoints = 50,
		CharacterAttribute = "Shield", -- no Model do personagem
		Segments = 3,
		Color = Color3.fromRGB(68, 160, 244),
	}),
}

return table.freeze(HealthConfig)
