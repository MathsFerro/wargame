--!strict
-- Contrato do comportamento de um gadget: o que acontece em um uso já aceito pelo GadgetService.

export type Use = {
	player: Player,
	character: Model,
	head: BasePart,
	direction: Vector3, -- mira pedida pelo client, já validada como unitária
}

export type Behavior = {
	-- Não pode pausar a thread
	use: (use: Use) -> (),
}

return table.freeze({})
