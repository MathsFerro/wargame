--!strict
-- Caixa de Shields: o uso solta a caixa à frente. O resto é da feature ShieldBox.

local GadgetBehavior = require(script.Parent.Parent.GadgetBehavior)
local ShieldBoxService = require(script.Parent.Parent.Parent.ShieldBox.ShieldBoxService)

local ShieldBox: GadgetBehavior.Behavior = {
	use = function(use: GadgetBehavior.Use)
		ShieldBoxService.deploy(use.player, use.character, use.direction)
	end,
}

return table.freeze(ShieldBox)
