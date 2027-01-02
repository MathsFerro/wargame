--!strict
-- Escada vertical: onde ela se encosta e a regra de quem está subindo, decidida só no server. O client
-- lê o atributo para bloquear as ações que não valem nela. As medidas da peça ficam no ConstructionConfig. Distâncias em
-- studs, tempos em segundos e velocidades em studs/s.

local LadderConfig = {
	CharacterAttribute = "IsClimbing", -- publicado no personagem pelo server
	CheckInterval = 0.1, -- entre duas conferências de quem está na escada

	-- Quem está junto à escada, sem apoio nos pés e a menos que SlowSpeed na vertical por mais que
	-- HangingDelay está subindo. No alto de um pulo, a velocidade só fica assim por cerca de 0,12
	SlowSpeed = 12,
	HangingDelay = 0.15,

	-- Da frente da escada, das pontas e do topo até o centro do personagem, para ele a alcançar
	Reach = table.freeze({
		Side = 0.5,
		Depth = 1.3,
		Top = 0.5, -- acima de onde a raiz fica com os pés no topo
	}),

	-- A subida, que roda no client do próprio jogador
	Climb = table.freeze({
		Speed = 8,
		MinPush = 0.3, -- quanto é preciso andar contra a escada, ou para longe dela, de 0 a 1
		GrabDepth = 0.9, -- da frente da escada à raiz, para agarrar andando contra ela
		BodyDepth = 0.6, -- a que distância o corpo fica dela; metade do tronco é 0,5
		DepthGain = 10, -- rapidez com que chega a essa distância
		MaxForce = 20000, -- sobra para vencer o peso do personagem

		-- Até isto abaixo do topo, só se agarra descendo: andando para trás, de frente para ela
		TopRange = 1,
		TopMinFacing = 0.3, -- cosseno entre o olhar e a escada
		EdgeDepth = 0.5, -- com a raiz mais perto que isto, os pés ainda estão sobre a borda

		-- No fim da subida, passa por cima do topo até um pouco além da escada
		MountRise = 0.15, -- dos pés ao topo
		MountSpeed = 12,
		MountPast = 0.8, -- além do meio da escada
		MountTimeout = 0.4,
		-- O corpo em pé que precisa caber ali, um pouco menor, e o centro dele a partir da raiz
		MountBody = Vector3.new(1.6, 4.4, 0.6),
		MountBodyOffset = -0.4,

		JumpAway = 12,
		JumpUp = 15,
		RegrabDelay = 0.35, -- depois de pular
	}),

	Animation = table.freeze({
		Id = "rbxassetid://180436334", -- a de subir do R6 padrão do Roblox
		Speed = 0.7, -- na velocidade máxima de subida
		FadeTime = 0.1,
	}),

	MaxFaceTilt = 0.1, -- componente vertical da normal; acima disso, a face não é vertical
	-- Junto às barreiras do limite do mapa não há encaixe na terra nem no cenário
	MapLimitMargin = 2,
}

return table.freeze(LadderConfig)
