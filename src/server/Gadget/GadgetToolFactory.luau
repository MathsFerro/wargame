--!strict
-- Monta a Tool de um gadget e controla se o item aparece na mão.

local WeaponToolFactory = require(script.Parent.Parent.Weapon.WeaponToolFactory)

local GadgetToolFactory = {}

-- A montagem a partir das peças do ViewModelConfig é a mesma das armas
function GadgetToolFactory.create(gadgetId: string): Tool
	return WeaponToolFactory.create(gadgetId)
end

-- O HeldItemModule considera o item escondido pela transparência do Handle
function GadgetToolFactory.setVisible(tool: Instance, isVisible: boolean)
	for _, child in tool:GetChildren() do
		if child:IsA("BasePart") then
			child.Transparency = if isVisible then 0 else 1
		end
	end
end

return table.freeze(GadgetToolFactory)
