--!strict
-- O que o Starter Pack entrega. O Game Pass é o do item, no UnlockConfig.

return table.freeze({
	ItemId = "Vector", -- liberado enquanto o jogador tiver o passe
	-- Entregues uma única vez por jogador
	SelfRevives = 2,
	XpBoostSeconds = 20 * 60,
})
