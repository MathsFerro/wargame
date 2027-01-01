--!strict
-- A nuvem da granada de fumaça: o server decide onde, quando e por quanto tempo; o client desenha
-- as bolas e cobre a visão. Distâncias em studs e tempos em segundos.

-- Gomos espalhados em volta do centro. Radius e Extent (até onde o gomo chega) são frações do
-- Radius da nuvem
export type Layer = {
	Count: number,
	LowestHeight: number, -- direção mais baixa, de -1 a 1; o que fica sob o chão não aparece
	Radius: NumberRange,
	Extent: NumberRange,
	Spin: number, -- radianos por segundo, no máximo
}

-- Do escuro ao claro, na cor do time puxada para o cinza
export type Tones = { Color3 }

-- Uma textura de fumaça sobre o gomo. Scale e Lift são frações do tamanho do conjunto
export type SpriteLayer = {
	Scale: number,
	Rotation: number, -- graus
	Lift: number, -- quanto sobe
	Lighten: number, -- de 0 a 1, do tom do gomo para o branco
	Transparency: number,
}

local SmokeConfig = {
	Radius = 17.9,
	Duration = 30,
	MaxClouds = 12, -- no servidor; ao passar, sai a mais antiga
	GrowDuration = 0.8, -- ao abrir
	DissipateDuration = 2.5, -- no fim, dentro do Duration

	-- Objetos que o server replica, um por nuvem, e os atributos deles
	FolderName = "SmokeClouds", -- em ReplicatedStorage
	PositionAttribute = "Position",
	TeamAttribute = "Team", -- nome do time do arremesso
	EndsAtAttribute = "EndsAt", -- no relógio do server (GetServerTimeNow)

	-- Pelo nome do time
	Colors = table.freeze({
		Blue = table.freeze({
			Color3.fromRGB(90, 115, 160),
			Color3.fromRGB(145, 172, 215),
			Color3.fromRGB(205, 220, 242),
		}),
		Red = table.freeze({
			Color3.fromRGB(165, 90, 88),
			Color3.fromRGB(210, 140, 136),
			Color3.fromRGB(245, 212, 208),
		}),
	}) :: { [string]: Tones },
	DefaultColors = table.freeze({
		Color3.fromRGB(105, 105, 108),
		Color3.fromRGB(160, 160, 163),
		Color3.fromRGB(220, 220, 224),
	}) :: Tones,

	-- O desenho de cada gomo: texturas de fumaça em volta da bola opaca
	Sprite = table.freeze({
		Texture = "rbxasset://textures/particles/smoke_main.dds", -- já vem no Roblox
		BallScale = 0.8, -- bola opaca, como fração do raio do gomo
		Scale = 3.8, -- conjunto de texturas, como múltiplo do raio
		Depth = 1.2, -- quanto ele fica à frente do centro, em raios
		MaxDepthShare = 0.6, -- da distância até a câmera, para não passar dela
		RotationStep = 137, -- graus de um gomo para o outro
		TurnSpeed = 12, -- graus por segundo da camada de cima
		FadeStart = 0.6, -- fração do desfazer em que começa a ficar transparente
		-- Altura, em raios da nuvem, do tom mais escuro e a faixa até o mais claro
		ShadeBottom = -0.25,
		ShadeHeight = 0.9,
		Layers = table.freeze({
			table.freeze({
				Scale = 1,
				Rotation = 0,
				Lift = 0,
				Lighten = 0,
				Transparency = 0,
			}),
			table.freeze({
				Scale = 0.82,
				Rotation = 90,
				Lift = 0,
				Lighten = 0,
				Transparency = 0,
			}),
			table.freeze({
				Scale = 0.72,
				Rotation = 200,
				Lift = 0.04,
				Lighten = 0.45,
				Transparency = 0,
			}),
		}) :: { SpriteLayer },
		-- Os fiapos da borda, sem bola
		WispLayers = table.freeze({
			table.freeze({
				Scale = 1,
				Rotation = 45,
				Lift = 0,
				Lighten = 0.2,
				Transparency = 0.35,
			}),
		}) :: { SpriteLayer },
	}),

	-- Um miolo opaco, gomos opacos irregulares em volta e fiapos na borda
	Shape = table.freeze({
		CoreRadius = 0.72, -- fração do Radius
		CoreFadeStart = 0.35, -- fração do desfazer em que o miolo começa a encolher
		Lumps = table.freeze({
			Count = 16,
			LowestHeight = -0.1,
			Radius = NumberRange.new(0.29, 0.45),
			Extent = NumberRange.new(0.86, 1.02),
			Spin = 0.2,
		}) :: Layer,
		Wisps = table.freeze({
			Count = 8,
			LowestHeight = 0.05,
			Radius = NumberRange.new(0.22, 0.32),
			Extent = NumberRange.new(1.04, 1.16),
			Spin = 0.3,
		}) :: Layer,
		BobHeight = 0.35, -- studs que os gomos sobem e descem
		BobSpeed = 0.9, -- radianos por segundo
		RiseHeight = 2.5, -- studs que os gomos sobem ao se desfazer
		MaxFadeDelay = 0.5, -- fração do desfazer que o último gomo espera para começar
	}),

	-- Cobertura da tela com a câmera dentro da nuvem
	Overlay = table.freeze({
		Transparency = 0.05,
		-- Folga além da borda para cobrir, e a maior para descobrir, para a tela não piscar
		EnterMargin = 0.75,
		ExitMargin = 1.5,
		DisplayOrder = -2, -- abaixo do HUD e dos efeitos de tela
	}),
}

return table.freeze(SmokeConfig)
