--!strict
-- Valores do martelo e da terra. O server é quem aplica; o client só usa para o fantasma,
-- o contador e para limitar os envios. Distâncias em studs, ângulos em radianos e tempos em
-- segundos.

local MovementConfig = require(script.Parent.MovementConfig)

local BASE_CARRY_LIMIT = 50
-- Atraso com que o server vê quem constrói andando: ping de celular e a suavização da posição
local LAG_WINDOW = 0.3

local BlockPlacementConfig = {
	ToolName = "Hammer",
	StartingCount = BASE_CARRY_LIMIT, -- a cada nascimento, inclusive com passe de capacidade
	CarryLimit = BASE_CARRY_LIMIT, -- máximo sem passe
	CarryLimitStep = 50, -- somado ao máximo por passe de capacidade
	-- Os passes de capacidade (chaves do UnlockConfig.PassIds), na ordem em que a loja os oferece
	CapacityPasses = table.freeze({ "DirtCapacity1", "DirtCapacity2", "DirtCapacity3" }),
	BlocksPerDig = 1,
	-- Passe (chave do UnlockConfig.PassIds) que multiplica a terra cavada, e só ela
	DoubleDirtPass = "DoubleDirt",
	DoubleDirtMultiplier = 2,
	Range = 10, -- da cabeça até o ponto em que a peça é construída
	PlaceInterval = 0.25,
	DrawDuration = 0.25, -- tempo de saque: após o bloco aparecer, ainda não coloca
	MaxHeight = 189, -- abaixo do alto da barreira do mapa (200), para não se passar por cima; topo mais alto de uma peça, a partir de Y = 0
	SpawnMargin = 12, -- livre em volta de cada SpawnLocation, em qualquer altura
	MaxPlacedBlocks = 600, -- construções ainda existentes no servidor

	-- Folgas do volume da peça
	MaxEmbed = 2, -- quanto ela entra no chão ou na encosta; nunca mais que metade da altura
	EndOverlap = 1, -- quanto a ponta de uma peça entra em outra
	HeightOverlap = 0.5, -- o mesmo, na vertical
	TouchTolerance = 0.1, -- encostar não é ocupar
	SupportReach = 0.2, -- até onde conta como encostado

	-- Encaixe
	SnapPull = 2, -- distância em que a ponta vizinha puxa a peça
	SnapAngle = math.rad(30), -- olhar em relação à peça vizinha, ao lado e na subida
	-- Folga antes de soltar um encaixe já feito, para o fantasma não oscilar. O server aceita
	-- sempre com ela
	SnapRelease = 0.5,
	SnapAngleRelease = math.rad(5),
	-- Mirando uma peça igual, a esta distância da ponta a nova vai ao lado; o resto empilha
	EndAimBand = 1.5,
	EndAimMaxRatio = 0.25, -- da largura, em cada ponta
	FloorEdgeReach = 1.5, -- do ponto mirado em um chão até a borda em que a parede se alinha
	WallTopTolerance = 0.1, -- abaixo do topo da chapa, ainda é mirar o topo da parede
	-- Atributo do workspace, escrito pelo server, para o client esconder o fantasma no teto
	LimitReachedAttribute = "IsBlockLimitReached",

	-- Tolerâncias do server
	IntervalTolerance = 0.05, -- adiantamento aceito entre pedidos
	RangeTolerance = 1, -- folga fixa no alcance
	-- Andando, o server aceita como se a cabeça estivesse até onde o personagem andou nesta janela,
	-- medida por ele, na direção em que andou e até o limite (o de quem corre)
	LagWindow = LAG_WINDOW,
	MaxLagDrift = MovementConfig.SprintWalkSpeed * LAG_WINDOW,
	DrawTolerance = 0.05, -- adiantamento aceito no fim do saque
	-- Ao pular, o server vê o personagem um pouco abaixo de onde o jogador já está
	JumpTolerance = 2,

	-- Consultas de espaço
	FeetBelowRoot = 3, -- do HumanoidRootPart até a sola, no R6
	PointTolerance = 0.5, -- folga entre o ponto mirado e a superfície em que ele está
	-- No pé da peça mirada, a folga acima não passa desta fração da altura dela: sem isso, uma peça
	-- fina nunca seria mirada
	FootToleranceRatio = 0.2,
	-- Sonda sob quem constrói. Mais estreita que o tronco, para uma parede encostada não contar
	GroundProbeSize = Vector3.new(1.8, 0.2, 0.8),
	GroundProbeDepth = 0.5, -- quanto abaixo da sola ainda conta como apoiado

	-- Fumacinha no pé da peça recém-construída
	Smoke = table.freeze({
		Color = Color3.fromRGB(205, 190, 170),
		Count = 8,
		Duration = 0.45,
		StartSize = 0.6,
		EndSize = 1.8,
		Radius = 1.5, -- do centro do pé da peça até onde nasce
		Spread = 1.6, -- quanto se afasta
		Rise = 0.8, -- quanto sobe
		Transparency = 0.25, -- no começo; termina invisível
		MaxActive = 6, -- efeitos simultâneos; o mais antigo dá lugar ao novo
		MaxDistance = 100, -- da câmera; mais longe que isso não aparece
	}),

	Ghost = table.freeze({
		Color = Color3.fromRGB(255, 255, 255),
		Transparency = 0.6,
		InvalidColor = Color3.fromRGB(255, 70, 60), -- quando não dá para construir
	}),
	MissingDirtMessage = "Not enough dirt! Dig dirt blocks with your shovel",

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
