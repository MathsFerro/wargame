--!strict
-- Caixa médica: o uso solta a caixa à frente. O resto é da feature MedKit.

local GadgetBehavior = require(script.Parent.Parent.GadgetBehavior)
local MedKitService = require(script.Parent.Parent.Parent.MedKit.MedKitService)

local MedKit: GadgetBehavior.Behavior = {
	use = function(use: GadgetBehavior.Use)
		MedKitService.drop(use.player, use.character, use.direction)
	end,
}

return table.freeze(MedKit)
