--!strict
-- Arame farpado: o que ele faz com o inimigo que está dentro. Decidido só no server; o client
-- apenas lê o atributo para parar a corrida. Tempos em segundos e distâncias em studs.

local BarbedWireConfig = {
	Damage = 8, -- a cada intervalo
	DamageInterval = 0.5,
	WalkSpeed = 8, -- vale a mais lenta entre as pedidas
	CheckInterval = 0.1, -- entre duas conferências de quem está dentro
	-- Volume do rolo: comprimento, altura e espessura. É o que a pá acerta e o que fere
	Size = Vector3.new(6, 2, 3),
	-- Raio em volta da raiz que alcança qualquer parte do corpo, em pé ou deitado. Só com um
	-- arame nele o corpo é conferido peça a peça
	BodyReach = 6,
	CharacterAttribute = "IsInBarbedWire", -- publicado no personagem pelo server
}

return table.freeze(BarbedWireConfig)
