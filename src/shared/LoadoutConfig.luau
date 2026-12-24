--!strict
-- Pedidos e tempos da tela de loadout.

local LoadoutConfig = {
	-- Segundos entre pedidos do mesmo tipo (Deploy ou Edit Loadout)
	RequestCooldown = 0.5,
	-- Segundos a mais na contagem do client: o server pode perceber a morte depois dele
	CountdownMargin = 0.5,
	-- Segundos sem o personagem até o "Deploy" liberar de novo. Cobre a definição do time e uma
	-- nova tentativa de nascimento do server
	SpawnTimeout = 15,
}

return table.freeze(LoadoutConfig)
