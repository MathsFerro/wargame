--!strict
-- Equipamento na cor do time: capacete, mochila e faixas nos braços. A cor vem do time, em
-- TeamConfig. Só visual: não muda dano nem área de acerto.

export type Piece = {
	TemplateName: string, -- Accessory em src/shared/Models
	TeamColoredPartNames: { string },
}

local PIECES: { Piece } = {
	{ TemplateName = "Helmet", TeamColoredPartNames = { "Shell" } },
	{ TemplateName = "SoldierBackpack", TeamColoredPartNames = { "Handle", "Flap" } },
	{ TemplateName = "LeftArmBand", TeamColoredPartNames = { "Handle" } },
	{ TemplateName = "RightArmBand", TeamColoredPartNames = { "Handle" } },
}

local GearConfig = {
	Pieces = table.freeze(PIECES),
	-- Distingue o que é do jogo (equipamento e uniforme) dos itens do avatar
	Tag = "GameGear",
	DummyTeamName = "Red",
	-- Peças de cada tipo criadas por frame no aquecimento: poucas, porque o capacete tem várias
	-- uniões
	PoolBatchSize = 5,
}

return table.freeze(GearConfig)
