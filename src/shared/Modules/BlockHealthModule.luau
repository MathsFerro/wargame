--!strict
-- Leitura da vida de um bloco destrutível, igual no server e no client.

local BlockConfig = require(script.Parent.Parent.BlockConfig)

local BlockHealthModule = {}

-- Sem o atributo, o bloco nunca levou dano
function BlockHealthModule.getHealth(block: BasePart): number
	return (block:GetAttribute(BlockConfig.HealthAttribute) :: number?) or BlockConfig.MaxHealth
end

function BlockHealthModule.canBeDamaged(block: BasePart): boolean
	return block:IsDescendantOf(workspace)
		and block:HasTag(BlockConfig.Tag)
		and BlockHealthModule.getHealth(block) > 0
end

return table.freeze(BlockHealthModule)
