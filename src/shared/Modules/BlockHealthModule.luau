--!strict
-- Leitura da vida de um bloco destrutível, igual no server e no client.

local BlockConfig = require(script.Parent.Parent.BlockConfig)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)

local BlockHealthModule = {}

function BlockHealthModule.isConstruction(block: Instance): boolean
	return block:HasTag(ConstructionConfig.Tag)
end

-- As construções têm vida própria; os blocos de terra, a mesma para todos
function BlockHealthModule.getMaxHealth(block: BasePart): number
	local maxHealth = block:GetAttribute(ConstructionConfig.MaxHealthAttribute) :: number?

	return maxHealth or BlockConfig.MaxHealth
end

-- Sem o atributo, o bloco nunca levou dano
function BlockHealthModule.getHealth(block: BasePart): number
	return (block:GetAttribute(BlockConfig.HealthAttribute) :: number?)
		or BlockHealthModule.getMaxHealth(block)
end

function BlockHealthModule.canBeDamaged(block: BasePart): boolean
	return block:IsDescendantOf(workspace)
		and block:HasTag(BlockConfig.Tag)
		and BlockHealthModule.getHealth(block) > 0
end

return table.freeze(BlockHealthModule)
