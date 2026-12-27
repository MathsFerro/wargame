--!strict
-- A que personagem uma peça pertence, igual no server e no client.

local CharacterLookupModule = {}

-- Sobe pelos modelos, porque a peça pode estar dentro de um acessório ou de um item
function CharacterLookupModule.findHumanoid(part: Instance): (Humanoid?, Model?)
	local model = part:FindFirstAncestorOfClass("Model")

	while model do
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		if humanoid then
			return humanoid, model
		end
		model = model:FindFirstAncestorOfClass("Model")
	end

	return nil, nil
end

return table.freeze(CharacterLookupModule)
