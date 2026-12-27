--!strict
-- Reconhece as peças de uma caixa solta no mapa, de qualquer tipo, para os raios e a colocação de
-- blocos.

local DeployableBoxConfig = require(script.Parent.Parent.DeployableBoxConfig)

local DeployableBoxModule = {}

-- A caixa a que a peça pertence, ou nil
function DeployableBoxModule.find(part: Instance): Model?
	local model = part.Parent
	if model and model:IsA("Model") and model:HasTag(DeployableBoxConfig.Tag) then
		return model
	end

	return nil
end

return table.freeze(DeployableBoxModule)
