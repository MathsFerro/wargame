--!strict
-- Reconhece as peças de uma caixa médica no mapa, para os raios e a colocação de blocos.

local MedKitConfig = require(script.Parent.Parent.MedKitConfig)

local MedKitModule = {}

-- A caixa a que a peça pertence, ou nil
function MedKitModule.find(part: Instance): Model?
	local model = part.Parent
	if model and model:IsA("Model") and model:HasTag(MedKitConfig.Tag) then
		return model
	end

	return nil
end

return table.freeze(MedKitModule)
