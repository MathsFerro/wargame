--!strict
-- Quais são os personagens, de que time são e a qual deles uma peça pertence, igual no server e
-- no client.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local TestDummyConfig = require(script.Parent.Parent.TestDummyConfig)

local CharacterLookupModule = {}

-- Os personagens dos jogadores e os bonecos de teste, vivos ou não
function CharacterLookupModule.findAll(): { Model }
	local characters = CollectionService:GetTagged(TestDummyConfig.Tag) :: { any }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end

	return characters
end

-- Os fantoches de teste com time valem como aliados de quem é do mesmo time
function CharacterLookupModule.getTeamName(character: Model): string?
	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return character:GetAttribute(TestDummyConfig.TeamAttribute)
	end

	local team = player.Team

	return if team then team.Name else nil
end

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
