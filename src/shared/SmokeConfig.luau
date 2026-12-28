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

local SmokeConfig = {
	Radius = 9,
	Duration = 12,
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
			Color3.fromRGB(112, 146, 196),
			Color3.fromRGB(138, 168, 210),
			Color3.fromRGB(170, 192, 222),
		}),
		Red = table.freeze({
			Color3.fromRGB(192, 112, 108),
			Color3.fromRGB(208, 136, 130),
			Color3.fromRGB(224, 170, 165),
		}),
	}) :: { [string]: Tones },
	DefaultColors = table.freeze({
		Color3.fromRGB(135, 135, 138),
		Color3.fromRGB(160, 160, 163),
		Color3.fromRGB(188, 188, 192),
	}) :: Tones,

	-- Um miolo opaco, gomos opacos irregulares em volta e fiapos semitransparentes na borda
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
		WispTransparency = 0.6,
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
