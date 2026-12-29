--!strict
-- Valores da colocação de blocos. O server é quem aplica; o client só usa para o fantasma,
-- o contador e para limitar os envios. Distâncias em studs e tempos em segundos.

local BlockPlacementConfig = {
	ToolName = "Hammer",
	StartingCount = 10, -- a cada nascimento
	CarryLimit = 60,
	BlocksPerDig = 1,
	Range = 20, -- da cabeça até o ponto mirado
	PlaceInterval = 0.25,
	DrawDuration = 0.25, -- tempo de saque: após o bloco aparecer, ainda não coloca
	MaxHeight = 189, -- abaixo do teto do mapa (200), para não se passar por cima; topo mais alto de um bloco, a partir de Y = 0
	SpawnMargin = 12, -- livre em volta de cada SpawnLocation, em qualquer altura
	MaxPlacedBlocks = 600, -- colocados e ainda existentes no servidor
	-- Atributo do workspace, escrito pelo server, para o client esconder o fantasma no teto
	LimitReachedAttribute = "IsBlockLimitReached",

	-- Tolerâncias do server
	IntervalTolerance = 0.05, -- adiantamento aceito entre pedidos
	RangeTolerance = 1, -- atraso de rede na posição do personagem
	DrawTolerance = 0.05, -- adiantamento aceito no fim do saque
	-- Ao pular, o server vê o personagem um pouco abaixo de onde o jogador já está
	JumpTolerance = 2,

	-- Consultas de espaço
	FeetBelowRoot = 3, -- do HumanoidRootPart até a sola, no R6
	PointTolerance = 0.5, -- o bloco mirado muda de tamanho no client durante a reação
	AimRayOvershoot = 0.5, -- quanto o raio de visão passa do ponto mirado
	FaceNudge = 0.1, -- quanto se avança da face mirada para achar a célula vizinha
	OccupancyInset = 0.1, -- encostar em uma célula não é ocupá-la
	SupportDepth = 0.2, -- espessura da sonda que procura o chão sob a célula
	-- Sonda sob quem constrói. Mais estreita que o tronco, para uma parede encostada não contar
	GroundProbeSize = Vector3.new(1.8, 0.2, 0.8),
	GroundProbeDepth = 0.5, -- quanto abaixo da sola ainda conta como apoiado

	-- Peças do grid de quadrados (ConstructionConfig.IsTileAligned)
	NeighborReach = 0.5, -- quanto além da peça se procura a construção vizinha que a apoia
	TileSampleStep = 1.5, -- distância entre os pontos da mira em que se procura um quadrado livre

	-- Fumacinha no bloco recém-colocado
	Smoke = table.freeze({
		Color = Color3.fromRGB(205, 190, 170),
		Count = 8,
		Duration = 0.45,
		StartSize = 0.6,
		EndSize = 1.8,
		Spread = 1.6, -- quanto se afasta do bloco
		Rise = 0.8, -- quanto sobe
		Transparency = 0.25, -- no começo; termina invisível
		MaxActive = 6, -- efeitos simultâneos; o mais antigo dá lugar ao novo
		MaxDistance = 100, -- da câmera; mais longe que isso não aparece
	}),

	Ghost = table.freeze({
		Color = Color3.fromRGB(255, 255, 255),
		Transparency = 0.6,
		MissingColor = Color3.fromRGB(255, 70, 60), -- terra insuficiente
	}),
	MissingDirtMessage = "You don't have enough dirt",

	-- Martelinho na mão, com posições relativas ao cabo
	-- Cabo visto do ponto de pega, perto do fim: inclinado para a frente
	HoldFrame = CFrame.Angles(math.rad(-45), 0, 0) * CFrame.new(0, 0.4, 0),
	Handle = table.freeze({
		Size = Vector3.new(0.22, 1.3, 0.22),
		Color = Color3.fromRGB(150, 104, 62),
	}),
	Head = table.freeze({
		Size = Vector3.new(0.4, 0.4, 0.85),
		Offset = CFrame.new(0, 0.7, 0),
		Color = Color3.fromRGB(125, 132, 142),
	}),
}

return table.freeze(BlockPlacementConfig)
