--!strict
-- Valores da inclinação para os lados (lean). O server aplica a pose e a velocidade; o client
-- decide a entrada, a câmera e suaviza a transição. Distâncias em studs, velocidades em studs/s,
-- ângulos em radianos e tempos em segundos. Os lados são -1 (esquerda), 0 (reto) e 1 (direita).

local LeanConfig = {
	BodyAngle = math.rad(20),
	HeadOffset = 1.5, -- quanto a cabeça e a câmera vão para o lado
	BodyDrop = 0.2, -- quanto o tronco desce, para as pernas não se soltarem dele
	CameraRoll = math.rad(8),
	WalkSpeed = 12,
	LeftKey = Enum.KeyCode.Q,
	RightKey = Enum.KeyCode.E,
	-- Pelo nome se acham o tamanho, a posição (TouchButtonConfig) e o ícone dos botões de toque
	LeftButtonName = "◀ Lean",
	RightButtonName = "Lean ▶",
	-- Atributos publicados no personagem, para os clients posarem os outros
	SideAttribute = "LeanSide",
	AmountAttribute = "LeanAmount", -- de 0 a 1: quanto cabe para o lado

	Spring = table.freeze({ Frequency = 5, DampingRatio = 1 }),

	-- Rajada e reposição dos pedidos de inclinar ou trocar de lado. Desligar não conta
	RequestBurst = 4,
	RequestsPerSecond = 8,
	RetryDelay = 0.15, -- depois de o server recusar um pedido

	-- Entre adotar um lado e adotar o outro, inclusive passando por reto
	SideSwitchInterval = 0.3,
	-- O client espera um pouco mais, para a variação da rede não fazer o server recusar
	SideSwitchMargin = 0.05,

	-- Sondas que medem o espaço ao lado. Precisam começar dentro do tronco (2 de largura por 1
	-- de profundidade), porque o Blockcast ignora a peça que já começa dentro dele: uma parede
	-- encostada em ângulo seria atravessada
	SpaceProbeHalfWidth = 0.9,
	SpaceProbeDepth = 0.9,
	SpaceMargin = 0.05,
	-- Vezes por segundo em que o server mede o espaço de quem está inclinado
	SpaceMeasureRate = 20,
	-- O server publica a quantidade em passos deste tamanho, sempre para baixo
	AmountStep = 0.05,
}

return table.freeze(LeanConfig)
