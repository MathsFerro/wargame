--!strict
-- Passe VIP: status e XP, sem vantagem no combate. O Id do Game Pass fica em UnlockConfig.PassIds,
-- pela chave ItemId.

return table.freeze({
	ItemId = "Vip", -- não é item do loadout: só a chave do passe
	XpBonusPercent = 20, -- soma ao 2x XP, sem multiplicar por ele
	GoldColor = Color3.fromRGB(255, 198, 36),
	ChatTag = "[VIP]",
	-- Atributo do Model com que o server fixa o visual de cada personagem
	CharacterAttribute = "IsVip",
})
