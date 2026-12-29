--!strict
-- Identifica a pilha de terra e o time dela. O server decide com isso, e o client mostra o mesmo.

local DirtPileConfig = require(script.Parent.Parent.DirtPileConfig)

local DirtPileModule = {}

-- A pilha inteira a que a peça pertence
function DirtPileModule.findPile(part: Instance): Model?
	local pile = part.Parent
	if not part:HasTag(DirtPileConfig.Tag) or not pile or not pile:IsA("Model") then
		return nil
	end

	return pile
end

function DirtPileModule.isTeamPile(player: Player, pile: Model): boolean
	local team = player.Team

	return team ~= nil and pile:GetAttribute(DirtPileConfig.TeamAttribute) == team.Name
end

-- Base da pilha: de onde a reação ao golpe encolhe as peças
function DirtPileModule.findBase(pile: Model): CFrame?
	local base = pile:GetAttribute(DirtPileConfig.BaseAttribute)

	return if typeof(base) == "CFrame" then base else nil
end

return table.freeze(DirtPileModule)
