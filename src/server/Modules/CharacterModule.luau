--!strict
-- Consultas sobre personagens no server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)

local CharacterModule = {}

CharacterModule.findAll = CharacterLookupModule.findAll

-- Retorna o personagem vivo e a cabeça dele, ou nil se o participante não puder agir
function CharacterModule.findAlive(participant: ParticipantModule.Participant): (Model?, BasePart?)
	local character = ParticipantModule.getCharacter(participant)
	if not character or not character:IsDescendantOf(workspace) then
		return nil, nil
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local head = character:FindFirstChild("Head")
	if not humanoid or humanoid.Health <= 0 or not head or not head:IsA("BasePart") then
		return nil, nil
	end

	return character, head
end

-- O Roblox só deixa uma Tool na mão, mas um client modificado pode mover várias para o
-- personagem e usar todas sem trocar de item nem pagar o saque
function CharacterModule.hasSeveralTools(character: Model): boolean
	local toolCount = 0
	for _, child in character:GetChildren() do
		if child:IsA("Tool") then
			toolCount += 1
		end
	end

	return toolCount > 1
end

return table.freeze(CharacterModule)
