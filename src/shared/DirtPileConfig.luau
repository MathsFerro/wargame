--!strict
-- Pilha de terra da base: marcador, aparência, terra por golpe e reação. Distâncias em studs.

local BlockConfig = require(script.Parent.BlockConfig)
local SettingsConfig = require(script.Parent.SettingsConfig)

export type Piece = {
	Size: Vector3,
	Offset: CFrame, -- do centro da face de baixo da pilha até o centro da peça
}

local PIECES: { Piece } = {
	table.freeze({ Size = Vector3.new(7.5, 1.5, 7.5), Offset = CFrame.new(0, 0.75, 0) }),
	table.freeze({
		Size = Vector3.new(5.5, 1.25, 5.5),
		Offset = CFrame.new(0, 2.125, 0) * CFrame.Angles(0, math.rad(20), 0),
	}),
	table.freeze({
		Size = Vector3.new(3.25, 1, 3.25),
		Offset = CFrame.new(0, 3.25, 0) * CFrame.Angles(0, math.rad(45), 0),
	}),
}

local DirtPileConfig = {
	-- Marcador montado no Studio, um por base, com o atributo do time ("Blue" ou "Red")
	MarkerTag = "DirtPileMarker",
	TeamAttribute = "Team",

	Tag = "DirtPile", -- nas peças; sem a tag de bloco destrutível, a pilha não quebra
	BaseAttribute = "BaseCFrame", -- no modelo: de onde a reação encolhe as peças
	ModelName = "DirtPile",
	DirtPerHit = 1,

	-- Visual provisório
	Pieces = table.freeze(PIECES),
	Color = BlockConfig.Mound.Color,
	Material = BlockConfig.Mound.Material,

	-- Ícone de pá sobre a pilha do próprio time. Tamanho fixo na tela, em pixels, a qualquer
	-- distância; escondido por paredes e blocos
	Icon = table.freeze({
		Size = 96,
		IconScale = 0.75, -- da miniatura em relação ao espaço dela
		Height = 4.25, -- da base da pilha até a borda de baixo do texto
		MaxDistance = 100, -- da câmera; mais longe que isso o ícone some
		Width = 160,
		Text = "Dig Here",
		TextHeight = 32,
		Font = SettingsConfig.Menu.Font,
		TextColor = Color3.fromRGB(255, 255, 255),
		StrokeColor = SettingsConfig.Menu.BorderColor,
		StrokeThickness = 1.5,
	}),

	-- Volume em volta do ponto golpeado em que os pedacinhos nascem
	DebrisSourceSize = Vector3.new(1.875, 1.875, 1.875),
	DebrisMaxDistance = 100, -- da câmera; mais longe que isso não nascem

	-- A mola vai de 0 (pilha original) a 1 (encolhida). Só o client de quem bate a usa
	HitSpring = table.freeze({
		Frequency = 4,
		DampingRatio = 0.4,
		Impulse = 22,
		Shrink = 0.2, -- quanto a pilha encolhe com a mola em 1
		MinScale = 0.82,
		MaxScale = 1.06,
	}),
}

return table.freeze(DirtPileConfig)
