--!strict
-- Caixa médica provisória: o uso só inicia a recarga. O arremesso e a cura são outra task.

local GadgetBehavior = require(script.Parent.Parent.GadgetBehavior)

local MedKit: GadgetBehavior.Behavior = {
	use = function(_use: GadgetBehavior.Use) end,
}

return table.freeze(MedKit)
