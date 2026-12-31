--!strict
-- Escada vertical: onde ela se encosta e a regra de quem está subindo, decidida só no server. O client
-- lê o atributo para bloquear as ações. As medidas da peça ficam no ConstructionConfig. Distâncias em
-- studs, tempos em segundos e velocidades em studs/s.

local LadderConfig = {
	CharacterAttribute = "IsClimbing", -- publicado no personagem pelo server
	CheckInterval = 0.1, -- entre duas conferências de quem está na escada

	-- A subida do Roblox usa cerca de 70% do WalkSpeed: dá perto de 8 studs/s. Vale a mais lenta
	-- entre as pedidas
	WalkSpeed = 11.4,

	-- Quem está junto à escada e sem apoio nos pés por mais que isto está subindo, mesmo que o estado
	-- do Humanoid não apareça. Um pulo ao lado dela é mais curto
	UnseenDelay = 0.6,

	-- Do volume da escada até o centro do personagem, para ele contar como junto dela
	Reach = table.freeze({
		Side = 0.5,
		Depth = 1.3, -- metade do tronco (0,5) e a folga com que a subida o mantém
		Top = 0.5, -- acima de onde a raiz fica com os pés no topo
	}),

	MaxFaceTilt = 0.1, -- componente vertical da normal; acima disso, a face não é vertical
	-- Junto aos muros do limite do mapa não há encaixe na terra nem no cenário
	MapLimitMargin = 2,
}

return table.freeze(LadderConfig)
