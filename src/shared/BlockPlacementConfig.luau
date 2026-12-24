--!strict
-- Valores da colocação de blocos. O server é quem aplica; o client só usa para o fantasma,
-- o contador e para limitar os envios. Distâncias em studs e tempos em segundos.

local BlockConfig = require(script.Parent.BlockConfig)

local BlockPlacementConfig = {
	ToolName = "Block",
	StartingCount = 10, -- a cada nascimento
	CarryLimit = 10,
	BlocksPerDig = 1,
	Range = 20, -- da cabeça até o ponto mirado
	PlaceInterval = 0.25,
	DrawDuration = 0.25, -- tempo de saque: após o bloco aparecer, ainda não coloca
	MaxHeight = 24, -- topo mais alto de um bloco, a partir de Y = 0
	SpawnMargin = 12, -- livre em volta de cada SpawnLocation, em qualquer altura
	MaxPlacedBlocks = 600, -- colocados e ainda existentes no servidor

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
		PoolSize = 40,
	}),

	Ghost = table.freeze({
		Color = Color3.fromRGB(255, 255, 255),
		Transparency = 0.6,
	}),

	-- Aparência provisória do bloco na mão
	Grip = CFrame.new(0, -0.3, 0),
	Held = table.freeze({
		Size = Vector3.one * 0.9,
		Color = BlockConfig.Mound.Color,
	}),
}

return table.freeze(BlockPlacementConfig)
