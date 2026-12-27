--!strict
-- Catálogo de gadgets. O server é quem aplica; o client usa no loadout, na barra e na recarga.
-- Um gadget novo é uma entrada em Gadgets, o comportamento em
-- ServerScriptService.Server.Gadget.Behaviors (módulo com o nome do Id) e o visual, com a mesma
-- chave, no ViewModelConfig.Items (peças na mão, com uma peça "Grip") e no HeldPoseConfig.Poses.
-- Tempos em segundos.

export type Gadget = {
	Id: string, -- também é o nome da Tool
	DisplayName: string,
	Description: string, -- texto ao jogador, na tela de loadout
	MenuOrder: number, -- posição na tela de loadout
	Price: number, -- em moedas; só aparece no cartão do gadget bloqueado
	IsUnlocked: boolean,
	Cooldown: number, -- recarga depois de cada uso
}

local MED_KIT: Gadget = table.freeze({
	Id = "MedKit",
	DisplayName = "Med Kit",
	Description = "A first aid kit for you and your team.",
	MenuOrder = 1,
	Price = 0, -- a definir
	IsUnlocked = true,
	Cooldown = 60,
})

local SHIELD_BOX: Gadget = table.freeze({
	Id = "ShieldBox",
	DisplayName = "Shield Box",
	Description = "Shields for you and your team.",
	MenuOrder = 2,
	Price = 0, -- a definir
	IsUnlocked = true,
	Cooldown = 120,
})

local GADGETS: { [string]: Gadget } = {
	[MED_KIT.Id] = MED_KIT,
	[SHIELD_BOX.Id] = SHIELD_BOX,
}

local GadgetConfig = {
	Gadgets = table.freeze(GADGETS),
	DefaultGadget = MED_KIT.Id,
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
