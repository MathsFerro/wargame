--!strict
-- Caixa de Terra: o uso solta a caixa à frente. O resto é da feature DirtBox.

local DirtBoxService = require(script.Parent.Parent.Parent.DirtBox.DirtBoxService)
local GadgetBehavior = require(script.Parent.Parent.GadgetBehavior)

local DirtBox: GadgetBehavior.Behavior = {
	use = function(use: GadgetBehavior.Use)
		DirtBoxService.deploy(use.player, use.character, use.direction)
	end,
}

return table.freeze(DirtBox)
