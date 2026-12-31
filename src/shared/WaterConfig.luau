--!strict
-- Água rasa dos laguinhos: deixa mais lento quem está nela ou no ar sobre ela. Decidido só no
-- server; o client apenas lê o atributo para parar a corrida. Tempos em segundos e velocidades em
-- studs/s.

local WaterConfig = {
	Tag = "Water", -- na Part da água, montada no mapa
	WalkSpeed = 10, -- vale a mais lenta entre as pedidas
	CheckInterval = 0.1, -- entre duas conferências de quem está dentro
	CharacterAttribute = "IsInWater", -- publicado no personagem pelo server
}

return table.freeze(WaterConfig)
