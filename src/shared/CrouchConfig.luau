--!strict
-- Valores do agachar. O server aplica a altura e a velocidade; o client decide a entrada e suaviza
-- a transição. Distâncias em studs, velocidades em studs/s, ângulos em radianos e tempos em segundos.

local CrouchConfig = {
	IsEnabled = false, -- desativado por enquanto: sem tecla nem botão, e o server recusa os pedidos
	StandingHipHeight = 0, -- o do R6 em pé
	Drop = 1.5, -- quanto o corpo desce, pelo HipHeight
	WalkSpeed = 8,
	RecoilScale = 0.5, -- quanto sobra do recuo visual
	Keys = table.freeze({ Enum.KeyCode.LeftControl }),
	-- Atributo publicado no personagem, para os clients suavizarem a pose das pernas
	CrouchingAttribute = "IsCrouching",

	-- Cerca de 0,15 s para a transição
	Spring = table.freeze({ Frequency = 5, DampingRatio = 1 }),

	MinStartInterval = 0.1, -- entre dois começos no server
	MinStandInterval = 0.1, -- entre dois pedidos de levantar no server
	HeadroomCheckInterval = 1 / 12, -- entre duas checagens do teto no client
	RetryDelay = 0.15, -- depois de o server recusar um pedido
	-- Ao sair de baixo de um teto, o server ainda vê o personagem um pouco atrás
	CeilingExitDelay = 0.25,
	-- Do pedido de pulo até o Humanoid acusar que está no ar
	JumpGuard = 0.2,

	-- Espaço exigido para levantar: a largura e a profundidade do tronco, um pouco menores para
	-- uma parede encostada não contar
	StandingHeight = 5, -- da sola ao topo da cabeça
	HeadroomWidth = 1.95,
	HeadroomDepth = 0.95,
	HeadroomMargin = 0.05,

	-- Quadris do R6 em pé. Fixos, para quem entra depois não tomar a pose agachada como original
	RightHip = CFrame.new(1, -1, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
	LeftHip = CFrame.new(-1, -1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
	-- Sobem para dentro do tronco e abrem as pernas, que no R6 não têm joelho.
	-- Ângulo positivo leva a perna para a frente
	HipLift = 0.8,
	RightLegPitch = math.rad(60),
	LeftLegPitch = math.rad(-50),
}

return table.freeze(CrouchConfig)
