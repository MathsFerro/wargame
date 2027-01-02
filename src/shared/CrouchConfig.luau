--!strict
-- Valores do agachar, que deita o personagem para rastejar. O server aplica a pose e a velocidade;
-- o client decide a entrada e suaviza a altura e a transição. Distâncias em studs, velocidades em
-- studs/s, ângulos em radianos e tempos em segundos.

local CrouchConfig = {
	IsEnabled = true, -- desligado, some a tecla e o botão, e o server recusa os pedidos
	StandingHipHeight = 0, -- o do R6 em pé
	Drop = 1.8, -- quanto a raiz desce, pelo HipHeight
	WalkSpeed = 6,
	RecoilScale = 0.5, -- quanto sobra do recuo visual
	-- Item em 1ª pessoa erguido, para não entrar no chão. Some ao mirar, para não desalinhar a mira
	ViewModelOffset = Vector3.new(0, 0.4, 0),
	ViewModelPitch = math.rad(5), -- quanto a ponta do item sobe
	Keys = table.freeze({ Enum.KeyCode.C }),
	-- Atributo publicado no personagem, para os clients suavizarem a pose
	CrouchingAttribute = "IsCrouching",

	-- Cerca de 0,35 s para a transição
	Spring = table.freeze({ Frequency = 2.2, DampingRatio = 1 }),

	-- Espera entre deitar e levantar, para não alternar sem parar
	ChangeDelay = 0.6,
	-- A mesma espera no server, com folga para os pedidos que a rede aproxima
	MinChangeInterval = 0.4,
	HeadroomCheckInterval = 1 / 12, -- entre duas checagens do teto no client
	RetryDelay = 0.15, -- depois de o server recusar um pedido
	-- Ao sair de baixo de um teto, o server ainda vê o personagem um pouco atrás
	CeilingExitDelay = 0.25,
	-- Do pedido de pulo até o Humanoid acusar que está no ar
	JumpGuard = 0.2,

	-- Espaço exigido para levantar: a largura e a profundidade do tronco, um pouco menores para
	-- uma parede encostada não contar
	StandingHeight = 5, -- da sola ao topo da cabeça
	ProneHeight = 1.6, -- da sola ao topo de quem está deitado
	HeadroomWidth = 1.95,
	HeadroomDepth = 0.95,
	HeadroomMargin = 0.05,

	-- Pose deitada
	BodyAngle = math.rad(90), -- inclinação do tronco, de barriga para baixo
	BodyDrop = 0.65, -- quanto o tronco desce em relação à raiz
	BodyShift = 0.4, -- para trás, para a cabeça não passar tanto da raiz
	HeadLift = math.rad(90), -- a cabeça volta a olhar para a frente
	MaxHeadAngle = math.rad(120), -- com a mira para cima, a cabeça não dobra para as costas
	EmptyArmLift = math.rad(180), -- braço sem item, esticado para a frente
	CameraOffset = Vector3.new(0, -1.45, -1.1), -- leva a visão até a cabeça

	-- Rastejar: os membros abrem e fecham rente ao chão
	CrawlRadiansPerStud = 1.4, -- avanço do ciclo
	CrawlLegSpread = math.rad(35),
	CrawlArmSpread = math.rad(30),
}

return table.freeze(CrouchConfig)
