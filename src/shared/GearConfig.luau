--!strict
-- Equipamento na cor do time: capacete, mochila e faixas nos braços. A cor vem do time, em
-- TeamConfig. Só visual: não muda dano nem área de acerto.

export type Piece = {
	TemplateName: string, -- Accessory em src/shared/Models
	TeamColoredPartNames: { string },
	-- Douradas em quem é VIP; nos demais voltam à cor e à transparência do modelo
	VipPartNames: { string },
}

local PIECES: { Piece } = {
	{
		TemplateName = "Helmet",
		TeamColoredPartNames = { "Shell" },
		VipPartNames = { "Rim", "Buckle" },
	},
	{
		TemplateName = "SoldierBackpack",
		TeamColoredPartNames = { "Handle", "Flap" },
		-- Invisíveis no modelo: só o VIP as vê
		VipPartNames = { "TrimBuckle", "TrimLeftStrip", "TrimRightStrip" },
	},
	{ TemplateName = "LeftArmBand", TeamColoredPartNames = { "Handle" }, VipPartNames = {} },
	{ TemplateName = "RightArmBand", TeamColoredPartNames = { "Handle" }, VipPartNames = {} },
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
