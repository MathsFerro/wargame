--!strict
-- Capacete dos personagens e o que sai do avatar para ele caber. A cor vem do time, em
-- TeamConfig. Só visual: não muda dano nem área de acerto.

local HelmetConfig = {
	TemplateName = "Helmet", -- Accessory em src/shared/Models
	Tag = "GameHelmet", -- distingue o capacete do jogo dos chapéus do avatar
	TeamColoredPartName = "Shell",
	DummyTeamName = "Red",
	-- Capacetes criados por frame no aquecimento: poucos, porque cada um tem várias uniões
	PoolBatchSize = 5,
	RemovedAccessoryTypes = table.freeze({
		[Enum.AccessoryType.Hat] = true,
		[Enum.AccessoryType.Hair] = true,
	}),
	-- Para os acessórios antigos, sem tipo
	RemovedAttachmentNames = table.freeze({ "HatAttachment", "HairAttachment" }),
}

return table.freeze(HelmetConfig)
