--!strict
-- Catálogo de gadgets. O server é quem aplica; o client usa no loadout, na barra e na recarga.
-- Um gadget novo é uma entrada em Gadgets, o comportamento em
-- ServerScriptService.Server.Gadget.Behaviors (módulo com o nome do Id, só nos que se usam com um
-- toque) e o visual, com a mesma chave, no ViewModelConfig.Items (peças na mão, com uma peça
-- "Grip") e no HeldPoseConfig.Poses.
-- Tempos em segundos.

export type Gadget = {
	Id: string, -- também é o nome da Tool
	DisplayName: string,
	Description: string, -- texto ao jogador, na tela de loadout
	MenuOrder: number, -- desempate na tela de loadout entre itens do mesmo nível
	-- Recarga depois de cada uso. nil no gadget que se segura em vez de usar com um toque: o
	-- GadgetService não o usa, não o esconde e não há recarga na barra
	Cooldown: number?,
}

local BINOCULARS: Gadget = table.freeze({
	Id = "Binoculars",
	DisplayName = "Binoculars",
	Description = "Mark enemies for your team.",
	MenuOrder = 1,
})

local MED_KIT: Gadget = table.freeze({
	Id = "MedKit",
	DisplayName = "Med Kit",
	Description = "A first aid kit for you and your team.",
	MenuOrder = 3,
	Cooldown = 90,
})

local SHIELD_BOX: Gadget = table.freeze({
	Id = "ShieldBox",
	DisplayName = "Shield Box",
	Description = "Shields for you and your team.",
	MenuOrder = 4,
	Cooldown = 90,
})

local DIRT_BOX: Gadget = table.freeze({
	Id = "DirtBox",
	DisplayName = "Dirt Box",
	Description = "Dirt for you and your team.",
	MenuOrder = 2,
	Cooldown = 120,
})

local GADGETS: { [string]: Gadget } = {
	[BINOCULARS.Id] = BINOCULARS,
	[MED_KIT.Id] = MED_KIT,
	[SHIELD_BOX.Id] = SHIELD_BOX,
	[DIRT_BOX.Id] = DIRT_BOX,
}

local GadgetConfig = {
	Gadgets = table.freeze(GADGETS),
	-- Aviso ao tentar sacar um gadget em recarga
	CooldownMessage = "{name} is recharging ({seconds}s)",
	DrawDuration = 0.25, -- tempo de saque: após o gadget aparecer, ainda não é usado

	Server = table.freeze({
		DrawTolerance = 0.05, -- adiantamento aceito no fim do saque
		DirectionTolerance = 0.01, -- desvio aceito no tamanho do vetor unitário
		RequestBurst = 3, -- pedidos de uso aceitos de uma vez
		RequestsPerSecond = 4,
	}),
}

return table.freeze(GadgetConfig)
