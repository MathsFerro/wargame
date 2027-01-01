--!strict
-- Quais construções dá para reparar, igual no server e no client.

local BlockHealthModule = require(script.Parent.BlockHealthModule)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)

local RepairModule = {}

-- Só a peça principal de uma construção pronta: a obra e as cópias do desenho não têm a tag
function RepairModule.isConstruction(instance: Instance): boolean
	return instance:IsA("BasePart")
		and instance:HasTag(ConstructionConfig.Tag)
		and instance:IsDescendantOf(workspace)
end

-- O time gravado na peça, e não o do dono de agora
function RepairModule.isOfTeam(construction: BasePart, team: Team?): boolean
	return team ~= nil and construction:GetAttribute(ConstructionConfig.TeamAttribute) == team.Name
end

-- Com vida abaixo do máximo e ainda de pé
function RepairModule.isDamaged(construction: BasePart): boolean
	return BlockHealthModule.canBeDamaged(construction)
		and BlockHealthModule.getHealth(construction)
			< BlockHealthModule.getMaxHealth(construction)
end

return table.freeze(RepairModule)
