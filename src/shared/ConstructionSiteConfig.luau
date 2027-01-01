--!strict
-- Obra: a construção posicionada, que só fica pronta depois dos hits do martelo. O server é quem
-- aplica; o client usa para escolher a obra, o ritmo da batida e o desenho. Distâncias em studs,
-- ângulos em radianos e tempos em segundos.

local BlockPlacementConfig = require(script.Parent.BlockPlacementConfig)

local ConstructionSiteConfig = {
	Tag = "ConstructionSite",
	-- Nomes próprios: uma construção pronta é reconhecida pelos atributos dela, e a obra não pode
	-- passar por uma
	IdAttribute = "SiteConstructionId",
	OwnerAttribute = "SiteOwnerUserId",
	TeamAttribute = "SiteTeam", -- o time do dono quando posicionou
	HitsAttribute = "SiteHits",
	PointAttribute = "SitePoint", -- o ponto do pedido, já validado pelo server ao posicionar
	ExpiresAtAttribute = "SiteExpiresAt", -- no relógio do server (GetServerTimeNow)
	BlockedAttribute = "IsSiteBlocked", -- alguém ou algo está no lugar na hora do último hit
	-- Publicado no personagem pelo server, para a corrida não ligar entre um hit e outro
	HammeringAttribute = "IsHammering",

	HitsRequired = 5,
	HitInterval = 0.35, -- por jogador, mesmo trocando de obra
	IdleDuration = 20, -- sem hit aceito até a obra sumir e devolver a terra

	-- Mira
	AimMargin = 0.5, -- em volta do volume, ainda conta como mirada
	AimRelease = 0.5, -- a mais para soltar a que já recebe hits, para não oscilar na borda
	RecentAimAngle = math.rad(15), -- da direção do toque, para a recém-posicionada
	PlacementMemory = 2, -- do toque até a obra chegar ao client; depois disso, não é a dele
	-- Da cabeça até o ponto mais próximo da obra, com a distância no chão separada da altura: para
	-- bater é preciso chegar perto, e uma peça empilhada no alto continua alcançável de baixo. O server
	-- soma a folga de 1 stud (RangeTolerance) às duas
	Range = 6, -- na horizontal; menor que o alcance de posicionar
	HeightRange = 10, -- na vertical, para cima ou para baixo
	-- Sem a confirmação do server nesse tempo, o client avisa de novo
	ResendDelay = 1,

	-- Desenho. A transparência é a de cada número de hits, a partir de nenhum
	Transparencies = table.freeze({ 0.7, 0.6, 0.5, 0.4, 0.3 }),
	BlockedColor = BlockPlacementConfig.Ghost.InvalidColor,
	BlockedTint = 0.7, -- quanto a cor da peça avança até ela
	Blink = table.freeze({
		Duration = 5, -- antes de sumir
		Frequency = 2, -- em Hz
		Transparency = 0.9,
	}),
	-- A mola vai de 0 (parada) a 1 (abaixada) e balança até parar
	HitSpring = table.freeze({
		Frequency = 5,
		DampingRatio = 0.4,
		Impulse = 50,
		Distance = 0.25, -- quanto a obra desce com a mola em 1
	}),

	-- Barra sobre a obra, com um martelo e um gomo por hit, vista só pelo time que pode bater.
	-- Medidas em pixels, de tamanho fixo na tela
	ProgressBar = table.freeze({
		Size = UDim2.fromOffset(76, 22),
		IconWidth = 22,
		Padding = 4,
		SegmentGap = 2,
		MaxDistance = 40, -- studs a partir da câmera
		MinHeight = 1.5, -- acima do pé da peça, para as baixas não a enterrarem
		TowardCamera = 1, -- studs, para não entrar na superfície em que a peça está encostada
		BackgroundColor = Color3.fromRGB(12, 12, 16),
		BackgroundTransparency = 0.3,
		IconColor = Color3.fromRGB(255, 255, 255),
		FillColor = Color3.fromRGB(255, 204, 40),
		EmptyColor = Color3.fromRGB(255, 255, 255),
		EmptyTransparency = 0.75,
	}),

	Sounds = table.freeze({
		HitName = "HammerHitSound",
		CompleteName = "ConstructionCompleteSound",
		MinDistance = 8, -- até aqui, no volume cheio
		MaxDistance = 40, -- da câmera; além disso, nem toca
		MaxActive = 12, -- emissores simultâneos, somando os dois sons; o mais antigo dá lugar ao novo
	}),

	-- Só o começo é limitado: parar nunca é descartado
	RateLimit = table.freeze({ Burst = 8, RefillPerSecond = 8 }),
}

return table.freeze(ConstructionSiteConfig)
