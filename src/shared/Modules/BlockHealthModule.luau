--!strict
-- Leitura da vida de um bloco destrutível, igual no server e no client.

local BlockConfig = require(script.Parent.Parent.BlockConfig)

local BlockHealthModule = {}

-- Sem o atributo, o bloco nunca levou dano
function BlockHealthModule.getHealth(block: BasePart): number
	return (block:GetAttribute(BlockConfig.HealthAttribute) :: number?) or BlockConfig.MaxHealth
end

return table.freeze(BlockHealthModule)
